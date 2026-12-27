WITH source AS (
    SELECT * FROM {{ source('olist_raw', 'orders') }}
),

renamed AS (
    SELECT
        TRY_CAST(order_id AS VARCHAR) AS order_id,
        TRY_CAST(customer_id AS VARCHAR) AS customer_id,
        TRY_CAST(order_status AS VARCHAR) AS order_status,
        try_cast(order_purchase_timestamp AS TIMESTAMP) AS order_purchase_timestamp,
        try_cast(order_approved_at AS TIMESTAMP) AS order_approved_at,
        try_cast(order_delivered_carrier_date AS TIMESTAMP) AS order_delivered_carrier_date,
        try_cast(order_delivered_customer_date AS TIMESTAMP) AS order_delivered_customer_date,
        try_cast(order_estimated_delivery_date AS TIMESTAMP) AS order_estimated_delivery_date
    FROM source
)

SELECT * FROM renamed