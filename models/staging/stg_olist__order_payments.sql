WITH source AS (
    SELECT * FROM {{ source('olist_raw', 'order_payments') }}
),

renamed AS (
    SELECT
        TRY_CAST(order_id AS VARCHAR) AS order_id,
        TRY_CAST(payment_sequential AS INTEGER) AS payment_sequential,
        TRY_CAST(payment_type AS VARCHAR) AS payment_type,
        TRY_CAST(payment_installments AS INTEGER) AS payment_installments,
        TRY_CAST(payment_value AS DECIMAL(10, 2)) AS payment_value
    FROM source
)

SELECT * FROM renamed