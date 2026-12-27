WITH source AS (
    SELECT * FROM {{ source('olist_raw', 'order_items') }}
),

renamed AS (
    SELECT
        TRY_CAST(order_id AS VARCHAR) AS order_id,
        TRY_CAST(order_item_id AS INTEGER) AS order_item_id,
        TRY_CAST(product_id AS VARCHAR) AS product_id,
        TRY_CAST(seller_id AS VARCHAR) AS seller_id,
        try_cast(shipping_limit_date AS TIMESTAMP) AS shipping_limit_date,
        TRY_CAST(price AS DECIMAL(10, 2)) AS price,
        TRY_CAST(freight_value AS DECIMAL(10, 2)) AS freight_value
    FROM source
)

SELECT * FROM renamed