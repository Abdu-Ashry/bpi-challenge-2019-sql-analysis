/*
    01_po_to_payment_cycle_time.sql
    Database: BPI_Challenge_2019
    Purpose: Measure PO-to-Payment cycle time (Create Purchase Order Item to last Clear Invoice)
             for cleared items in 2018-2019, including total items, cleared items, mean, and median.
*/

USE [BPI_Challenge_2019];
GO

WITH case_milestones AS (
    SELECT
        case_concept_name,
        case_item_category,
        DATEDIFF(
            DAY,
            MIN(CASE WHEN event_concept_name = 'Create Purchase Order Item' THEN TRY_CONVERT(DATETIME2(3), event_timestamp, 105) END),
            MAX(CASE WHEN event_concept_name = 'Clear Invoice' THEN TRY_CONVERT(DATETIME2(3), event_timestamp, 105) END)
        ) AS cycle_days
    FROM stg.bpi_2019_raw
    WHERE TRY_CONVERT(DATETIME2(3), event_timestamp, 105) >= '2018-01-01'
      AND TRY_CONVERT(DATETIME2(3), event_timestamp, 105) < '2020-01-01'
    GROUP BY case_concept_name, case_item_category
),
agg AS (
    SELECT
        case_item_category,
        COUNT(*) AS total_items,
        COUNT(cycle_days) AS cleared_items,
        CAST(AVG(cycle_days * 1.0) AS DECIMAL(10,2)) AS mean_days
    FROM case_milestones
    GROUP BY case_item_category
),
med AS (
    SELECT DISTINCT
        case_item_category,
        CAST(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY cycle_days) OVER (PARTITION BY case_item_category) AS DECIMAL(10,2)) AS median_days
    FROM case_milestones
    WHERE cycle_days IS NOT NULL
)
SELECT
    a.case_item_category,
    a.total_items,
    a.cleared_items,
    a.mean_days,
    m.median_days
FROM agg a
LEFT JOIN med m
    ON a.case_item_category = m.case_item_category
ORDER BY a.total_items DESC;
GO
