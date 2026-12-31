/*
    04_company_and_document_types.sql
    Database: BPI_Challenge_2019
    Purpose: Profile case concentration across companies and purchasing document types.
*/

USE [BPI_Challenge_2019];
GO

-- Case distribution by company
SELECT
    case_company,
    COUNT(DISTINCT case_concept_name) AS unique_cases,
    CAST(
        COUNT(DISTINCT case_concept_name) * 100.0
        / (SELECT COUNT(DISTINCT case_concept_name) * 1.0 FROM stg.bpi_2019_raw)
        AS DECIMAL(5,2)
    ) AS pct_of_cases
FROM stg.bpi_2019_raw
GROUP BY case_company
ORDER BY unique_cases DESC;
GO

-- Case distribution by document type
SELECT
    case_document_type,
    COUNT(DISTINCT case_concept_name) AS unique_cases,
    CAST(
        COUNT(DISTINCT case_concept_name) * 100.0
        / (SELECT COUNT(DISTINCT case_concept_name) * 1.0 FROM stg.bpi_2019_raw)
        AS DECIMAL(5,2)
    ) AS pct_of_cases
FROM stg.bpi_2019_raw
GROUP BY case_document_type
ORDER BY unique_cases DESC;
GO
