-- Пример 1.

SELECT json_object(
    'id': 1
    , 'name': 'John'
    , 'age': 34
    , 'active': true
);

-- Пример 2.

SELECT
    json_object(
        'id': s.dwarf_id
        , 'name': s."name"
        , 'age': s.age
        , 'squad_id': s.squad_id
        , 'profession': s.profession
    ) AS json_dwarves
FROM dwarves AS s;
