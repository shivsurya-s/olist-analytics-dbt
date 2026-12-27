WITH source AS (
    SELECT * FROM {{ source('olist_raw', 'order_reviews') }}
),

renamed AS (
    SELECT
        TRY_CAST(review_id AS VARCHAR) AS review_id,
        TRY_CAST(order_id AS VARCHAR) AS order_id,
        TRY_CAST(review_score AS INTEGER) AS review_score,
        TRY_CAST(review_comment_title AS VARCHAR) AS review_comment_title,
        TRY_CAST(review_comment_message AS VARCHAR) AS review_comment_message,
        try_cast(review_creation_date AS TIMESTAMP) AS review_creation_date,
        try_cast(review_answer_timestamp AS TIMESTAMP) AS review_answer_timestamp
    FROM source
    WHERE LENGTH(review_id)=32 AND TRY_CAST(review_score AS INTEGER)<=5
)

SELECT * FROM renamed