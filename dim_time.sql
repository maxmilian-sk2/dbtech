SELECT
    TO_CHAR(MAKE_INTERVAL(secs => gs.sec), 'HH24MISS')::INT AS time_id,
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
