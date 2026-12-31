/*
    01_dataset_scale_and_categories.sql
    Database: BPI_Challenge_2019
    Purpose: Establish overall event, case (PO line item), and Purchase Order counts,
             and break them down by purchasing category.
*/

USE [BPI_Challenge_2019];
GO

-- Overall dataset scale
SELECT
    COUNT_BIG(*) AS total_events,
    COUNT(DISTINCT case_concept_name) AS unique_cases,
    COUNT(DISTINCT case_purchasing_document) AS unique_purchase_orders
FROM stg.bpi_2019_raw;
GO

-- Breakdown by purchasing category (case_concept_name is the true case grain)
SELECT
    case_item_category,
    COUNT_BIG(*) AS total_events,
    COUNT(DISTINCT case_concept_name) AS unique_cases,
    COUNT(DISTINCT case_purchasing_document) AS unique_purchase_orders
FROM stg.bpi_2019_raw
GROUP BY case_item_category
ORDER BY unique_cases DESC;
GO
