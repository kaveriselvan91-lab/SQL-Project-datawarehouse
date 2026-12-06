/*==============================================================================
  Purpose : Load cleaned sales transaction data from Bronze into Silver.
  Source  : bronze.crm_sales_details
  Target  : silver.crm_sales_details
  Rules   : Business rule applied: Sales = Quantity * Price.
            Negative or zero values are corrected, not rejected.
  Notes   : Truncate the target before each full load (see warnings),
            otherwise re-runs will create duplicate rows.
==============================================================================*/
-- TRUNCATE TABLE silver.crm_sales_details;   -- recommended before each full load

INSERT INTO silver.crm_sales_details
(
    sls_ord_num,
    sls_prd_key,
    sls_cust_id,
    sls_order_dt,
    sls_ship_dt,
    sls_due_dt,
    sls_sales,
    sls_quantity,
    sls_price
)
SELECT
    sls_ord_num,
    sls_prd_key,
    sls_cust_id,

    -- Dates arrive as integers like 20240315.
    -- Anything that is 0 or not exactly 8 digits is treated as invalid -> NULL.
    -- INT -> VARCHAR -> DATE (SQL Server can't cast INT directly to DATE).
    CASE WHEN sls_order_dt = 0 OR LEN(sls_order_dt) != 8 THEN NULL
         ELSE CAST(CAST(sls_order_dt AS VARCHAR) AS DATE)
    END AS sls_order_dt,

    CASE WHEN sls_ship_dt = 0 OR LEN(sls_ship_dt) != 8 THEN NULL
         ELSE CAST(CAST(sls_ship_dt AS VARCHAR) AS DATE)
    END AS sls_ship_dt,

    CASE WHEN sls_due_dt = 0 OR LEN(sls_due_dt) != 8 THEN NULL
         ELSE CAST(CAST(sls_due_dt AS VARCHAR) AS DATE)
    END AS sls_due_dt,

    -- Sales must equal quantity * price. If sales is NULL, <= 0, or inconsistent
    -- with quantity * price, recalculate it (ABS handles negative prices).
    CASE WHEN sls_sales IS NULL
              OR sls_sales <= 0
              OR sls_sales != sls_quantity * ABS(sls_price)
         THEN sls_quantity * ABS(sls_price)
         ELSE sls_sales
    END AS sls_sales,

    sls_quantity,

    -- If price is NULL or <= 0, derive it from sales / quantity.
    -- NULLIF avoids divide-by-zero when quantity is 0 (result becomes NULL).
    CASE WHEN sls_price IS NULL OR sls_price <= 0
         THEN sls_sales / NULLIF(sls_quantity, 0)
         ELSE sls_price
    END AS sls_price

FROM bronze.crm_sales_details;
