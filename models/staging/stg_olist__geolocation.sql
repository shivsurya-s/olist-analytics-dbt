WITH source AS (
    SELECT * FROM {{ source('olist_raw', 'geolocation') }}
),

renamed AS (
    SELECT
        TRY_CAST(geolocation_zip_code_prefix AS VARCHAR) AS geolocation_zip_code_prefix,
        TRY_CAST(geolocation_lat AS DOUBLE) AS geolocation_lat,
        TRY_CAST(geolocation_lng AS DOUBLE) AS geolocation_lng,
        TRY_CAST(geolocation_city AS VARCHAR) AS geolocation_city,
        TRY_CAST(geolocation_state AS VARCHAR) AS geolocation_state
    FROM source
)

SELECT * FROM renamed