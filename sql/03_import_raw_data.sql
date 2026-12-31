/*
    Phase 3 — Bulk Import Raw CSV into Staging
    Target Table: stg.bpi_2019_raw
    Source File:  <PATH_TO_REPO>\BPI-Challenge-2019\data\raw\BPI_Challenge_2019.csv
    Expected Data Rows: 1,595,923 (1,595,924 total lines minus 1 header row)
*/

USE [BPI_Challenge_2019];
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    IF EXISTS (SELECT 1 FROM [stg].[bpi_2019_raw] WITH (TABLOCKX, HOLDLOCK))
    BEGIN
        ;THROW 50003, 'Staging table [stg].[bpi_2019_raw] already contains data. Aborting to prevent duplicate or overwritten records.', 1;
    END

    BULK INSERT [stg].[bpi_2019_raw]
    FROM '<PATH_TO_REPO>\BPI-Challenge-2019\data\raw\BPI_Challenge_2019.csv'
    WITH
    (
        FORMAT          = 'CSV',
        FIRSTROW        = 2,
        CODEPAGE        = '1252',
        FIELDQUOTE      = '"',
        FIELDTERMINATOR = ',',
        ROWTERMINATOR   = '0x0d0a',
        MAXERRORS       = 0,
        TABLOCK
    );

    DECLARE @LoadedRows BIGINT = (SELECT COUNT_BIG(*) FROM [stg].[bpi_2019_raw]);

    IF @LoadedRows <> 1595923
    BEGIN
        ;THROW 50001, 'Row count mismatch: expected 1,595,923 data rows.', 1;
    END

    COMMIT TRANSACTION;
    PRINT CONCAT('Import succeeded. Rows committed to stg.bpi_2019_raw: ', @LoadedRows);
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
    BEGIN
        ROLLBACK TRANSACTION;
    END

    PRINT CONCAT('Import failed and was rolled back. Error ', ERROR_NUMBER(), ': ', ERROR_MESSAGE());
    ;THROW;
END CATCH;
GO
