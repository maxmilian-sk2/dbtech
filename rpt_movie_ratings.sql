SELECT
    dim_movie.movie_id,
    dim_movie.title,
    dim_movie.genre_name,
    COUNT(*) AS rating_count,
    ROUND(AVG(fact_rating.rating), 2) AS avg_rating
FROM {{ ref('fact_rating') }}
JOIN {{ ref('dim_movie') }} ON dim_movie.movie_id = fact_rating.movie_id
GROUP BY dim_movie.movie_id, dim_movie.title, dim_movie.genre_name
HAVING COUNT(*) >= 100
ORDER BY AVG(fact_rating.rating) DESC, COUNT(*) DESC
