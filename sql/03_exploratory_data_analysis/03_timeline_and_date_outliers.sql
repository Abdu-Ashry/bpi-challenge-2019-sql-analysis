/*
    03_timeline_and_date_outliers.sql
    Database: BPI_Challenge_2019
    Purpose: Inspect the yearly event timeline and identify historical/future date outliers
             before performing duration or throughput calculations.
*/

USE [BPI_Challenge_2019];
GO

SELECT
    YEAR(event_timestamp) AS event_year,
    COUNT_BIG(*) AS event_count,
    COUNT(DISTINCT case_concept_name) AS unique_cases,
    MIN(event_timestamp) AS min_timestamp,
    MAX(event_timestamp) AS max_timestamp
FROM stg.v_bpi_2019
GROUP BY YEAR(event_timestamp)
ORDER BY event_year;
GO
