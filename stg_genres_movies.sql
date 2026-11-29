SELECT
    TRIM(genres_movies.id)::INT AS genre_movie_id,
    TRIM(genres_movies.movie_id)::INT AS movie_id,
    TRIM(genres_movies.genre_id)::INT AS genre_id
FROM {{ source('bronze', 'genres_movies') }}
