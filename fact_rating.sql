{{ config(
    indexes=[
        {'columns': ['user_id']},
        {'columns': ['movie_id']},
        {'columns': ['date_id']},
        {'columns': ['time_id']}
    ]
) }}

SELECT
    stg_ratings.rating_id,
    dim_user.user_id,
    dim_movie.movie_id,
    TO_CHAR(stg_ratings.rated_at, 'YYYYMMDD')::INT AS date_id,
    TO_CHAR(stg_ratings.rated_at, 'HH24MISS')::INT AS time_id,
    stg_ratings.rating,
    COUNT(*) OVER (PARTITION BY stg_ratings.movie_id)::INT AS rating_count,
    (stg_ratings.rating / 5 * 100)::INT AS rating_percentage
FROM {{ ref('stg_ratings') }}
JOIN {{ ref('dim_user') }} ON dim_user.user_id = stg_ratings.user_id
JOIN {{ ref('dim_movie') }} ON dim_movie.movie_id = stg_ratings.movie_id
