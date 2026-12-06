CREATE TABLE dwarves (
    dwarf_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY
    , "name" VARCHAR(100)
    , age INT2
    , profession VARCHAR(100)
    , squad_id INT2
);

CREATE TABLE squads (
    squad_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY
    , "name" VARCHAR(100)
    , mission VARCHAR(100)
);

CREATE TABLE "tasks" (
    task_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY
    , description VARCHAR
    , priority SMALLINT
    , assigned_to SMALLINT
    , status VARCHAR(50)
);

CREATE TABLE items (
    item_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY
    , "name" VARCHAR(100)
    , "type" VARCHAR(100)
    , owner_id BIGINT
);
