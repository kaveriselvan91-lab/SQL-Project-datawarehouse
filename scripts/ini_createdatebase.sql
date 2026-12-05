/*
=============================================================
Create Database and Schemas
=============================================================
Script Purpose:
    This script creates a new database named 'DataWarehouse'.
    If a database with the same name already exists, it is
    dropped and recreated. After that, the script creates
    three schemas inside the database:
        - bronze : raw data as loaded from source systems
        - silver : cleansed and standardized data
        - gold   : business-ready data for analytics and reporting

WARNING:
    Running this script will DROP the entire 'DataWarehouse'
    database if it exists. All data in the database will be
    PERMANENTLY DELETED and cannot be recovered.
    Proceed with caution and make sure you have proper backups
    before running this script.

Author: Kaveri Selvan
=============================================================
*/

USE master;
GO

-- Drop and recreate the 'DataWarehouse' database if it exists
IF EXISTS (SELECT 1 FROM sys.databases WHERE name = 'DataWarehouse')
BEGIN
    -- Disconnect other sessions so the drop does not fail
    ALTER DATABASE DataWarehouse SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE DataWarehouse;
END;
GO

-- Create the 'DataWarehouse' database
CREATE DATABASE DataWarehouse;
GO

USE DataWarehouse;
GO

-- Create schemas
CREATE SCHEMA bronze;
GO

CREATE SCHEMA silver;
GO

CREATE SCHEMA gold;
GO
