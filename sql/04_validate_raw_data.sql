/*
    Phase 4 — Post-Import Raw Data Validation (Read-Only)
    Database: BPI_Challenge_2019
    Table:    stg.bpi_2019_raw
    Note:     Strictly read-only. Does not modify data or schema.
*/

USE [BPI_Challenge_2019];
GO

SET NOCOUNT ON;

-- 1. Row Count Check (Expected: 1,595,923)
SELECT
    COUNT_BIG(*) AS [actual_rows],
    1595923      AS [expected_rows],
    COUNT_BIG(*) - 1595923 AS [row_diff]
FROM [stg].[bpi_2019_raw];

-- 2. Table Schema, Column Order, Names, and Data Types
SELECT
    ORDINAL_POSITION,
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH,
    IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = N'stg'
  AND TABLE_NAME   = N'bpi_2019_raw'
ORDER BY ORDINAL_POSITION;

-- 3. NULL & Literal 'NONE' Counts (Single-Pass Scan)
SELECT
    SUM(CASE WHEN [event_id] IS NULL THEN 1 ELSE 0 END)                   AS [null_event_id],
    SUM(CASE WHEN [case_concept_name] IS NULL THEN 1 ELSE 0 END)          AS [null_case_concept_name],
    SUM(CASE WHEN [event_concept_name] IS NULL THEN 1 ELSE 0 END)         AS [null_event_concept_name],
    SUM(CASE WHEN [event_timestamp] IS NULL THEN 1 ELSE 0 END)            AS [null_event_timestamp],
    SUM(CASE WHEN [event_cumulative_net_worth] IS NULL THEN 1 ELSE 0 END) AS [null_net_worth],
    SUM(CASE WHEN [event_user] IS NULL THEN 1 ELSE 0 END)                 AS [null_event_user],
    SUM(CASE WHEN [event_user] = N'NONE' THEN 1 ELSE 0 END)               AS [none_event_user],
    SUM(CASE WHEN [event_org_resource] IS NULL THEN 1 ELSE 0 END)         AS [null_org_resource],
    SUM(CASE WHEN [event_org_resource] = N'NONE' THEN 1 ELSE 0 END)       AS [none_org_resource]
FROM [stg].[bpi_2019_raw];

-- 4. Event ID Uniqueness & Duplicate Check
SELECT
    COUNT_BIG(*)                  AS [total_rows],
    COUNT_BIG([event_id])         AS [non_null_event_ids],
    COUNT_BIG(DISTINCT [event_id]) AS [distinct_event_ids],
    COUNT_BIG(*) - COUNT_BIG(DISTINCT [event_id]) AS [duplicate_or_null_diff]
FROM [stg].[bpi_2019_raw];

-- 5 & 6. Timestamp & Numeric Conversion Validity (Single-Pass Scan)
SELECT
    SUM(CASE WHEN [event_timestamp] IS NOT NULL
              AND TRY_CONVERT(DATETIME2(3), [event_timestamp], 105) IS NULL
             THEN 1 ELSE 0 END) AS [invalid_timestamps],
    SUM(CASE WHEN [event_cumulative_net_worth] IS NOT NULL
              AND TRY_CONVERT(DECIMAL(18, 2), [event_cumulative_net_worth]) IS NULL
             THEN 1 ELSE 0 END) AS [invalid_net_worth]
FROM [stg].[bpi_2019_raw];

-- 7. Distinct Values & Frequencies for Key Categorical Columns
SELECT [event_concept_name], COUNT_BIG(*) AS [row_count]
FROM [stg].[bpi_2019_raw]
GROUP BY [event_concept_name]
ORDER BY [row_count] DESC;

SELECT [case_item_category], COUNT_BIG(*) AS [row_count]
FROM [stg].[bpi_2019_raw]
GROUP BY [case_item_category]
ORDER BY [row_count] DESC;

SELECT [case_item_type], COUNT_BIG(*) AS [row_count]
FROM [stg].[bpi_2019_raw]
GROUP BY [case_item_type]
ORDER BY [row_count] DESC;

SELECT [case_document_type], COUNT_BIG(*) AS [row_count]
FROM [stg].[bpi_2019_raw]
GROUP BY [case_document_type]
ORDER BY [row_count] DESC;

SELECT [case_company], COUNT_BIG(*) AS [row_count]
FROM [stg].[bpi_2019_raw]
GROUP BY [case_company]
ORDER BY [row_count] DESC;

SELECT [case_gr_based_inv_verif], COUNT_BIG(*) AS [row_count]
FROM [stg].[bpi_2019_raw]
GROUP BY [case_gr_based_inv_verif]
ORDER BY [row_count] DESC;

-- 8. Date Range & Year Distribution
SELECT
    MIN(TRY_CONVERT(DATETIME2(3), [event_timestamp], 105)) AS [min_timestamp],
    MAX(TRY_CONVERT(DATETIME2(3), [event_timestamp], 105)) AS [max_timestamp]
FROM [stg].[bpi_2019_raw];

SELECT
    YEAR(TRY_CONVERT(DATETIME2(3), [event_timestamp], 105)) AS [event_year],
    COUNT_BIG(*) AS [row_count]
FROM [stg].[bpi_2019_raw]
GROUP BY YEAR(TRY_CONVERT(DATETIME2(3), [event_timestamp], 105))
ORDER BY [event_year];
GO
