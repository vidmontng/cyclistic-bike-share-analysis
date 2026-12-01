-- Cyclistic 2025 | 02: Data quality and cleaning

-- Missing station names (NULL or blank).

SELECT
    COUNT(*) AS total_rides,
    COUNT(*) FILTER (
        WHERE NULLIF(TRIM(start_station_name), '') IS NULL
    ) AS missing_start_station,
    COUNT(*) FILTER (
        WHERE NULLIF(TRIM(end_station_name), '') IS NULL
    ) AS missing_end_station
FROM rides_2025_all;

-- Missing timestamps.

select 
	count(*) filter(where started_at is null) as missing_start_time,
	count(*) filter(where ended_at is null) as missing_end_time
from rides_2025_all;

-- Duration range.

select
	round(min(extract(epoch from(ended_at - started_at))/60)::numeric, 2) as shortest_ride_duration,
	round(max(extract(epoch from(ended_at - started_at))/60)::numeric, 2) as longest_ride_duration
from rides_2025_All;

-- Duration categories; handle missing timestamps separately.

select 
	case 
        when started_at is null or ended_at is null then 'Missing timestamp'
		when ended_at < started_at then 'Negative'
		when ended_at = started_at then 'Zero'
		when ended_at - started_at < interval '1 minute'
			then 'Under 1 minute'
		when ended_at - started_at < interval '60 minutes'
			then '1 to 60 minutes'
		when ended_at - started_at < interval '24 hours'
			 then '1 to 24 hours'
		else '24+ hours'		
	end as duration_category,
	count(*) as total_rides
from rides_2025_all
group by duration_category
order by total_rides desc;

-- Compare excluded duration categories by membership.

select
	member_casual,
	count(*) as total_rides,
	count(*) filter (where ended_at < started_at) as negative_duration_rides,
	count(*) filter (where ended_at = started_at) as zero_duration_rides,
	count(*) filter (where ended_at > started_at
						and ended_at - started_at < interval '1 minute')
		as under_one_minute,
	count(*) filter (where ended_at - started_at >= interval '24 hours')
		as at_least_24_hours
from rides_2025_all
group by member_casual
order by total_rides desc;

-- Sensitivity analysis: same start-date cohort before and after duration filtering.
-- Date predicate aligned with final view; rerun to verify sensitivity results.

select 
	member_casual,
	count(*) as total_rides,
	round(avg(extract(epoch from(ended_at - started_at))/60)::numeric, 2) as average_duration,
	round(percentile_cont(0.5) within group (order by extract(epoch from(ended_at - started_at))/60)::numeric, 2) as median_duration
from rides_2025_all
where ended_at > started_at
	and started_at >= timestamp '2025-01-01'
	and started_at < timestamp '2026-01-01'
group by member_casual
order by member_casual;

select 
	member_casual,
	count(*) as total_rides,
	round(avg(extract(epoch from(ended_at - started_at))/60)::numeric, 2) as average_duration,
	round(percentile_cont(0.5) within group (order by extract(epoch from(ended_at - started_at))/60)::numeric, 2) as median_duration
from rides_2025_all
where ended_at > started_at
	and started_at >= timestamp '2025-01-01'
	and started_at < timestamp '2026-01-01'
	and ended_at - started_at >= interval '1 minute'
	and ended_at - started_at < interval '24 hours'
group by member_casual
order by member_casual;

-- Create clean view once; original table remains unchanged.

CREATE VIEW rides_2025_clean AS
SELECT
    ride_id,
    rideable_type,
    member_casual,
    NULLIF(TRIM(start_station_name), '') AS start_station_name,
    NULLIF(TRIM(end_station_name), '') AS end_station_name,
    started_at,
    ended_at,
    EXTRACT(EPOCH FROM (ended_at - started_at)) / 60 AS ride_length_minutes,
    start_station_id,
    end_station_id,
    start_lat,
    start_lng,
    end_lat,
    end_lng
FROM rides_2025_all
WHERE started_at >= TIMESTAMP '2025-01-01'
  AND started_at < TIMESTAMP '2026-01-01'
  AND ended_at - started_at >= INTERVAL '1 minute'
  AND ended_at - started_at < INTERVAL '24 hours';
