/*
    02_activity_frequencies.sql
    Database: BPI_Challenge_2019
    Purpose: Profile all distinct activities, their event counts, and the percentage
             of cases that experience each activity.
*/

USE [BPI_Challenge_2019];
GO

SELECT
    event_concept_name,
    COUNT_BIG(*) AS number_of_events,
    COUNT(DISTINCT case_concept_name) AS number_of_cases,
    CAST(
        COUNT(DISTINCT case_concept_name) * 100.0
        / (SELECT COUNT(DISTINCT case_concept_name) * 1.0 FROM stg.v_bpi_2019)
        AS DECIMAL(5,2)
    ) AS pct_of_cases
FROM stg.v_bpi_2019
GROUP BY event_concept_name
ORDER BY number_of_events DESC, event_concept_name;
GO
