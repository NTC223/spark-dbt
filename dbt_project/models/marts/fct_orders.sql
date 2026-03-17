{{ config (
    materialized='incremental_iceberg',
    unique_key='order_id',
    schema='marts_db',
    incremental_strategy='merge'
) }}

WITH int_order_amounts AS (
    SELECT * FROM {{ ref('int_order_amounts') }}
)
, stg_orders AS (
    SELECT * FROM {{ ref('stg_orders')}}
)

{% if is_incremental() %}
, changed_orders AS (
    SELECT order_id
    FROM stg_orders
    WHERE created_at > (SELECT MAX(updated_at) FROM {{ this }})

    UNION

    SELECT order_id
    FROM int_order_amounts
    WHERE calculated_at > (SELECT MAX(update_at) FROM {{ this }})
)
{% endif %}

SELECT
    stg_orders.order_id,
    stg_orders.customer_id,
    stg_orders.order_date,
    stg_orders.status,
    COALESCE(int_order_amounts.total_item_price, 0.0) AS total_amount
FROM stg_orders
LEFT JOIN int_order_amounts
ON stg_orders.order_id = int_order_amounts.order_id
{% if is_incremental() %}
    WHERE stg_orders.order_id IN (SELECT order_id FROM changed_orders)
{% endif %}