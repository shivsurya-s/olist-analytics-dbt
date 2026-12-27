WITH source AS (
    SELECT * FROM {{ source('olist_raw', 'sellers') }}
),

renamed AS (
    SELECT
        TRY_CAST(seller_id AS VARCHAR) AS seller_id,
        TRY_CAST(seller_zip_code_prefix AS VARCHAR) AS seller_zip_code_prefix,
        TRY_CAST(seller_city AS VARCHAR) AS seller_city,
        TRY_CAST(seller_state AS VARCHAR) AS seller_state
    FROM source
)

SELECT * FROM renamed