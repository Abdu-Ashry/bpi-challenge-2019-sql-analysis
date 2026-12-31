/*
    Phase 3 — Create Target Database
    Target Instance: <YOUR_SQL_SERVER_INSTANCE>
    Target Database: BPI_Challenge_2019
    Note: Safe guard checks if database already exists before creating.
*/

IF DB_ID(N'BPI_Challenge_2019') IS NULL
BEGIN
    CREATE DATABASE [BPI_Challenge_2019];
    PRINT 'Database [BPI_Challenge_2019] created successfully.';
END
ELSE
BEGIN
    PRINT 'Database [BPI_Challenge_2019] already exists. No changes made.';
END
GO
