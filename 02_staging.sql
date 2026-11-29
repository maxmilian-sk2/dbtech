
\set ON_ERROR_STOP ON
\encoding UTF8

CREATE SCHEMA IF NOT EXISTS silver;

CREATE OR REPLACE VIEW silver.stg_ratings AS
SELECT TRIM(ratings.id)::INT AS rating_id,
       TRIM(ratings.user_id)::INT AS user_id,
       TRIM(ratings.movie_id)::INT AS movie_id,
       TRIM(ratings.rating)::NUMERIC(2,1) AS rating,
       TRIM(ratings.rated_at)::TIMESTAMP AS rated_at
FROM bronze.ratings;

CREATE OR REPLACE VIEW silver.stg_users AS
SELECT TRIM(users.id)::INT AS user_id,
       TRIM(users.age)::INT AS age,
       UPPER(TRIM(users.gender)) AS gender,
       TRIM(users.occupation_id)::INT AS occupation_id,
       TRIM(users.zip_code) AS zip_code
FROM bronze.users;

CREATE OR REPLACE VIEW silver.stg_movies AS
SELECT TRIM(movies.id)::INT AS movie_id,
       TRIM(movies.title) AS title,
       TRIM(movies.release_year)::INT AS release_year
FROM bronze.movies;

CREATE OR REPLACE VIEW silver.stg_occupations AS
SELECT TRIM(occupations.id)::INT AS occupation_id,
       TRIM(occupations.name) AS occupation_name
FROM bronze.occupations;

CREATE OR REPLACE VIEW silver.stg_age_groups AS
SELECT TRIM(age_group.id)::INT AS age_group_id,
       TRIM(age_group.name) AS age_group_name
FROM bronze.age_group;

CREATE OR REPLACE VIEW silver.stg_genres AS
SELECT TRIM(genres.id)::INT AS genre_id,
       TRIM(genres.name) AS genre_name
FROM bronze.genres;

CREATE OR REPLACE VIEW silver.stg_genres_movies AS
SELECT TRIM(genres_movies.id)::INT AS genre_movie_id,
       TRIM(genres_movies.movie_id)::INT AS movie_id,
       TRIM(genres_movies.genre_id)::INT AS genre_id
FROM bronze.genres_movies;
