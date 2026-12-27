/*
Разработайте запрос, который анализирует эффективность каждой мастерской,
учитывая:
- Производительность каждого ремесленника (соотношение созданных продуктов к
  затраченному времени)
- Эффективность использования ресурсов (соотношение потребляемых ресурсов к
  производимым товарам)
- Качество производимых товаров (средневзвешенное по ценности)
- Время простоя мастерской
- Влияние навыков ремесленников на качество товаров

Возможный вариант выдачи:

[
  {
    "workshop_id": 301,
    "workshop_name": "Royal Forge",
    "workshop_type": "Smithy",
    "num_craftsdwarves": 4,
    "total_quantity_produced": 256,
    "total_production_value": 187500,

    "daily_production_rate": 3.41,
    "value_per_material_unit": 7.82,
    "workshop_utilization_percent": 85.33,

    "material_conversion_ratio": 1.56,

    "average_craftsdwarf_skill": 7.25,

    "skill_quality_correlation": 0.83,

    "related_entities": {
      "craftsdwarf_ids": [101, 103, 108, 115],
      "product_ids": [801, 802, 803, 804, 805, 806],
      "material_ids": [201, 204, 208, 210],
      "project_ids": [701, 702, 703]
    }
  },
  {
    "workshop_id": 304,
    "workshop_name": "Gemcutter's Studio",
    "workshop_type": "Jewelcrafting",
    "num_craftsdwarves": 2,
    "total_quantity_produced": 128,
    "total_production_value": 205000,

    "daily_production_rate": 2.56,
    "value_per_material_unit": 13.67,
    "workshop_utilization_percent": 78.95,

    "material_conversion_ratio": 0.85,

    "average_craftsdwarf_skill": 8.50,

    "skill_quality_correlation": 0.92,

    "related_entities": {
      "craftsdwarf_ids": [105, 112],
      "product_ids": [820, 821, 822, 823, 824],
      "material_ids": [206, 213, 217, 220],
      "project_ids": [705, 708]
    }
  }
]
*/


WITH dwarf_assignments AS (
    SELECT
        wc.workshop_id
        , wc.dwarf_id
        , min(wc.assignment_date) AS min_assignment_date
    FROM workshop_craftsdwarves AS wc
    GROUP BY wc.workshop_id, wc.dwarf_id
)

, dwarf_production AS (
    SELECT
        p.workshop_id
        , p.created_by
        , sum(wp.quantity) AS total_quantity
        , sum(p."value" * wp.quantity) AS total_value
        , max(wp.production_date) AS max_production_date
    FROM products AS p
    INNER JOIN workshop_products AS wp
        ON
            p.workshop_id = wp.workshop_id
            AND p.product_id = wp.product_id
    GROUP BY p.workshop_id, p.created_by
)

, dwarf_stats AS (
    SELECT
        da.workshop_id
        , da.dwarf_id
        , da.min_assignment_date
        , dp.max_production_date
        , coalesce(dp.total_quantity, 0) AS total_quantity
        , coalesce(dp.total_value, 0) AS total_value
        , coalesce(
            dp.total_quantity::numeric
            / (dp.max_production_date - da.min_assignment_date + 1)
            , 0
        ) AS dwarf_productivity
    FROM dwarf_assignments AS da
    LEFT JOIN dwarf_production AS dp
        ON da.workshop_id = dp.workshop_id AND da.dwarf_id = dp.created_by
)

, workshop_craftsdwarves_stats AS (
    SELECT
        ds.workshop_id
        , count(ds.dwarf_id) AS num_craftsdwarves
        , sum(ds.total_quantity) AS total_quantity_produced
        , sum(ds.total_value) AS total_production_value
        , sum(ds.total_quantity)::numeric / (
            max(ds.max_production_date) - min(ds.min_assignment_date) + 1
        ) AS daily_production_rate
        , json_arrayagg(ds.dwarf_id) AS craftsdwarf_ids
        , json_arrayagg(
            json_object(
                'dwarf_id': ds.dwarf_id
                , 'productivity': ds.dwarf_productivity
            )
        ) AS dwarves_productivity
    FROM dwarf_stats AS ds
    GROUP BY ds.workshop_id
)

, workshop_material_stats AS (
    SELECT
        ws.workshop_id
        , sum(ws.quantity) FILTER (
            WHERE ws.is_input = TRUE
        ) AS total_input_quantity
        , json_arrayagg(ws.material_id) AS material_ids
    FROM workshop_materials AS ws
    GROUP BY ws.workshop_id
)

SELECT
    w.workshop_id
    , w.name AS workshop_name
    , w.type AS workshop_type
    , coalesce(wcs.num_craftsdwarves, 0) AS num_craftsdwarves
    , coalesce(wcs.total_quantity_produced, 0) AS total_quantity_produced
    , coalesce(wcs.total_production_value, 0) AS total_production_value
    , coalesce(wcs.daily_production_rate, 0) AS daily_production_rate
    , coalesce(wcs.total_production_value::numeric / nullif(wms.total_input_quantity, 0), 0) AS value_per_material_unit
    , json_object(
        'craftsdwarf_ids': coalesce(wcs.craftsdwarf_ids, '[]'::json)
        , 'dwarves_productivity': coalesce(wcs.dwarves_productivity, '[]'::json)
        , 'material_ids': coalesce(wms.material_ids, '[]'::json)
    ) AS related_entities
FROM workshops AS w
LEFT JOIN workshop_craftsdwarves_stats AS wcs
    ON w.workshop_id = wcs.workshop_id
LEFT JOIN workshop_material_stats AS wms
    ON w.workshop_id = wms.workshop_id

