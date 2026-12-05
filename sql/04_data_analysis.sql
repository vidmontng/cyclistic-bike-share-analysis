-- Cyclistic 2025 | 04: Core and supplementary analysis
-- Run after creating and validating rides_2025_clean.

-- 1. Ride duration (Tableau export).

SELECT 
	member_casual,
	round(avg(ride_length_minutes), 2) AS avg_duration,
	round(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY ride_length_minutes)::numeric, 2)  as median_duration
FROM rides_2025_clean
GROUP BY member_casual 
ORDER BY member_casual;

-- 2. Weekday/weekend counts and within-membership percentages.
-- Export counts for Tableau; use percentages for comparison.

SELECT
    member_casual,
    CASE
        WHEN EXTRACT(ISODOW FROM started_at) IN (6, 7)
            THEN 'Weekend'
        ELSE 'Weekday'
    END AS day_type,
    COUNT(*) AS total_rides,
    SUM(count(*)) over( partition by member_casual) AS total_rides_by_membership,
    round(count(*)/sum(count(*)) OVER (PARTITION BY member_Casual) * 100.0, 2) AS percentage_of_rides
FROM rides_2025_clean
GROUP BY member_casual, day_type
ORDER BY member_casual, day_type;

-- Average rides per observed date; all 365 dates verified for both groups.

SELECT
	member_casual,
    CASE
        WHEN EXTRACT(ISODOW FROM started_at) IN (6, 7)
            THEN 'Weekend'
        ELSE 'Weekday'
    END AS day_type,
    count(DISTINCT started_at::date) AS distinct_days,
    count(*) AS total_rides,
    count(*) * 1.0 / count(DISTINCT started_at::date) AS average_rides
    FROM rides_2025_clean
GROUP BY member_casual, day_type
ORDER BY member_casual;

-- 3. Top five starting stations by casual minus member share (percentage points).

WITH station_usage AS (
	SELECT
	    start_station_name,
	    COUNT(*) FILTER (WHERE member_casual = 'casual') AS casual_rides,
	    COUNT(*) FILTER (WHERE member_casual = 'member') AS member_rides,
	    sum(count(*) filter (where member_casual = 'casual')) over( ) as casual_total,
	    sum(count(*) filter (where member_casual = 'member')) over( ) as member_total,
	    COUNT(*) FILTER (WHERE member_casual = 'casual') * 100.0 / sum(count(*) filter (where member_casual = 'casual')) over( ) AS casual_pct,
	    COUNT(*) FILTER (WHERE member_casual = 'member') * 100.0 / sum(count(*) filter (where member_casual = 'member')) over( ) AS member_pct
	FROM rides_2025_clean
	WHERE start_station_name IS NOT NULL
	GROUP BY start_station_name
)
SELECT
	start_station_name,
	casual_pct,
	member_pct,
	round(casual_pct - member_pct, 4) AS pct_point_diff
FROM
	station_usage
ORDER BY pct_point_diff DESC
LIMIT 5;

-- 4. Same-station rides among trips with both station names.
-- Reconstructed from the confirmed dashboard calculation.

SELECT
    member_casual,
    COUNT(*) AS eligible_rides,
    COUNT(*) FILTER (
        WHERE start_station_name = end_station_name
    ) AS same_station_rides,
    ROUND(
        COUNT(*) FILTER (
            WHERE start_station_name = end_station_name
        ) * 100.0 / COUNT(*), 2
    ) AS same_station_pct
FROM rides_2025_clean
WHERE start_station_name IS NOT NULL
    AND end_station_name IS NOT NULL
GROUP BY member_casual
ORDER BY member_casual;

-- Supplementary: hourly distribution by membership and day type.

WITH rides_with_day_type AS (   --creates the weekday/weekend classification.
	SELECT 
	member_casual,
	started_at,
	CASE 
		WHEN extract(isodow FROM started_at) IN (6,7)
			THEN 'Weekend'
		ELSE 'Weekday'
	END AS day_type
FROM rides_2025_clean
),
hourly_counts as(    --calculates hourly ride counts and group totals.
	SELECT 
		member_casual,
		day_type,
		extract(HOUR FROM started_at) AS start_hour,
		count(*) AS total_rides,
		sum(count(*)) over(PARTITION BY member_casual, day_type) AS total_rides_by_group
	FROM rides_with_day_type
	GROUP BY member_casual, day_type, start_hour
)
SELECT 
	member_casual,
    day_type,
    start_hour,
    total_rides,
    total_rides_by_group,
    round(total_rides * 100.0 / total_rides_by_group, 2) AS percentage_of_group_rides
FROM hourly_counts	
ORDER BY member_casual, day_type, start_hour;

-- Supplementary: top five origin/destination pairs, not actual paths.

WITH route_usage AS (
	SELECT
	    start_station_name,
	    end_station_name,
	    COUNT(*) FILTER (WHERE member_casual = 'casual') AS casual_rides,
	    COUNT(*) FILTER (WHERE member_casual = 'member') AS member_rides,
	    sum(count(*) filter (where member_casual = 'casual')) over( ) as casual_total,
	    sum(count(*) filter (where member_casual = 'member')) over( ) as member_total,
	    COUNT(*) FILTER (WHERE member_casual = 'casual') * 100.0 / sum(count(*) filter (where member_casual = 'casual')) over( ) AS casual_pct,
	    COUNT(*) FILTER (WHERE member_casual = 'member') * 100.0 / sum(count(*) filter (where member_casual = 'member')) over( ) AS member_pct
	FROM rides_2025_clean
	WHERE start_station_name IS NOT NULL
	  AND end_station_name IS NOT NULL
	GROUP BY start_station_name, end_station_name 
)
SELECT
	start_station_name,
	end_station_name,
	casual_rides,
	member_rides,
	casual_pct,
	member_pct,
	casual_pct - member_pct AS pct_point_diff
FROM
	route_usage
ORDER BY pct_point_diff DESC
LIMIT 5;

-- Supplementary: duration by same/different station.

SELECT
	member_casual,
	round(avg(ride_length_minutes) filter(WHERE start_station_name = end_station_name), 2) AS avg_same_station_duration,
	PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY ride_length_minutes) FILTER (WHERE start_station_name = end_station_name) as median_same_station_duration,
	round(avg(ride_length_minutes) filter(WHERE start_station_name <> end_station_name), 2) AS avg_different_station_duration,
	PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY ride_length_minutes) FILTER (WHERE start_station_name <> end_station_name) AS median_different_station_duration
FROM rides_2025_clean
WHERE start_station_name IS NOT NULL
	  AND end_station_name IS NOT NULL
GROUP BY member_casual
ORDER BY member_casual;
