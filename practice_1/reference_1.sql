-- 1. . Получить информацию о всех гномах, которые входят в какой-либо отряд,
-- вместе с информацией об их отрядах.

SELECT
    d.name AS dwarfname
    , d.profession AS profession
    , s.name AS squadname
    , s.mission AS mission
FROM
    dwarves AS d
INNER JOIN
    squads AS s
    ON
        d.squad_id = s.squad_id;
