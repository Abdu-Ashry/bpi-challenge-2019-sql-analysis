/*
    Phase 3 — Create Raw Staging Table
    Target Database: BPI_Challenge_2019
    Table: stg.bpi_2019_raw
    Design:
      - All 22 source columns preserved as NVARCHAR(100) without cleaning or type conversion.
      - Max observed length across all 1,595,923 data rows is 38 characters; NVARCHAR(100) prevents truncation.
      - NVARCHAR is used because 242 rows contain non-ASCII Windows-1252 characters.
      - Column 1 ("eventID " with trailing space) is mapped to [event_id].
      - "NONE" is preserved as a raw source string.
*/

USE [BPI_Challenge_2019];
GO

IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = N'stg')
BEGIN
    EXEC('CREATE SCHEMA [stg]');
END
GO

IF OBJECT_ID(N'stg.bpi_2019_raw', N'U') IS NOT NULL
BEGIN
    ;THROW 50002, 'Table [stg].[bpi_2019_raw] already exists. Aborting to prevent overwriting existing data.', 1;
END
GO

CREATE TABLE [stg].[bpi_2019_raw]
(
    [event_id]                    NVARCHAR(100) NULL, -- Col 1:  "eventID " (trailing space in CSV header)
    [case_spend_area_text]        NVARCHAR(100) NULL, -- Col 2:  "case Spend area text"
    [case_company]                NVARCHAR(100) NULL, -- Col 3:  "case Company"
    [case_document_type]          NVARCHAR(100) NULL, -- Col 4:  "case Document Type"
    [case_sub_spend_area_text]    NVARCHAR(100) NULL, -- Col 5:  "case Sub spend area text"
    [case_purchasing_document]    NVARCHAR(100) NULL, -- Col 6:  "case Purchasing Document"
    [case_purch_doc_category]     NVARCHAR(100) NULL, -- Col 7:  "case Purch. Doc. Category name"
    [case_vendor]                 NVARCHAR(100) NULL, -- Col 8:  "case Vendor"
    [case_item_type]              NVARCHAR(100) NULL, -- Col 9:  "case Item Type"
    [case_item_category]          NVARCHAR(100) NULL, -- Col 10: "case Item Category"
    [case_spend_classification]   NVARCHAR(100) NULL, -- Col 11: "case Spend classification text"
    [case_source]                 NVARCHAR(100) NULL, -- Col 12: "case Source"
    [case_name]                   NVARCHAR(100) NULL, -- Col 13: "case Name"
    [case_gr_based_inv_verif]     NVARCHAR(100) NULL, -- Col 14: "case GR-Based Inv. Verif."
    [case_item]                   NVARCHAR(100) NULL, -- Col 15: "case Item"
    [case_concept_name]           NVARCHAR(100) NULL, -- Col 16: "case concept:name"
    [case_goods_receipt]          NVARCHAR(100) NULL, -- Col 17: "case Goods Receipt"
    [event_user]                  NVARCHAR(100) NULL, -- Col 18: "event User"
    [event_org_resource]          NVARCHAR(100) NULL, -- Col 19: "event org:resource"
    [event_concept_name]          NVARCHAR(100) NULL, -- Col 20: "event concept:name"
    [event_cumulative_net_worth]  NVARCHAR(100) NULL, -- Col 21: "event Cumulative net worth (EUR)"
    [event_timestamp]             NVARCHAR(100) NULL  -- Col 22: "event time:timestamp"
);
GO
