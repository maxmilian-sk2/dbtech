-- Active: 1790513191773@@127.0.0.1@5432@movielenstest

-- CREATE DATABASE movielenstest3;

\set ON_ERROR_STOP on
\encoding UTF8

CREATE SCHEMA IF NOT EXISTS bronze;

CREATE TABLE IF NOT EXISTS bronze.ratings(
    id TEXT,
    user_id TEXT,
    movie_id TEXT,
    rating TEXT,
    rated_at TEXT,
    _source_file TEXT DEFAULT '/tmp/ratings.csv',
    _loaded_at TIMESTAMPTZ DEFAULT now()

);

CREATE TABLE IF NOT EXISTS bronze.users (
    id TEXT,
    age TEXT,
    gender TEXT,
    occupation_id TEXT,
    zip_code TEXT,
    _source_file TEXT DEFAULT 'users.csv',
    _loaded_at TIMESTAMPTZ DEFAULT now()

);

CREATE TABLE IF NOT EXISTS bronze.movies(
    id TEXT,
    title TEXT,
    release_year TEXT,
    _source_file TEXT DEFAULT '/tmp/movies.csv',
    _loaded_at TIMESTAMPTZ DEFAULT now()

);

CREATE TABLE IF NOT EXISTS bronze.occupations(
    id TEXT,
    name TEXT,
    _source_file TEXT DEFAULT '/tmp/occupations.csv',
    _loaded_at TIMESTAMPTZ DEFAULT now()

);

CREATE TABLE IF NOT EXISTS bronze.genres(
    id TEXT,
    name TEXT,
    _source_file TEXT DEFAULT '/tmp/genres.csv',
    _loaded_at TIMESTAMPTZ DEFAULT now()

);

CREATE TABLE IF NOT EXISTS bronze.age_group(
    id TEXT,
    name TEXT,
    _source_file TEXT DEFAULT '/tmp/age_group.csv',
    _loaded_at TIMESTAMPTZ DEFAULT now()

);

CREATE TABLE IF NOT EXISTS bronze.genres_movies(
    id TEXT,
    movie_id TEXT,
    genre_id TEXT,
    _source_file TEXT DEFAULT '/tmp/genres_movies.csv',
    _loaded_at TIMESTAMPTZ DEFAULT now()

);



BEGIN;

TRUNCATE bronze.ratings, bronze.users, bronze.movies, bronze.occupations, bronze.age_group, bronze.genres, bronze.genres_movies;

\COPY bronze.ratings (id, user_id, movie_id, rating, rated_at) FROM '/tmp/ratings.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',')
\COPY bronze.users (id, age, gender, occupation_id, zip_code) FROM '/tmp/users.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',')
\COPY bronze.movies (id, title, release_year) FROM '/tmp/movies.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',')
\COPY bronze.occupations (id, name) FROM '/tmp/occupations.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',')
\COPY bronze.age_group (id, name) FROM '/tmp/age_group.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',')
\COPY bronze.genres (id, name) FROM '/tmp/genres.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',')
\COPY bronze.genres_movies (id, movie_id, genre_id) FROM '/tmp/genres_movies.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',')

COMMIT;


-- sudo docker cp /tmp/data/01_ingestion.sql postgres:/tmp/01_ingestion.sql
-- sudo docker exec -it postgres /bin/bash
-- psql -h localhost -U postgres -d movielenstest3 -f /tmp/01_ingestion.sql