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
