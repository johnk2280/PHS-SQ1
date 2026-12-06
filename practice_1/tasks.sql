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

-- 4. Для каждого гнома, который владеет хотя бы одним предметом,
-- получить количество предметов, которыми он владеет.

SELECT
    d.dwarf_id
    , d."name"
    , d.age
    , d.profession
    , d.squad_id
    , COUNT(i.item_id) AS items_count
FROM dwarves AS d
LEFT JOIN items AS i
    ON d.dwarf_id = i.owner_id
GROUP BY d.dwarf_id
HAVING COUNT(i.item_id) > 0;

-- 5. Получить список всех отрядов и количество гномов в каждом отряде.
-- Также включите в выдачу отряды без гномов.

SELECT
    s.squad_id
    , s."name"
    , s.mission
    , COUNT(d.dwarf_id) AS dwarves_count
FROM squads AS s
LEFT JOIN dwarves AS d
    ON s.squad_id = d.squad_id
GROUP BY s.squad_id;

-- 6. Получить список профессий с наибольшим количеством незавершённых
-- задач ("pending" и "in_progress") у гномов этих профессий.

WITH
uncompleted_tasks AS (
    SELECT * FROM "tasks" AS t
    WHERE t.status IN ('pending', 'in_progress')
)

, dwarves_uncompleted_tasks AS (
    SELECT
        d.profession
        , COUNT(ut.status) AS tasks_count
    FROM dwarves AS d
    LEFT JOIN uncompleted_tasks AS ut
        ON d.dwarf_id = ut.assigned_to
    GROUP BY d.profession
)

SELECT dut.profession
FROM dwarves_uncompleted_tasks AS dut
WHERE dut.tasks_count = (
    SELECT MAX(dut.tasks_count) FROM dwarves_uncompleted_tasks AS dut
);

-- 7. Для каждого типа предметов узнать средний возраст гномов,
-- владеющих этими предметами.

WITH dwarves_items AS (
    SELECT
        tiu."type"
        , d.dwarf_id
        , d.age
    FROM items AS tiu
    LEFT JOIN dwarves AS d
        ON d.dwarf_id = tiu.owner_id
    GROUP BY tiu."type", d.dwarf_id
)

SELECT
    di."type"
    , ROUND(AVG(di.age)) AS avg_age
FROM dwarves_items AS di
GROUP BY di."type";

-- 8. Найти всех гномов старше среднего возраста (по всем гномам в базе),
-- которые не владеют никакими предметами.

SELECT
    d.dwarf_id
    , d."name"
    , d.age
    , d.profession
    , d.squad_id
    , i.item_id
FROM dwarves AS d
LEFT JOIN items AS i
    ON d.dwarf_id = i.owner_id
WHERE
    i.item_id IS null
    AND d.age > (
        SELECT AVG(d.age) FROM dwarves AS d
    );
