-- Cyclistic 2025 | 01: Data preparation
-- Run only in a fresh project database. Do not rerun imports on populated tables.

CREATE TABLE rides_2025_01 (
    ride_id TEXT,
    rideable_type TEXT,
    started_at TIMESTAMP,
    ended_at TIMESTAMP,
    start_station_name TEXT,
    start_station_id TEXT,
    end_station_name TEXT,
    end_station_id TEXT,
    start_lat DOUBLE PRECISION,
    start_lng DOUBLE PRECISION,
    end_lat DOUBLE PRECISION,
    end_lng DOUBLE PRECISION,
    member_casual TEXT
);

-- Import January CSV into rides_2025_01 using DBeaver (header, comma delimiter).
-- Map CSV columns to the table columns by name.

SELECT COUNT(*) AS total_rides
FROM rides_2025_01;

CREATE TABLE rides_2025_all
(LIKE rides_2025_01 INCLUDING ALL);

insert into rides_2025_all
select *
from rides_2025_01;

-- Import February through December CSVs into rides_2025_all using DBeaver.
-- Append records; do not truncate the table. Expected final count: 5,552,994.

SELECT
    COUNT(*) AS total_rides,
    MIN(started_at) AS earliest_ride,
    MAX(started_at) AS latest_ride
FROM rides_2025_all;

SELECT
    DATE_TRUNC('month', started_at)::date AS ride_month,
    COUNT(*) AS total_rides
FROM rides_2025_all
GROUP BY ride_month
ORDER BY ride_month;

SELECT
    member_casual,
    COUNT(*) AS total_rides
FROM rides_2025_all
GROUP BY member_casual
ORDER BY total_rides DESC;
