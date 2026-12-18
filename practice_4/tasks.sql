-- 2. Получение данных о гноме с навыками и назначениями

-- Создайте запрос, который возвращает информацию о гноме,
-- включая идентификаторы всех его навыков, текущих назначений,
-- принадлежности к отрядам и используемого снаряжения.

-- Что примерно выдаст REST на основании этих данных:
/*
[
  {
    "dwarf_id": 101,
    "name": "Urist McMiner",
    "age": 65,
    "profession": "Miner",
    "related_entities": {
      "skill_ids": [1001, 1002, 1003],
      "assignment_ids": [2001, 2002],
      "squad_ids": [401],
      "equipment_ids": [5001, 5002, 5003]
    }
  }
]
*/

SELECT
    coalesce(
        json_arrayagg(
            json_object(
                'dwarf_id': d.dwarf_id
                , 'name': d.name
                , 'age': d.age
                , 'profession': d.profession
                , 'related_entities': json_object(
                    'skill_ids': coalesce(
                        (
                            SELECT json_arrayagg(ds.skill_id)
                            FROM dwarf_skills AS ds
                            WHERE d.dwarf_id = ds.dwarf_id
                        )
                        , '[]'::json
                    )
                    , 'assignment_ids': coalesce(
                        (
                            SELECT json_arrayagg(da.assignment_id)
                            FROM dwarf_assignments AS da
                            WHERE d.dwarf_id = da.dwarf_id
                        )
                        , '[]'::json
                    )
                    , 'squad_ids': coalesce(
                        (
                            SELECT json_arrayagg(sm.squad_id)
                            FROM squad_members AS sm
                            WHERE d.dwarf_id = sm.dwarf_id
                        )
                        , '[]'::json
                    )
                    , 'equipment_ids': coalesce(
                        (
                            SELECT json_arrayagg(de.equipment_id)
                            FROM dwarf_equipment AS de
                            WHERE d.dwarf_id = de.dwarf_id
                        )
                        , '[]'::json
                    )
                )
            )
        )
        , '[]'::json
    )
FROM dwarves AS d;


-- 3. Данные о мастерской с назначенными рабочими и проектами

-- Напишите запрос для получения информации о мастерской,
-- включая идентификаторы назначенных ремесленников,
-- текущих проектов, используемых и производимых ресурсов.

-- Что примерно выдаст REST на основании этих данных:
-- [
--   {
--     "workshop_id": 301,
--     "name": "Royal Forge",
--     "type": "Smithy",
--     "quality": "Masterwork",
--     "related_entities": {
--       "craftsdwarf_ids": [101, 103],
--       "project_ids": [701, 702, 703],
--       "input_material_ids": [201, 204],
--       "output_product_ids": [801, 802]
--     }
--   }
-- ]

SELECT coalesce(
    json_arrayagg(
        json_object(
            'workshop_id': w.workshop_id
            , 'name': w.name
            , 'type': w.type
            , 'quality': w.quality
            , 'related_entities': json_object(
                'craftsdwarf_ids': coalesce(
                    (
                        SELECT json_arrayagg(wc.dwarf_id)
                        FROM workshop_craftsdwarves AS wc
                        WHERE w.workshop_id = wc.workshop_id
                    )
                    , '[]'::json
                )
                , 'project_ids': coalesce(
                    (
                        SELECT json_arrayagg(p.project_id)
                        FROM projects AS p
                        WHERE w.workshop_id = p.workshop_id
                    )
                    , '[]'::json
                )
                , 'input_material_ids': coalesce(
                    (
                        SELECT json_arrayagg(wm.material_id)
                        FROM workshop_materials AS wm
                        WHERE w.workshop_id = wm.workshop_id
                    )
                    , '[]'::json
                )
                , 'output_product_ids': coalesce(
                    (
                        SELECT json_arrayagg(wp.product_id)
                        FROM workshop_products AS wp
                        WHERE w.workshop_id = wp.workshop_id
                    )
                    , '[]'::json
                )
            )
        )
    )
    , '[]'::json
) FROM workshops AS w;

-- 4: Данные о военном отряде с составом и операциями

-- Разработайте запрос, который возвращает информацию о военном отряде,
-- включая идентификаторы всех членов отряда, используемого снаряжения,
-- прошлых и текущих операций, тренировок.

-- Что примерно выдаст REST на основании этих данных:
-- [
--   {
--     "squad_id": 401,
--     "name": "The Axe Lords",
--     "formation_type": "Melee",
--     "leader_id": 102,
--     "related_entities": {
--       "member_ids": [102, 104, 105, 107, 110],
--       "equipment_ids": [5004, 5005, 5006, 5007, 5008],
--       "operation_ids": [601, 602],
--       "training_schedule_ids": [901, 902],
--       "battle_report_ids": [1101, 1102, 1103]
--     }
--   }
-- ]

SELECT
    coalesce(
        json_arrayagg(
            json_object(
                'squad_id': ms.squad_id
                , 'name': ms."name"
                , 'formation_type': ms.formation_type
                , 'leader_id': ms.leader_id
                , 'related_entities': json_object(
                    'member_ids': coalesce(
                        (
                            SELECT json_arrayagg(sm.dwarf_id)
                            FROM squad_members AS sm
                            WHERE ms.squad_id = sm.squad_id
                        )
                        , '[]'::json
                    )
                    , 'equipment_ids': coalesce(
                        (
                            SELECT json_arrayagg(se.equipment_id)
                            FROM squad_equipment AS se
                            WHERE ms.squad_id = se.squad_id
                        )
                        , '[]'::json
                    )
                    , 'operation_ids': coalesce(
                        (
                            SELECT json_arrayagg(sa.operation_id)
                            FROM squad_operations AS sa
                            WHERE ms.squad_id = sa.squad_id
                        )
                        , '[]'::json
                    )
                    , 'training_schedule_ids': coalesce(
                        (
                            SELECT json_arrayagg(st.schedule_id)
                            FROM squad_training AS st
                            WHERE ms.squad_id = st.squad_id
                        )
                        , '[]'::json
                    )
                    , 'battle_report_ids': coalesce(
                        (
                            SELECT json_arrayagg(sb.report_id)
                            FROM squad_battles AS sb
                            WHERE ms.squad_id = sb.squad_id
                        )
                        , '[]'::json
                    )
                )
            )
        )
        , '[]'::json
    )
FROM military_squads AS ms;
