-- squads
ALTER TABLE squads DROP COLUMN mission;
ALTER TABLE squads ADD COLUMN leader_id BIGINT;
ALTER TABLE squads ADD CONSTRAINT squads_leader_id_fkey FOREIGN KEY (
    leader_id
) REFERENCES dwarves (dwarf_id);

-- tasks
ALTER TABLE tasks DROP COLUMN priority;


CREATE TABLE relationships (
    dwarf_id BIGINT
    , related_to BIGINT
    , relationship VARCHAR(50)
    , FOREIGN KEY (dwarf_id) REFERENCES dwarves (dwarf_id)
    , FOREIGN KEY (related_to) REFERENCES dwarves (dwarf_id)
);
