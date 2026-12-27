WITH source AS (
    SELECT * FROM {{ source('olist_raw', 'customers') }}
),

renamed AS (
    SELECT
        TRY_CAST(customer_id AS VARCHAR) AS customer_id,
        TRY_CAST(customer_unique_id AS VARCHAR) AS customer_unique_id,
        TRY_CAST(customer_zip_code_prefix AS VARCHAR) AS customer_zip_code_prefix,
        TRY_CAST(customer_city AS VARCHAR) AS customer_city,
        TRY_CAST(customer_state AS VARCHAR) AS customer_state
    FROM source
)

SELECT * FROM renamed