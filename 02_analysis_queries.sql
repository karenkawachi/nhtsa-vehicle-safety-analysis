-- =============================================================
-- 02_analysis_queries.sql  (Microsoft SQL Server / Azure SQL)
-- Queries behind the main findings.
-- Severe complaint = CRASH = 'Y' OR FIRE = 'Y' OR INJURED > 0 OR DEATHS > 0
-- =============================================================

-- 1. Is complaint volume changing? (Jan-Oct, year over year; Nov 2026 is partial)
SELECT YEAR(RECEIVED_DATE) AS yr, COUNT(*) AS complaints
FROM COMPLAINT
WHERE MONTH(RECEIVED_DATE) <= 10
GROUP BY YEAR(RECEIVED_DATE)
ORDER BY yr;

-- 2. Severe-complaint rate by make (makes with 200+ complaints)
SELECT v.MAKE,
       COUNT(*) AS complaints,
       CAST(100.0 * SUM(CASE WHEN c.CRASH = 'Y' OR c.FIRE = 'Y' OR c.INJURED > 0 OR c.DEATHS > 0
                             THEN 1 ELSE 0 END) / COUNT(*) AS DECIMAL(5,1)) AS severe_rate_pct
FROM COMPLAINT c
JOIN VEHICLE v ON v.VEHICLE_ID = c.VEHICLE_ID
GROUP BY v.MAKE
HAVING COUNT(*) >= 200
ORDER BY severe_rate_pct DESC;

-- 3. Priority list: severe complaints by make x model year x component group
SELECT TOP 10 v.MAKE, v.MODEL_YEAR, g.GROUP_NAME,
       COUNT(DISTINCT c.ODINO) AS severe_complaints
FROM COMPLAINT c
JOIN VEHICLE v              ON v.VEHICLE_ID   = c.VEHICLE_ID
JOIN COMPLAINT_COMPONENT cc ON cc.ODINO       = c.ODINO
JOIN COMPONENT p            ON p.COMPONENT_ID = cc.COMPONENT_ID
JOIN COMPONENT_GROUP g      ON g.GROUP_ID     = p.GROUP_ID
WHERE c.CRASH = 'Y' OR c.FIRE = 'Y' OR c.INJURED > 0 OR c.DEATHS > 0
GROUP BY v.MAKE, v.MODEL_YEAR, g.GROUP_NAME
ORDER BY severe_complaints DESC;

-- 4. Severe forward collision avoidance (FCA) complaints by model year
SELECT v.MODEL_YEAR, COUNT(DISTINCT c.ODINO) AS severe_fca_complaints
FROM COMPLAINT c
JOIN VEHICLE v              ON v.VEHICLE_ID   = c.VEHICLE_ID
JOIN COMPLAINT_COMPONENT cc ON cc.ODINO       = c.ODINO
JOIN COMPONENT p            ON p.COMPONENT_ID = cc.COMPONENT_ID
JOIN COMPONENT_GROUP g      ON g.GROUP_ID     = p.GROUP_ID
WHERE g.GROUP_NAME = 'FORWARD COLLISION AVOIDANCE'
  AND (c.CRASH = 'Y' OR c.FIRE = 'Y' OR c.INJURED > 0 OR c.DEATHS > 0)
  AND v.MODEL_YEAR >= 2015
GROUP BY v.MODEL_YEAR
ORDER BY v.MODEL_YEAR;

-- 5. FCA share of complaints by state vs. national share
WITH fca AS (
    SELECT DISTINCT cc.ODINO
    FROM COMPLAINT_COMPONENT cc
    JOIN COMPONENT p       ON p.COMPONENT_ID = cc.COMPONENT_ID
    JOIN COMPONENT_GROUP g ON g.GROUP_ID     = p.GROUP_ID
    WHERE g.GROUP_NAME = 'FORWARD COLLISION AVOIDANCE'
)
SELECT c.STATE,
       COUNT(*) AS complaints,
       CAST(100.0 * COUNT(f.ODINO) / COUNT(*) AS DECIMAL(5,1)) AS fca_share_pct,
       CAST(100.0 * (SELECT COUNT(*) FROM fca) / (SELECT COUNT(*) FROM COMPLAINT) AS DECIMAL(5,1)) AS national_pct
FROM COMPLAINT c
LEFT JOIN fca f ON f.ODINO = c.ODINO
GROUP BY c.STATE
HAVING COUNT(*) >= 1000
ORDER BY fca_share_pct DESC;
