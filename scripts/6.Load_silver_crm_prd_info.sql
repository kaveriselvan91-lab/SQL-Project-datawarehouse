/*==============================================================================
  Purpose : Load cleaned product data from Bronze into Silver.
  Source  : bronze.crm_prd_info
  Target  : silver.crm_prd_info
  Notes   : Run only after truncating the target (see warnings), otherwise
            re-runs will create duplicate rows.
==============================================================================*/
-- TRUNCATE TABLE silver.crm_prd_info;   -- recommended before each full load

INSERT INTO silver.crm_prd_info
(
    prd_id,
    cat_id,
    prd_key,
    prd_nm,
    prd_cost,
    prd_line,
    prd_start_dt,
    prd_end_dt
)
SELECT
    prd_id,

    -- Derive category ID from the first 5 chars of the key (e.g. 'CO-RF' -> 'CO_RF')
    -- so it matches the ID format used in the ERP category table.
    REPLACE(SUBSTRING(prd_key, 1, 5), '-', '_') AS cat_id,

    -- Actual product key: everything after the category prefix and the dash (position 7 onward)
    SUBSTRING(prd_key, 7, LEN(prd_key)) AS prd_key,

    prd_nm,

    -- Missing cost is treated as 0
    ISNULL(prd_cost, 0) AS prd_cost,

    -- Standardize product line codes into descriptive values
    CASE
        WHEN UPPER(TRIM(prd_line)) = 'M' THEN 'Mountain'
        WHEN UPPER(TRIM(prd_line)) = 'R' THEN 'Road'
        WHEN UPPER(TRIM(prd_line)) = 'S' THEN 'Other Sales'
        WHEN UPPER(TRIM(prd_line)) = 'T' THEN 'Touring'
        ELSE 'n/a'                      -- NULL or unknown codes
    END AS prd_line,

    CAST(prd_start_dt AS DATE) AS prd_start_dt,

    -- End date = day before the next version's start date for the same product.
    -- The latest version has no next row, so its end date stays NULL (= current).
    CAST(
