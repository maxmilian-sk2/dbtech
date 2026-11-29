SELECT
    stg_movies.movie_id,
    stg_movies.title,
    stg_movies.release_year,
    COALESCE(STRING_AGG(stg_genres.genre_name, ', ' ORDER BY stg_genres.genre_name ASC), 'unknown') AS genre_name
FROM {{ ref('stg_movies') }}
LEFT JOIN {{ ref('stg_genres_movies') }} ON stg_genres_movies.movie_id = stg_movies.movie_id
LEFT JOIN {{ ref('stg_genres') }} ON stg_genres.genre_id = stg_genres_movies.genre_id
GROUP BY stg_movies.movie_id, stg_movies.title, stg_movies.release_year
