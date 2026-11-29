SELECT
    DATE_TRUNC('month', dim_date.rated_at)::DATE AS rating_month,
    COUNT(*) AS rating_count,
    ROUND(AVG(fact_rating.rating), 2) AS avg_rating,
    COUNT(DISTINCT fact_rating.user_id) AS active_users
FROM {{ ref('fact_rating') }}
JOIN {{ ref('dim_date') }} ON dim_date.date_id = fact_rating.date_id
GROUP BY DATE_TRUNC('month', dim_date.rated_at)
ORDER BY rating_month ASC
