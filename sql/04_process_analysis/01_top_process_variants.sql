/*
    01_top_process_variants.sql
    Database: BPI_Challenge_2019
    Purpose: Identify the top 10 end-to-end process variants for
             '3-way match, invoice before GR' cases.
*/

USE [BPI_Challenge_2019];
GO

WITH case_paths AS (
    SELECT
        case_concept_name,
        STRING_AGG(CAST(event_concept_name AS NVARCHAR(MAX)), ' -> ')
            WITHIN GROUP (ORDER BY TRY_CONVERT(DATETIME2(3), event_timestamp, 105) ASC, event_id ASC) AS process_path
    FROM stg.bpi_2019_raw
    WHERE case_item_category = '3-way match, invoice before GR'
    GROUP BY case_concept_name
)
SELECT TOP (10)
    process_path,
    COUNT(*) AS case_count
FROM case_paths
GROUP BY process_path
ORDER BY case_count DESC;
GO
