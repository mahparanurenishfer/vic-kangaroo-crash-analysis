-- 02_analysis.sql
-- Summary tables comparing kangaroo crashes with all other crashes.

-- Crashes per year
CREATE OR REPLACE TABLE by_year AS
SELECT crash_year, COUNT(*) FILTER (WHERE is_kangaroo) AS kangaroo_crashes
FROM crashes GROUP BY crash_year ORDER BY crash_year;

-- Hour of day: share of each group's crashes in each hour
CREATE OR REPLACE TABLE by_hour AS
SELECT crash_hour,
       ROUND(100.0 * COUNT(*) FILTER (WHERE is_kangaroo)
             / SUM(COUNT(*) FILTER (WHERE is_kangaroo)) OVER (), 2)     AS kangaroo_pct,
       ROUND(100.0 * COUNT(*) FILTER (WHERE NOT is_kangaroo)
             / SUM(COUNT(*) FILTER (WHERE NOT is_kangaroo)) OVER (), 2) AS other_pct
FROM crashes WHERE crash_hour IS NOT NULL
GROUP BY crash_hour ORDER BY crash_hour;

-- Light conditions
CREATE OR REPLACE TABLE by_light AS
SELECT light,
       ROUND(100.0 * COUNT(*) FILTER (WHERE is_kangaroo)
             / SUM(COUNT(*) FILTER (WHERE is_kangaroo)) OVER (), 1)     AS kangaroo_pct,
       ROUND(100.0 * COUNT(*) FILTER (WHERE NOT is_kangaroo)
             / SUM(COUNT(*) FILTER (WHERE NOT is_kangaroo)) OVER (), 1) AS other_pct
FROM crashes GROUP BY light;

-- Month of year
CREATE OR REPLACE TABLE by_month AS
SELECT crash_month, COUNT(*) FILTER (WHERE is_kangaroo) AS kangaroo_crashes
FROM crashes GROUP BY crash_month ORDER BY crash_month;

-- Hotspot local government areas
CREATE OR REPLACE TABLE by_lga AS
SELECT lga, COUNT(*) AS kangaroo_crashes,
       COUNT(*) FILTER (WHERE severity <= 2) AS fatal_or_serious
FROM crashes WHERE is_kangaroo
GROUP BY lga ORDER BY kangaroo_crashes DESC;

-- Headline comparison
CREATE OR REPLACE TABLE headline AS
SELECT is_kangaroo,
       COUNT(*)                                                         AS crashes,
       ROUND(100.0 * AVG(CASE WHEN light <> 'Daylight' AND light <> 'Unknown' THEN 1 ELSE 0 END), 1) AS pct_low_light,
       ROUND(100.0 * AVG(CASE WHEN speed_zone >= 100 AND speed_zone < 777 THEN 1 ELSE 0 END), 1)    AS pct_100kmh_plus,
       ROUND(100.0 * AVG(CASE WHEN area_type = 'RURAL_VICTORIA' THEN 1 ELSE 0 END), 1)              AS pct_rural,
       ROUND(100.0 * AVG(CASE WHEN severity <= 2 THEN 1 ELSE 0 END), 1)                             AS pct_fatal_or_serious,
       SUM(persons_killed)                                              AS persons_killed
FROM crashes GROUP BY is_kangaroo;
