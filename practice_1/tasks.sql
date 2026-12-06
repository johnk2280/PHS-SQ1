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
