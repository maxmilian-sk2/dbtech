SELECT
    TRIM(users.id)::INT AS user_id,
    TRIM(users.age)::INT AS age,
    UPPER(TRIM(users.gender)) AS gender,
    TRIM(users.occupation_id)::INT AS occupation_id,
    TRIM(users.zip_code) AS zip_code
FROM {{ source('bronze', 'users') }}
