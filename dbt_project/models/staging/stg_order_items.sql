{{ config(
    materialized='incremental_iceberg',
    schema='staging_db',
    unique_key='id',
    incremental_strategy='append'
) }}

WITH raw_order_items AS (
    SELECT * FROM {{ ref('raw_order_items') }}
)

SELECT
    CAST(id AS INT) AS order_item_id,
    CAST(order_id AS INT) AS order_id,
    CAST(product_id AS INT) AS product_id,
    CAST(price AS DOUBLE) AS price,
    CAST(quantity AS INT) AS quantity,
    CAST(created_at AS TIMESTAMP) AS created_at,
    CURRENT_TIMESTAMP() AS ingested_at,
    CAST('load_csv_file' AS STRING) AS source_system
FROM raw_order_items
WHERE id IS NOT NULL
{% if is_incremental() %}
    AND created_at > (SELECT MAX(created_at) FROM {{ this }})
{% endif %}