/*
    02_payment_block_impact.sql
    Database: BPI_Challenge_2019
    Purpose: Compare cleared items, mean days, and median days for blocked vs. non-blocked
             items (Remove Payment Block), overall and per item category (2018-2019).
*/

USE [BPI_Challenge_2019];
GO

WITH case_milestones AS (
    SELECT
        case_concept_name,
        case_item_category,
        DATEDIFF(
            DAY,
            MIN(CASE WHEN event_concept_name = 'Create Purchase Order Item' THEN event_timestamp END),
            MAX(CASE WHEN event_concept_name = 'Clear Invoice' THEN event_timestamp END)
        ) AS cycle_days,
        MAX(CASE WHEN event_concept_name = 'Remove Payment Block' THEN 1 ELSE 0 END) AS has_block
    FROM stg.v_bpi_2019
    WHERE event_timestamp >= '2018-01-01'
      AND event_timestamp < '2020-01-01'
    GROUP BY case_concept_name, case_item_category
)
SELECT
    'ALL' AS case_item_category,
    has_block,
    COUNT(*) AS cleared_items,
    CAST(AVG(cycle_days * 1.0) AS DECIMAL(10,2)) AS mean_days,
    MAX(median_days) AS median_days
FROM (
    SELECT
        *,
        PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY cycle_days) OVER (PARTITION BY has_block) AS median_days
    FROM case_milestones
    WHERE cycle_days IS NOT NULL
) t
GROUP BY has_block

UNION ALL

SELECT
    case_item_category,
    has_block,
    COUNT(*) AS cleared_items,
    CAST(AVG(cycle_days * 1.0) AS DECIMAL(10,2)) AS mean_days,
    MAX(median_days) AS median_days
FROM (
    SELECT
        *,
        PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY cycle_days) OVER (PARTITION BY case_item_category, has_block) AS median_days
    FROM case_milestones
    WHERE cycle_days IS NOT NULL
) t
GROUP BY case_item_category, has_block
ORDER BY case_item_category, has_block DESC;
GO
