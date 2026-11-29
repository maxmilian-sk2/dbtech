SELECT
    TRIM(movies.id)::INT AS movie_id,
    TRIM(movies.title) AS title,
    TRIM(movies.release_year)::INT AS release_year
FROM {{ source('bronze', 'movies') }}
