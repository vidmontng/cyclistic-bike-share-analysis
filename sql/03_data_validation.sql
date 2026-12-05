-- Cyclistic 2025 | 03: Validation
-- Expected raw count 5,552,994; clean count 5,399,955.

SELECT
    COUNT(*) AS total_rides,
    COUNT(DISTINCT ride_id) AS unique_ride_ids,
    COUNT(*) - COUNT(DISTINCT ride_id) AS difference
FROM rides_2025_all;

-- Check duplicate non-null IDs and missing IDs separately.

SELECT ride_id, COUNT(*) AS occurrences FROM rides_2025_all WHERE ride_id IS NOT NULL GROUP BY ride_id HAVING COUNT(*) > 1;

SELECT COUNT(*) FILTER (WHERE ride_id IS NULL) AS missing_ride_ids FROM rides_2025_all;

SELECT COUNT(*) AS total_raw_rides
FROM rides_2025_all;

SELECT COUNT(*) AS total_clean_rides
FROM rides_2025_clean;

-- Independent count using all final view predicates.

SELECT COUNT(*) AS expected_clean_rides
FROM rides_2025_all
WHERE started_at >= TIMESTAMP '2025-01-01'
    AND started_at < TIMESTAMP '2026-01-01'
    AND ended_at - started_at >= INTERVAL '1 minute'
    AND ended_at - started_at < INTERVAL '24 hours';

-- Expected zero violations.

SELECT COUNT(*) AS invalid_clean_rows
FROM rides_2025_clean
WHERE started_at IS NULL
    OR ended_at IS NULL
    OR started_at < TIMESTAMP '2025-01-01'
    OR started_at >= TIMESTAMP '2026-01-01'
    OR ended_at - started_at < INTERVAL '1 minute'
    OR ended_at - started_at >= INTERVAL '24 hours';

select 
	count(*) filter (where start_station_name = '') as empty_start_name,
	count(*) filter (where end_station_name = '') as empty_end_name,
	count(*) filter (where start_station_name is null) as missing_start_name,
	count(*) filter (where end_station_name is null) as missing_end_name
from rides_2025_clean;

select
	member_casual,
	count(*) as total_rides,
	count(*) filter (where start_station_name is null) as missing_start_names,
	round(count(*)filter(where start_station_name is null)*100.0 / count(*), 2) as percentage_missed_names
from
	rides_2025_clean
group by member_casual
order by member_casual;

SELECT
	CASE
	        WHEN EXTRACT(ISODOW FROM started_at) IN (6, 7)
	            THEN 'Weekend'
	        ELSE 'Weekday'
	    END AS day_type,
	    count(DISTINCT started_at::date) AS distinct_days
	    FROM rides_2025_clean
	GROUP BY day_type
	ORDER BY day_type;
