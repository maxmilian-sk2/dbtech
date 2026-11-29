SELECT
    dim_user.age_group,
    COUNT(*) AS rating_count,
    COUNT(DISTINCT fact_rating.user_id) AS user_count,
    ROUND(COUNT(*)::DECIMAL / COUNT(DISTINCT fact_rating.user_id), 2) AS ratings_per_user,
    ROUND(AVG(fact_rating.rating), 2) AS avg_rating
FROM {{ ref('fact_rating') }}
JOIN {{ ref('dim_user') }} ON dim_user.user_id = fact_rating.user_id
GROUP BY dim_user.age_group
ORDER BY CASE WHEN dim_user.age_group = 'Under 18' THEN 0 ELSE 1 END ASC, dim_user.age_group ASC
