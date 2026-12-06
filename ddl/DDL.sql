CREATE TABLE squads (
    squad_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY
    , "name" VARCHAR(100)
    , mission VARCHAR(100)
);

CREATE TABLE dwarves (
    dwarf_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY
    , "name" VARCHAR(100)
    , age SMALLINT
    , profession VARCHAR(100)
    , squad_id BIGINT
    , FOREIGN KEY (squad_id) REFERENCES squads (squad_id)
);

CREATE TABLE "tasks" (
    task_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY
    , description VARCHAR
    , priority SMALLINT
    , assigned_to SMALLINT
    , status VARCHAR(50)
    , FOREIGN KEY (assigned_to) REFERENCES dwarves (dwarf_id)
);

CREATE TABLE items (
    item_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY
    , "name" VARCHAR(100)
    , "type" VARCHAR(100)
    , owner_id BIGINT
    , FOREIGN KEY (owner_id) REFERENCES dwarves (dwarf_id)
);
