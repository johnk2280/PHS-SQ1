INSERT INTO
    relationships (
        dwarf_id
        , related_to
        , relationship
    )
VALUES
    -- Friendship
    (1, 3, 'Друг')
    , (3, 1, 'Друг')
    , (1, 4, 'Друг')
    , (4, 1, 'Друг')
    , (1, 9, 'Друг')
    , (9, 1, 'Друг')
    , (4, 9, 'Друг')
    , (9, 4, 'Друг')
    , (2, 5, 'Друг')
    , (5, 2, 'Друг')
    , (3, 6, 'Друг')
    , (6, 3, 'Друг')
    , (6, 9, 'Друг')
    , (9, 6, 'Друг')

    -- Marriage
    , (2, 7, 'Супруг')
    , (7, 2, 'Супруг')
    , (5, 11, 'Супруг')
    , (11, 5, 'Супруг')

    -- Parenthood
    , (2, 4, 'Родитель')
    , (7, 3, 'Родитель')
    , (5, 8, 'Родитель')
    , (11, 8, 'Родитель');


UPDATE squads AS s
SET leader_id = l.leader_id
FROM (
    VALUES
        (1, 2)
        , (2, 5)
        , (3, 6)
        , (4, 7)
        , (5, NULL)
) AS l (squad_id, leader_id)
WHERE s.squad_id = l.squad_id;
