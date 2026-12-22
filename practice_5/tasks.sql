/*
Задача 1*: Анализ эффективности экспедиций

Напишите запрос, который определит наиболее и наименее успешные экспедиции,
учитывая:
- Соотношение выживших участников к общему числу
- Ценность найденных артефактов
- Количество обнаруженных новых мест
- Успешность встреч с существами (отношение благоприятных исходов к
  неблагоприятным)
- Опыт, полученный участниками (сравнение навыков до и после)

Возможный вариант выдачи:
[
  {
    "expedition_id": 2301,
    "destination": "Ancient Ruins",
    "status": "Completed",
    "survival_rate": 71.43,
    "artifacts_value": 28500,
    "discovered_sites": 3,
    "encounter_success_rate": 66.67,
    "skill_improvement": 14,
    "expedition_duration": 44,
    "overall_success_score": 0.78,
    "related_entities": {
      "member_ids": [102, 104, 107, 110, 112, 115, 118],
      "artifact_ids": [2501, 2502, 2503],
      "site_ids": [2401, 2402, 2403]
    }
  },
  {
    "expedition_id": 2305,
    "destination": "Deep Caverns",
    "status": "Completed",
    "survival_rate": 80.00,
    "artifacts_value": 42000,
    "discovered_sites": 2,
    "encounter_success_rate": 83.33,
    "skill_improvement": 18,
    "expedition_duration": 38,
    "overall_success_score": 0.85,
    "related_entities": {
      "member_ids": [103, 105, 108, 113, 121],
      "artifact_ids": [2508, 2509, 2510, 2511],
      "site_ids": [2410, 2411]
    }
  },
  {
    "expedition_id": 2309,
    "destination": "Abandoned Fortress",
    "status": "Completed",
    "survival_rate": 50.00,
    "artifacts_value": 56000,
    "discovered_sites": 4,
    "encounter_success_rate": 42.86,
    "skill_improvement": 23,
    "expedition_duration": 62,
    "overall_success_score": 0.63,
    "related_entities": {
      "member_ids": [106, 109, 111, 119, 124, 125],
      "artifact_ids": [2515, 2516, 2517, 2518, 2519],
      "site_ids": [2420, 2421, 2422, 2423]
    }
  }
]
*/

WITH member_stats AS (
    SELECT
        e.expedition_id
        , json_arrayagg(em.dwarf_id) AS member_ids
        , avg(em.survived::int) AS survival_rate
    FROM expeditions AS e
    INNER JOIN expedition_members AS em
        ON e.expedition_id = em.expedition_id
    GROUP BY e.expedition_id
)

, artifacts_stats AS (
    SELECT
        e.expedition_id
        , json_arrayagg(ea.artifact_id) AS artifact_ids
        , coalesce(sum(ea.value), 0) AS artifacts_value
        , coalesce(sum(ea.value), 0)::numeric
        / nullif(max(coalesce(sum(ea.value), 0)) OVER (), 0)
            AS normalized_artifacts_value
    FROM expeditions AS e
    LEFT JOIN expedition_artifacts AS ea
        ON e.expedition_id = ea.expedition_id
    GROUP BY e.expedition_id
)

, site_stats AS (
    SELECT
        e.expedition_id
        , json_arrayagg(es.site_id) AS site_ids
        , count(es.site_id) AS discovered_sites
        , count(es.site_id)::numeric
        / nullif(max(count(es.site_id)) OVER (), 0)
            AS normalized_discovered_sites
    FROM expeditions AS e
    LEFT JOIN expedition_sites AS es
        ON e.expedition_id = es.expedition_id
    GROUP BY e.expedition_id
)

, encounter_stats AS (
    SELECT
        e.expedition_id
        , avg((ec.outcome = 'success')::int) AS encounter_success_rate
    FROM expeditions AS e
    LEFT JOIN expedition_creatures AS ec
        ON e.expedition_id = ec.expedition_id
    GROUP BY e.expedition_id
)

, skills_stats AS (
    SELECT
        e.expedition_id
        , sum(coalesce(ds.experience, 0)) AS skill_improvement
        , sum(coalesce(ds.experience, 0))::numeric
        / nullif(max(sum(coalesce(ds.experience, 0))) OVER (), 0)
            AS normalized_skill_improvement
    FROM expeditions AS e
    INNER JOIN expedition_members AS em
        ON e.expedition_id = em.expedition_id
    LEFT JOIN dwarf_skills AS ds
        ON
            em.dwarf_id = ds.dwarf_id
            AND ds.date BETWEEN e.departure_date AND e.return_date
    GROUP BY e.expedition_id
)

, duration_stats AS (
    SELECT
        e.expedition_id
        , e.return_date - e.departure_date + 1 AS expedition_duration
        , min(e.return_date - e.departure_date + 1) OVER ()::numeric
        / (e.return_date - e.departure_date + 1)
            AS normalized_duration
    FROM expeditions AS e
)

SELECT
    e.expedition_id
    , e.destination
    , e.status
    , astats.artifacts_value
    , ss.discovered_sites
    , sks.skill_improvement
    , ds.expedition_duration
    , (
        SELECT avg(value)
        FROM (
            VALUES
                (ms.survival_rate)
                , (astats.normalized_artifacts_value)
                , (ss.normalized_discovered_sites)
                , (es.encounter_success_rate)
                , (sks.normalized_skill_improvement)
                , (ds.normalized_duration)
        ) AS metrics (value)
    ) AS overall_success_score
    , json_object(
        'member_ids': ms.member_ids
        , 'artifact_ids': astats.artifact_ids
        , 'site_ids': ss.site_ids
    ) AS related_entities
    , ms.survival_rate * 100 AS survival_rate
    , es.encounter_success_rate * 100 AS encounter_success_rate
FROM expeditions AS e
INNER JOIN member_stats AS ms
    ON e.expedition_id = ms.expedition_id
INNER JOIN artifacts_stats AS astats
    ON e.expedition_id = astats.expedition_id
INNER JOIN site_stats AS ss
    ON e.expedition_id = ss.expedition_id
INNER JOIN encounter_stats AS es
    ON e.expedition_id = es.expedition_id
INNER JOIN skills_stats AS sks
    ON e.expedition_id = sks.expedition_id
INNER JOIN duration_stats AS ds
    ON e.expedition_id = ds.expedition_id
