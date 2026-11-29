SELECT
    TRIM(age_group.id)::INT AS age_group_id,
    TRIM(age_group.name) AS age_group_name
FROM {{ source('bronze', 'age_group') }}
