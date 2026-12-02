-- 01_build.sql
-- Build one clean table of crashes, flagging those that involved a kangaroo or wallaby.
-- Source tables (Victoria Road Crash Data):
--   accident : one row per crash (date, time, light, speed zone, severity)
--   node     : crash location (LGA, lat/long). Some crashes have 2 rows, so keep one
--   sub_dca  : detailed crash codes, including the animal involved

CREATE OR REPLACE TABLE crashes AS
WITH location AS (
    SELECT ACCIDENT_NO, LGA_NAME, DEG_URBAN_NAME, LATITUDE, LONGITUDE
    FROM node
    QUALIFY ROW_NUMBER() OVER (PARTITION BY ACCIDENT_NO ORDER BY NODE_ID) = 1
),
roo AS (
    SELECT DISTINCT ACCIDENT_NO
    FROM sub_dca
    WHERE SUB_DCA_CODE_DESC = 'Animals - Kangaroo or Wallaby'
)
SELECT
    a.ACCIDENT_NO                               AS crash_id,
    CAST(a.ACCIDENT_DATE AS DATE)               AS crash_date,
    YEAR(CAST(a.ACCIDENT_DATE AS DATE))         AS crash_year,
    MONTH(CAST(a.ACCIDENT_DATE AS DATE))        AS crash_month,
    HOUR(CAST(a.ACCIDENT_TIME AS TIME))         AS crash_hour,
    CASE a.LIGHT_CONDITION
        WHEN 1 THEN 'Daylight'
        WHEN 2 THEN 'Dusk / dawn'
        WHEN 3 THEN 'Dark, street lights on'
        WHEN 4 THEN 'Dark, street lights off'
        WHEN 5 THEN 'Dark, no street lights'
        WHEN 6 THEN 'Dark, lights unknown'
        ELSE 'Unknown'
    END                                         AS light,
    TRY_CAST(a.SPEED_ZONE AS INTEGER)           AS speed_zone,      -- 777/888/999 = other/unknown
    a.SEVERITY                                  AS severity,        -- 1 fatal, 2 serious injury, 3 other injury
    a.NO_PERSONS_KILLED                         AS persons_killed,
    l.LGA_NAME                                  AS lga,
    l.DEG_URBAN_NAME                            AS area_type,
    l.LATITUDE                                  AS lat,
    l.LONGITUDE                                 AS lon,
    (r.ACCIDENT_NO IS NOT NULL)                 AS is_kangaroo
FROM accident a
LEFT JOIN location l USING (ACCIDENT_NO)
LEFT JOIN roo r      USING (ACCIDENT_NO)
WHERE YEAR(CAST(a.ACCIDENT_DATE AS DATE)) BETWEEN 2012 AND 2025;   -- full years only
