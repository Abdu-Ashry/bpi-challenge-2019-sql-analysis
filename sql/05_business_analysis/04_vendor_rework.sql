/*
    04_vendor_rework.sql
    Database: BPI_Challenge_2019
    Purpose: Identify the top 10 high-volume vendors (> 500 items) by rework/cancellation
             rate, showing distinct items affected by each activity type.
*/

USE [BPI_Challenge_2019];
GO

WITH case_flags AS (
    SELECT
        case_vendor,
        case_concept_name,
        MAX(CASE WHEN event_concept_name = 'Change Quantity' THEN 1 ELSE 0 END) AS chg_qty,
        MAX(CASE WHEN event_concept_name = 'Change Price' THEN 1 ELSE 0 END) AS chg_prc,
        MAX(CASE WHEN event_concept_name = 'Cancel Goods Receipt' THEN 1 ELSE 0 END) AS cxl_gr,
        MAX(CASE WHEN event_concept_name = 'Cancel Invoice Receipt' THEN 1 ELSE 0 END) AS cxl_ir,
        MAX(CASE WHEN event_concept_name = 'Delete Purchase Order Item' THEN 1 ELSE 0 END) AS del_po,
        MAX(CASE
            WHEN event_concept_name IN (
                'Change Quantity',
                'Change Price',
                'Cancel Goods Receipt',
                'Cancel Invoice Receipt',
                'Delete Purchase Order Item'
            ) THEN 1
            ELSE 0
        END) AS any_rework
    FROM stg.bpi_2019_raw
    GROUP BY case_vendor, case_concept_name
)
SELECT TOP (10)
    case_vendor,
    COUNT(*) AS total_items,
    SUM(any_rework) AS rework_items,
    CAST(SUM(any_rework) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS rework_pct,
    SUM(chg_qty) AS chg_qty,
    SUM(chg_prc) AS chg_prc,
    SUM(cxl_gr) AS cxl_gr,
    SUM(cxl_ir) AS cxl_ir,
    SUM(del_po) AS del_po
FROM case_flags
GROUP BY case_vendor
HAVING COUNT(*) > 500
ORDER BY rework_pct DESC, rework_items DESC, case_vendor;
GO
