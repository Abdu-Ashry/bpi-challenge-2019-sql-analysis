/*
    04b_create_typed_view.sql
    Database: BPI_Challenge_2019
    Purpose: Create a typed view over stg.bpi_2019_raw with event_timestamp as DATETIME2(3)
             (style 105, dd-mm-yyyy) and event_cumulative_net_worth as DECIMAL(18,2).
*/

USE [BPI_Challenge_2019];
GO

CREATE OR ALTER VIEW stg.v_bpi_2019 AS
SELECT
    event_id,
    case_spend_area_text,
    case_company,
    case_document_type,
    case_sub_spend_area_text,
    case_purchasing_document,
    case_purch_doc_category,
    case_vendor,
    case_item_type,
    case_item_category,
    case_spend_classification,
    case_source,
    case_name,
    case_gr_based_inv_verif,
    case_item,
    case_concept_name,
    case_goods_receipt,
    event_user,
    event_org_resource,
    event_concept_name,
    -- 11 rows use scientific notation (e.g., 1.1475875E7), which direct DECIMAL conversion rejects
    COALESCE(
        TRY_CONVERT(DECIMAL(18,2), event_cumulative_net_worth),
        TRY_CONVERT(DECIMAL(18,2), TRY_CONVERT(FLOAT, event_cumulative_net_worth))
    ) AS event_cumulative_net_worth,
    TRY_CONVERT(DATETIME2(3), event_timestamp, 105) AS event_timestamp
FROM stg.bpi_2019_raw;
GO
