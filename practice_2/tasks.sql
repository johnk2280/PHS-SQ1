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
