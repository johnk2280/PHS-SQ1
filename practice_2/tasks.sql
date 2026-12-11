-- 1. Найдите все отряды, у которых нет лидера.

SELECT s."name"
FROM squads AS s
WHERE s.leader_id IS NULL;

-- 2. Получите список всех гномов старше 150 лет, у которых профессия "Warrior".

SELECT d."name"
FROM dwarves AS d
WHERE
    d.age > 150
    AND initcap(d.profession) = 'Warrior';

-- 3. Найдите гномов, у которых есть хотя бы один предмет типа "weapon".

SELECT d."name"
FROM dwarves AS d
INNER JOIN items i
    ON d.dwarf_id = i.owner_id
WHERE i."type" = 'weapon'
GROUP BY d.dwarf_id;

-- 4. Получите количество задач для каждого гнома, сгруппировав их по статусу.

WITH statuses AS (
    SELECT t."status"
    FROM tasks AS t
    GROUP BY t."status"
)

, dwarves_task_statuses AS (
    SELECT
        d.dwarf_id
        , d."name"
        , s.status
    FROM dwarves AS d
    CROSS JOIN statuses AS s
)

SELECT
    dts.dwarf_id
    , dts."name"
    , dts."status"
    , count(gt.task_id) AS task_count
FROM dwarves_task_statuses AS dts
LEFT JOIN tasks AS gt
    ON
        dts.dwarf_id = gt.assigned_to
        AND dts."status" = gt."status"
GROUP BY dts.dwarf_id, dts."name", dts."status"
ORDER BY dts."name", dts."status";

-- 5. Найдите все задачи, которые были назначены гномам из отряда
-- с именем "Guardians".

SELECT t.description
FROM tasks AS t
INNER JOIN dwarves AS d
    ON t.assigned_to = d.dwarf_id
INNER JOIN squads AS s
    ON d.squad_id = s.squad_id
WHERE s."name" = 'Guardians';

-- 6. Выведите всех гномов и их ближайших родственников,
-- указав тип родственных отношений.

-- получаем родители - дети, супруг 1 - супруг 2
SELECT
    d.dwarf_id
    , d."name"
    , r.relationship
    , r.related_to
    , d2."name"
FROM dwarves AS d
INNER JOIN relationships AS r
    ON d.dwarf_id = r.dwarf_id
INNER JOIN dwarves AS d2
    ON r.related_to = d2.dwarf_id
WHERE r.relationship IN ('Супруг', 'Родитель')

UNION

-- получаем дети - родители, супруг 2 - супруг 1
SELECT
    d3.dwarf_id
    , d3."name"
    , CASE
        WHEN r2.relationship = 'Родитель' THEN 'Ребенок'
        ELSE r2.relationship
    END AS relationship
    , r2.dwarf_id
    , d4."name"
FROM dwarves AS d3
INNER JOIN relationships AS r2
    ON d3.dwarf_id = r2.related_to
INNER JOIN dwarves AS d4
    ON d4.dwarf_id = r2.dwarf_id
WHERE r2.relationship IN ('Супруг', 'Родитель')

UNION

-- получаем сиблингов: дети - родители - дети
SELECT
    d5.dwarf_id
    , d5."name"
    , CASE
        WHEN r3.relationship = 'Родитель' THEN 'Сиблинг'
        ELSE r3.relationship
    END AS relationship
    , d7.dwarf_id
    , d7."name"
FROM dwarves AS d5
INNER JOIN relationships AS r3
    ON d5.dwarf_id = r3.related_to
INNER JOIN dwarves AS d6
    ON d6.dwarf_id = r3.dwarf_id
INNER JOIN relationships AS r4
    ON d6.dwarf_id = r4.dwarf_id
INNER JOIN dwarves AS d7
    ON r4.related_to = d7.dwarf_id
WHERE
    r4.relationship IN ('Родитель')
    AND r3.relationship IN ('Родитель')
    AND d5.dwarf_id != d7.dwarf_id

UNION
-- получаем остальных не родственников

SELECT
    d8.dwarf_id
    , d8."name"
    , NULL AS relationship
    , NULL AS dwarf_id
    , NULL "name"
FROM dwarves AS d8
WHERE d8.dwarf_id NOT IN (
    SELECT r.dwarf_id
    FROM relationships AS r
    WHERE
        r.relationship IN ('Супруг', 'Родитель')
        AND r.dwarf_id IS NOT NULL
)
AND d8.dwarf_id NOT IN (
    SELECT r.related_to
    FROM relationships AS r
    WHERE
        r.relationship IN ('Супруг', 'Родитель')
        AND r.related_to IS NOT NULL
)
