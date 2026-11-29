SELECT
    stg_users.user_id,
    stg_users.gender,
    stg_users.zip_code,
    COALESCE(stg_age_groups.age_group_name, 'unknown') AS age_group,
    COALESCE(stg_occupations.occupation_name, 'unknown') AS occupation
FROM {{ ref('stg_users') }}
LEFT JOIN {{ ref('stg_age_groups') }} ON stg_age_groups.age_group_id = stg_users.age
LEFT JOIN {{ ref('stg_occupations') }} ON stg_occupations.occupation_id = stg_users.occupation_id
