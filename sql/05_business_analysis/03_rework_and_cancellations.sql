/*
    03_rework_and_cancellations.sql
    Database: BPI_Challenge_2019
    Purpose: Measure the rate of rework and cancellation events across each
             purchasing process category at the case grain.
*/

USE [BPI_Challenge_2019];
GO

WITH rework_or_cancellation AS (
    SELECT
        case_item_category,
        case_concept_name,
        MAX(CASE
            WHEN event_concept_name IN (
                'Change Quantity',
                'Change Price',
                'Cancel Goods Receipt',
                'Cancel Invoice Receipt',
                'Delete Purchase Order Item'
            ) THEN 1
            ELSE 0
        END) AS unusual_flag
    FROM stg.bpi_2019_raw
    GROUP BY case_item_category, case_concept_name
),
summary AS (
    SELECT
        case_item_category,
        unusual_flag,
        COUNT(*) AS number_of_cases,
        SUM(COUNT(*)) OVER (PARTITION BY case_item_category) AS category_total_cases
    FROM rework_or_cancellation
    GROUP BY case_item_category, unusual_flag
)
SELECT
    case_item_category,
    unusual_flag,
    number_of_cases,
    CAST(number_of_cases * 100.0 / NULLIF(category_total_cases, 0) AS DECIMAL(6,2)) AS pct_of_category
FROM summary
ORDER BY case_item_category, unusual_flag DESC;
GO
