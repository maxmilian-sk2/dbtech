SELECT
    TRIM(occupations.id)::INT AS occupation_id,
    TRIM(occupations.name) AS occupation_name
FROM {{ source('bronze', 'occupations') }}
