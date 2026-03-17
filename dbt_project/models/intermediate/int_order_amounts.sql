{# 
    materialized = table sẽ đi theo nhánh spark__create_or_replace_table trong macro
    - nó sẽ đập bảng đi xây lại mỗi lần chạy lại
    - phù hợp với bảng nhỏ
    - dễ config hơn do k cần biết đến unique_key và is_incremental()

    materialized = incremental_iceberg sẽ đi theo nhánh materialization_incremental_iceberg trong marco 
    - nhưng khi config thì incremental_strategy <> append (do mỗi lần chạy lại sẽ bị dupplicate), dùng merge
    - bảng lớn bắt buộc phải dùng, vì việc đập đi xây lại cả sẽ lâu
    - config khó hơn

    this là bảng đích - bảng sắp được tạo ra hoặc thay đổi bằng dbt

    có thể chỉnh sửa do sai sót dẫn đến việc phải tính toán lại tại tầng intermediate -> phải is_incremental()
 #}

{{ config(
    materialized='incremental_iceberg',
    schema='intermediate_db',
    unique_key='order_id',
    incremental_strategy='merge'
) }}

WITH stg_order_items AS (
    SELECT * FROM {{ ref('stg_order_items') }}
)

{% if is_incremental() %}
, changed_orders AS (
    SELECT DISTINCT order_id
    FROM stg_order_items
    WHERE created_at > (SELECT MAX(order_last_update_at) FROM {{ this }}) 
)
{% endif %}

SELECT 
    order_id,
    SUM(price * quantity) AS total_item_price,
    MAX(created_at) AS order_last_updated_at,
    CURRENT_TIMESTAMP() AS calculated_at,
    MAX(source_system) AS source_system
FROM stg_order_items

{% if is_incremental() %}
    WHERE order_id IN (SELECT order_id FROM changed_orders)
{% endif %}

GROUP BY order_id