\set ON_ERROR_STOP on
\encoding UTF8

CREATE SCHEMA IF NOT EXISTS gold;

CREATE TABLE IF NOT EXISTS gold.dim_user (
    user_id INT NOT NULL UNIQUE,
    gender CHAR(1) NOT NULL CHECK(gender IN ('M', 'F')),
    zip_code VARCHAR(10),
    age_group VARCHAR(20) NOT NULL,
    occupation VARCHAR(50) NOT NULL
);

CREATE TABLE IF NOT EXISTS gold.dim_movie (
    movie_id INT PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    release_year INT,
    genre_name VARCHAR(200) NOT NULL
);

CREATE TABLE IF NOT EXISTS gold.dim_date (
    date_id INT PRIMARY KEY,
    rated_at DATE NOT NULL,
    day INT NOT NULL,
    month INT NOT NULL,
    year INT NOT NULL,
    day_of_week INT NOT NULL,
    day_name VARCHAR(10) NOT NULL,
    week INT NOT NULL,
    month_name VARCHAR(10) NOT NULL,
    quarter INT NOT NULL
);

CREATE TABLE IF NOT EXISTS gold.dim_time (
    time_id INT PRIMARY KEY,
    rated_time TIME NOT NULL,
    second INT NOT NULL,
    minute INT NOT NULL,
    hour INT NOT NULL,
    time_of_day VARCHAR(10) NOT NULL
);

CREATE TABLE IF NOT EXISTS gold.fact_rating (
    rating_id INT PRIMARY KEY,
    rating DECIMAL(2,1) NOT NULL,
    rating_count INT NOT NULL,
    rating_percentage INT NOT NULL,
    user_id INT NOT NULL REFERENCES gold.dim_user (user_id),
    time_id INT NOT NULL REFERENCES gold.dim_time (time_id),
    date_id INT NOT NULL REFERENCES gold.dim_date (date_id),
    movie_id INT NOT NULL REFERENCES gold.dim_movie (movie_id)
);

CREATE INDEX IF NOT EXISTS idx_fact_rating_user_id ON gold.fact_rating (user_id);
CREATE INDEX IF NOT EXISTS idx_fact_rating_movie_id ON gold.fact_rating (movie_id);
CREATE INDEX IF NOT EXISTS idx_fact_rating_date_id ON gold.fact_rating (date_id);
CREATE INDEX IF NOT EXISTS idx_fact_rating_time_id ON gold.fact_rating (time_id);

BEGIN;

TRUNCATE gold.fact_rating,
gold.dim_user,
gold.dim_movie,
gold.dim_date,
gold.dim_time;

-- gold.dim_time RESTART IDENTITY; v prípade AUTOINCRMENTU

INSERT INTO gold.dim_user (user_id, gender, zip_code, age_group, occupation)
SELECT stg_users.user_id,
       stg_users.gender,
       stg_users.zip_code,
       COALESCE(stg_age_groups.age_group_name, 'unknown'),
       COALESCE(stg_occupations.occupation_name, 'unknown')
FROM silver.stg_users
LEFT JOIN silver.stg_age_groups ON stg_age_groups.age_group_id = stg_users.age
LEFT JOIN silver.stg_occupations ON stg_occupations.occupation_id = stg_users.occupation_id
ORDER BY stg_users.user_id ASC;

INSERT INTO gold.dim_movie (movie_id, title, release_year, genre_name)
SELECT stg_movies.movie_id,
       stg_movies.title,
       stg_movies.release_year,
       COALESCE(STRING_AGG(stg_genres.genre_name, ', ' ORDER BY stg_genres.genre_name ASC), 'unknown')
FROM silver.stg_movies
LEFT JOIN silver.stg_genres_movies ON stg_genres_movies.movie_id = stg_movies.movie_id
LEFT JOIN silver.stg_genres ON stg_genres.genre_id = stg_genres_movies.genre_id
GROUP BY stg_movies.movie_id, stg_movies.title, stg_movies.release_year
ORDER BY stg_movies.movie_id ASC;

INSERT INTO gold.dim_date (date_id, rated_at, day, month, year, day_of_week, day_name, week, month_name, quarter)
SELECT TO_CHAR(gs.d, 'YYYYMMDD')::INT AS date_id,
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
    (SELECT MIN(stg_ratings.rated_at)::DATE FROM silver.stg_ratings),
    (SELECT MAX(stg_ratings.rated_at)::DATE FROM silver.stg_ratings),
    INTERVAL '1 day'
) AS gs(d)
ORDER BY date_id ASC;

INSERT INTO gold.dim_time (time_id, rated_time, second, minute, hour, time_of_day)
SELECT TO_CHAR(MAKE_INTERVAL(secs => gs.sec), 'HH24MISS')::INT AS time_id,
       MAKE_TIME(gs.sec / 3600, (gs.sec / 60) % 60, gs.sec % 60) AS rated_time,
       gs.sec % 60 AS second,
       (gs.sec / 60) % 60 AS minute,
       gs.sec / 3600 AS hour,
       CASE
           WHEN gs.sec / 3600 BETWEEN 5 AND 11 THEN 'morning'
           WHEN gs.sec / 3600 BETWEEN 12 AND 17 THEN 'afternoon'
           WHEN gs.sec / 3600 BETWEEN 18 AND 21 THEN 'evening'
           ELSE 'night'
       END AS time_of_day
FROM GENERATE_SERIES(0, 86399) AS gs(sec)
ORDER BY time_id ASC;

INSERT INTO gold.fact_rating (rating_id, rating, rating_count, rating_percentage, user_id, time_id, date_id, movie_id)
SELECT stg_ratings.rating_id,
       stg_ratings.rating,
       COUNT(*) OVER (PARTITION BY stg_ratings.movie_id) AS rating_count,
       ROUND(stg_ratings.rating / 5 * 100)::INT AS rating_percentage,
       stg_ratings.user_id,
       TO_CHAR(stg_ratings.rated_at, 'HH24MISS')::INT AS time_id,
       TO_CHAR(stg_ratings.rated_at, 'YYYYMMDD')::INT AS date_id,
       stg_ratings.movie_id
FROM silver.stg_ratings
ORDER BY stg_ratings.rating_id ASC;

COMMIT;
