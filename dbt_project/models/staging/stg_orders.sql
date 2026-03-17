{{ config(
    materialized='incremental_iceberg',
    schema='staging_db',
    unique_key='order_id',
    incremental_strategy='append'
) }}

WITH raw_orders AS (
    SELECT * FROM {{ ref('raw_orders') }}
)

SELECT
    CAST(order_id AS INT) AS order_id,
    CAST(customer_id AS INT) AS customer_id,
    CAST(order_date AS DATE) AS order_date,
    CAST(status AS STRING) AS status,
    CAST(created_at AS TIMESTAMP) AS created_at,
    CURRENT_TIMESTAMP() AS ingested_at,
    CAST('load_csv_file' AS STRING) AS source_system
FROM raw_orders
WHERE order_id IS NOT NULL 
{% if is_incremental() %}
    AND created_at > (SELECT MAX(created_at) FROM {{ this }})
{% endif %}