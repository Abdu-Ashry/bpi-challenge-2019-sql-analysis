/*
    03_timeline_and_date_outliers.sql
    Database: BPI_Challenge_2019
    Purpose: Inspect the yearly event timeline and identify historical/future date outliers
             before performing duration or throughput calculations.
*/

USE [BPI_Challenge_2019];
GO

SELECT
    YEAR(TRY_CONVERT(DATETIME2(3), event_timestamp, 105)) AS event_year,
    COUNT_BIG(*) AS event_count,
    COUNT(DISTINCT case_concept_name) AS unique_cases,
    MIN(TRY_CONVERT(DATETIME2(3), event_timestamp, 105)) AS min_timestamp,
    MAX(TRY_CONVERT(DATETIME2(3), event_timestamp, 105)) AS max_timestamp
FROM stg.bpi_2019_raw
GROUP BY YEAR(TRY_CONVERT(DATETIME2(3), event_timestamp, 105))
ORDER BY event_year;
GO
