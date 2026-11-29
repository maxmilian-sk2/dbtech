SELECT
    TRIM(genres.id)::INT AS genre_id,
    TRIM(genres.name) AS genre_name
FROM {{ source('bronze', 'genres') }}
