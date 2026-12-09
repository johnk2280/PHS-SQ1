-- 1. Найдите все отряды, у которых нет лидера.

SELECT s."name"
FROM squads AS s
WHERE s.leader_id IS NULL;
