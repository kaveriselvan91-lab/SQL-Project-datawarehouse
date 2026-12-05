/*
=============================================================
DDL Script: Create Bronze Tables
=============================================================
Script Purpose:
    Creates the raw landing tables in the 'bronze' schema of the
    'DataWarehouse' database. These tables hold data exactly as it
    arrives from the source systems (CRM and ERP CSV files), with
    no cleansing or transformation.

    CRM tables:
        - bronze.crm_cust_info
        - bronze.crm_prd_info
        - bronze.crm_sales_details
    ERP tables:
        - bronze.erp_cust_az12
        - bronze.erp_loc_a101
        - bronze.erp_px_cat_g1v2

WARNING:
    - Run this script only in the 'DataWarehouse' database, after
      the 'bronze' schema has been created (see init_database.sql).
    - This script does not drop existing tables. Running it a second
      time will fail with "There is already an object named ... in the
      database". Drop the tables first if you need to recreate them,
      and be aware that dropping a table permanently deletes its data.

Notes:
    - Bronze is a raw layer: column names and data types follow the
      source files, and data is loaded with BULK INSERT
      (see bronze.load_bronze).
    - Column order must match the column order in the CSV files,
      because BULK INSERT maps columns by position, not by name.
    - Date columns in crm_sales_details (sls_order_dt, sls_ship_dt,
      sls_due_dt) are stored as INT (e.g. 20101229) because that is
      how they arrive in the source. They are converted to proper
      DATE values in the silver layer.
    - Data quality issues (duplicates, NULLs, inconsistent codes,
      invalid dates) are intentionally left as-is here and are
      resolved in the silver layer.
=============================================================
*/

USE DataWarehouse;
GO

-- ===========================
-- CRM source tables
-- ===========================

CREATE TABLE bronze.crm_cust_info
(
    cst_id              INT,
    cst_key             NVARCHAR(50),
    cst_firstname       NVARCHAR(50),
    cst_lastname        NVARCHAR(50),
    cst_material_status NVARCHAR(50),
    cst_gndr            NVARCHAR(50),
    cst_create_date     DATE
);
GO

CREATE TABLE bronze.crm_sales_details
(
    sls_ord_num  NVARCHAR(50),
    sls_prd_key  NVARCHAR(50),
    sls_cust_id  INT,
    sls_order_dt INT,
    sls_ship_dt  INT,
    sls_due_dt   INT,
    sls_sales    INT,
    sls_quantity INT,
    sls_price    INT
);
GO

CREATE TABLE bronze.crm_prd_info
(
    prd_id       INT,
    prd_key      NVARCHAR(50),
    prd_nm       NVARCHAR(50),
    prd_cost     INT,
    prd_line     NVARCHAR(50),
    prd_start_dt DATETIME,
    prd_end_dt   DATETIME
);
GO

-- ===========================
-- ERP source tables
-- ===========================

CREATE TABLE bronze.erp_loc_a101
(
    cid   NVARCHAR(50),
    cntry NVARCHAR(50)
);
GO

CREATE TABLE bronze.erp_cust_az12
(
    cid   NVARCHAR(50),
    bdate DATE,
    gen   NVARCHAR(50)
);
GO

CREATE TABLE bronze.erp_px_cat_g1v2
(
    id          NVARCHAR(50),
    cat         NVARCHAR(50),
    subcat      NVARCHAR(50),
    maintenance NVARCHAR(50)
);
GO
