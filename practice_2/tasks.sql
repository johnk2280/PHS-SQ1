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
