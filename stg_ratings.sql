SELECT
    TRIM(ratings.id)::INT AS rating_id,
    TRIM(ratings.user_id)::INT AS user_id,
    TRIM(ratings.movie_id)::INT AS movie_id,
    TRIM(ratings.rating)::NUMERIC(2,1) AS rating,
    TRIM(ratings.rated_at)::TIMESTAMP AS rated_at
FROM {{ source('bronze', 'ratings') }}
