-- Пример 1: json_object

SELECT json_object(
    'id': 1
    , 'name': 'John'
    , 'age': 34
    , 'active': true
);

-- Пример 2: json_object

SELECT
    json_object(
        'id': s.dwarf_id
        , 'name': s."name"
        , 'age': s.age
        , 'squad_id': s.squad_id
        , 'profession': s.profession
    ) AS json_dwarves
FROM dwarves AS s;

-- Пример 3: json_arrayagg

SELECT json_arrayagg(d."name") AS dwarf_names
FROM dwarves AS d;

-- Пример 4: Найдите имена гномов,
-- у которых есть хотя бы один предмет типа "weapon".

SELECT json_agg(DISTINCT d."name") AS dwarves_with_weapons
FROM dwarves AS d
INNER JOIN items AS i
    ON d.dwarf_id = i.owner_id
WHERE i."type" = 'weapon';


WITH dwarf_names AS (
    SELECT d."name"
    FROM dwarves AS d
    INNER JOIN items i
        ON d.dwarf_id = i.owner_id
    WHERE i."type" = 'weapon'
    GROUP BY d.dwarf_id
)

SELECT json_arrayagg(name) FROM dwarf_names;
