BEGIN;

-- Uncomment to reset the test data.
-- TRUNCATE TABLE items, tasks, dwarves, squads RESTART IDENTITY;

-- ============================================================
-- SQUADS
-- ============================================================

INSERT INTO
    squads (
        squad_id
        , "name"
        , mission
    )
OVERRIDING SYSTEM VALUE
VALUES
    (1, 'Iron Guard', 'Defend the fortress')
    , (2, 'Deep Watch', 'Explore underground caverns')
    , (3, 'Stone Spears', 'Protect trade caravans')
    , (4, 'Silver Hammers', 'Construct fortifications')
    , (5, 'Silent Gate', 'Guard the northern entrance');

-- ============================================================
-- DWARVES
-- ============================================================

INSERT INTO
    dwarves (
        dwarf_id
        , "name"
        , age
        , profession
        , squad_id
    )
OVERRIDING SYSTEM VALUE
VALUES
    (1, 'Urist', 45, 'miner', 1)
    , (2, 'Domas', 70, 'warrior', 1)
    , (3, 'Nil', 30, 'smith', 1)
    , (4, 'Zasit', 50, 'miner', 2)
    , (5, 'Rigoth', 60, 'warrior', 2)
    , (6, 'Kogan', 40, 'mason', 3)
    , (7, 'Erith', 80, 'smith', 4)
    , (8, 'Atis', 25, 'farmer', 4)
    , (9, 'Stukos', 55, 'miner', NULL)
    , (10, 'Mistem', 35, 'miner', NULL)
    , (11, 'Likot', 65, 'farmer', NULL)
    , (12, 'Onul', 45, 'mason', NULL);

-- ============================================================
-- TASKS
-- ============================================================

INSERT INTO
    "tasks" (
        task_id
        , description
        , priority
        , assigned_to
        , status
    )
OVERRIDING SYSTEM VALUE
VALUES
    (1, 'Dig a new mining tunnel', 4, 1, 'pending')
    , (2, 'Forge steel weapons', 4, 3, 'pending')
    , (3, 'Inspect abandoned caverns', 4, NULL, 'pending')
    , (4, 'Defeat invading goblins', 5, 2, 'completed')
    , (5, 'Defend the main gate', 5, 2, 'in_progress')
    , (6, 'Extract iron ore', 3, 1, 'in_progress')
    , (7, 'Mine coal deposits', 2, 9, 'pending')
    , (8, 'Clear old mining tunnels', 1, 9, 'completed')
    , (9, 'Explore mineral deposits', 3, 10, 'in_progress')
    , (10, 'Excavate a storage room', 2, 4, 'pending')
    , (11, 'Repair damaged armor', 2, 3, 'in_progress')
    , (12, 'Craft iron tools', 3, 7, 'pending')
    , (13, 'Smelt copper ore', 3, 7, 'in_progress')
    , (14, 'Patrol the fortress', 1, 5, 'pending')
    , (15, 'Train military recruits', 1, 5, 'completed')
    , (16, 'Build a stone wall', 2, 6, 'pending')
    , (17, 'Harvest underground crops', 4, 8, 'completed')
    , (18, 'Transport construction materials', 2, NULL, 'in_progress')
    , (19, 'Plant mushroom seeds', 3, 11, 'completed')
    , (20, 'Construct a stone bridge', 4, 12, 'completed')
    , (21, 'Forge bronze helmets', 1, 7, 'pending');

-- ============================================================
-- ITEMS
-- ============================================================

INSERT INTO
    items (
        item_id
        , "name"
        , "type"
        , owner_id
    )
OVERRIDING SYSTEM VALUE
VALUES
    (1, 'Iron pickaxe', 'tool', 1)
    , (2, 'Iron pickaxe', 'tool', 1)
    , (3, 'Copper hammer', 'tool', 3)
    , (4, 'Bronze axe', 'weapon', 2)
    , (5, 'Iron sword', 'weapon', 2)
    , (6, 'Steel shield', 'armor', 2)
    , (7, 'Leather cap', 'armor', 3)
    , (8, 'Steel breastplate', 'armor', 7)
    , (9, 'Iron helmet', 'armor', 7)
    , (10, 'Steel chisel', 'tool', 7)
    , (11, 'Stone hammer', 'tool', 6)
    , (12, 'Iron hoe', 'tool', 12)
    , (13, 'Copper spear', 'weapon', 12)
    , (14, 'Bronze shield', 'armor', NULL)
    , (15, 'Spare pickaxe', 'tool', NULL)
    , (16, 'Training sword', 'weapon', NULL)
    , (17, 'Granite block', 'material', NULL);

-- ============================================================
-- RESTART IDENTITY SEQUENCES
-- ============================================================

ALTER TABLE squads
ALTER COLUMN squad_id RESTART WITH 6;

ALTER TABLE dwarves
ALTER COLUMN dwarf_id RESTART WITH 13;

ALTER TABLE "tasks"
ALTER COLUMN task_id RESTART WITH 22;

ALTER TABLE items
ALTER COLUMN item_id RESTART WITH 18;

COMMIT;
