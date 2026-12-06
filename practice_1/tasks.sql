-- 1. Получить информацию о всех гномах, которые входят в какой-либо отряд,
-- вместе с информацией об их отрядах.

SELECT
    d.dwarf_id
    , d."name"
    , d.age
    , d.profession
    , s.squad_id
    , s."name"
    , s.mission
FROM dwarves AS d
LEFT JOIN squads AS s
    ON d.squad_id = s.squad_id
WHERE d.squad_id IS NOT null;

-- 2. Найти всех гномов с профессией "miner",
-- которые не состоят ни в одном отряде.

SELECT
    d.dwarf_id
    , d."name"
    , d.age
    , d.profession
    , d.squad_id
FROM dwarves AS d
WHERE d.profession = 'miner' AND d.squad_id IS null;

-- 3. Получить все задачи с наивысшим приоритетом,
-- которые находятся в статусе "pending".

SELECT
    t.task_id
    , t.description
    , t.priority
    , t.assigned_to
    , t.status
FROM "tasks" AS t
WHERE
    t.status = 'pending'
    AND t.priority = (
        SELECT MAX(t.priority) FROM "tasks" AS t
        WHERE t.status = 'pending'
    );
