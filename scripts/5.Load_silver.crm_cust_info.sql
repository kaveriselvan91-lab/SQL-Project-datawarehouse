/*
===============================================================================
Script: Load Silver Layer - silver.crm_cust_info
===============================================================================
Purpose:
    Loads cleansed customer data from bronze.crm_cust_info into
    silver.crm_cust_info (Bronze -> Silver).

    Transformations applied:
      1. Removes records with a NULL cst_id (no usable business key).
      2. Deduplicates by cst_id, keeping only the most recent record
         (latest cst_create_date).
      3. Trims leading/trailing spaces from first and last names.
      4. Standardizes gender codes:         F -> Female, M -> Male, else N/A.
      5. Standardizes marital status codes: S -> Single, M -> Married, else N/A.

    dwh_create_date is not inserted; it is filled automatically by the
    column default (GETDATE()).

WARNING:
    - Not re-runnable as is. Running it twice inserts every row twice.
      Run TRUNCATE TABLE silver.crm_cust_info first (this deletes all
      existing data in the table).
    - Rows with a NULL cst_id are dropped silently. Check how many are
      excluded to make sure no real customers are lost.
    - If two records for the same cst_id share the same cst_create_date,
      the one kept is arbitrary. Add a tie-breaker to the ORDER BY if
      this can happen.
    - Any gender or marital status value other than F/M or S/M (NULL,
      blanks, unexpected codes) becomes 'N/A', which can hide data quality
      issues in the source. Profile the distinct values in Bronze first.
    - TRIM only removes spaces, not tabs or line breaks. cst_key is not
      trimmed at all.
    - The column name cst_material_status is kept to match the table DDL,
      but it looks like a typo for cst_marital_status.
===============================================================================
*/

INSERT INTO silver.crm_cust_info (
    cst_id,
    cst_key,
    cst_firstname,
    cst_lastname,
    cst_gndr,
    cst_material_status,   -- sic: matches the column name in the DDL
    cst_create_date
)
SELECT
    cst_id,
    cst_key,

    -- Remove unwanted leading/trailing spaces from names
    TRIM(cst_firstname) AS cst_firstname,
    TRIM(cst_lastname)  AS cst_lastname,

    -- Normalize gender codes to readable values (trim + upper handles ' f ', 'm', etc.)
    CASE
        WHEN UPPER(TRIM(cst_gndr)) = 'F' THEN 'Female'
        WHEN UPPER(TRIM(cst_gndr)) = 'M' THEN 'Male'
        ELSE 'N/A'                              -- NULL or unrecognized values
    END AS cst_gndr,

    -- Normalize marital status codes to readable values
    CASE
        WHEN UPPER(TRIM(cst_material_status)) = 'S' THEN 'Single'
        WHEN UPPER(TRIM(cst_material_status)) = 'M' THEN 'Married'
        ELSE 'N/A'                              -- NULL or unrecognized values
    END AS cst_material_status,

    cst_create_date
FROM
(
    -- Rank records per customer: newest cst_create_date gets rank 1
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY cst_id                 -- one group per customer
            ORDER BY cst_create_date DESC       -- latest record first
        ) AS flag_last
    FROM bronze.crm_cust_info
    WHERE cst_id IS NOT NULL                    -- drop records with no business key
) t
WHERE flag_last = 1;                            -- keep only the most recent record per customer
