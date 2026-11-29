SELECT
    TO_CHAR(gs.d, 'YYYYMMDD')::INT AS date_id,
    gs.d::DATE AS rated_at,
    EXTRACT(DAY FROM gs.d)::INT AS day,
    EXTRACT(MONTH FROM gs.d)::INT AS month,
    EXTRACT(YEAR FROM gs.d)::INT AS year,
    EXTRACT(ISODOW FROM gs.d)::INT AS day_of_week,
    TRIM(TO_CHAR(gs.d, 'Day')) AS day_name,
    EXTRACT(WEEK FROM gs.d)::INT AS week,
    TRIM(TO_CHAR(gs.d, 'Month')) AS month_name,
    EXTRACT(QUARTER FROM gs.d)::INT AS quarter
FROM GENERATE_SERIES(
    (SELECT MIN(stg_ratings.rated_at)::DATE FROM {{ ref('stg_ratings') }}),
    (SELECT MAX(stg_ratings.rated_at)::DATE FROM {{ ref('stg_ratings') }}),
    INTERVAL '1 day'
) AS gs(d)
