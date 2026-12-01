
CREATE OR REPLACE PROCEDURE silver.load_silver()
LANGUAGE plpgsql
AS $$
DECLARE
    v_rows_inserted BIGINT;

    v_error_message TEXT;
    v_error_detail  TEXT;
    v_error_hint    TEXT;
    v_error_context TEXT;

BEGIN

    RAISE NOTICE '================================================';
    RAISE NOTICE '             LOADING SILVER LAYER';
    RAISE NOTICE '================================================';

    -- Main transaction block
    BEGIN

        ------------------------------------------------
        -- 1. CRM CUSTOMER INFO
        ------------------------------------------------

        RAISE NOTICE '>> Step 1: Loading CRM Customer Info';

        RAISE NOTICE '>> Truncating silver.crm_cust_info';

        TRUNCATE TABLE silver.crm_cust_info;

        RAISE NOTICE '>> Inserting data into silver.crm_cust_info';

        INSERT INTO silver.crm_cust_info(
            cst_id, cst_key, cst_firstname, cst_lastname,
            cst_marital_status, cst_gndr, cst_create_date
        )
        SELECT
            cst_id,
            cst_key,
            TRIM(cst_firstname),
            TRIM(cst_lastname),

            CASE
                WHEN UPPER(TRIM(cst_marital_status)) = 'S'
                    THEN 'Single'
                WHEN UPPER(TRIM(cst_marital_status)) = 'M'
                    THEN 'Married'
                ELSE 'not defined'
            END,

            CASE
                WHEN UPPER(TRIM(cst_gndr)) = 'M'
                    THEN 'Male'
                WHEN UPPER(TRIM(cst_gndr)) = 'F'
                    THEN 'Female'
                ELSE 'not defined'
            END,

            cst_create_date

        FROM (
            SELECT *,
                ROW_NUMBER() OVER (
                    PARTITION BY cst_id
                    ORDER BY cst_create_date DESC
                ) AS rn
            FROM bronze.crm_cust_info
        ) AS src
        WHERE rn = 1;

        GET DIAGNOSTICS v_rows_inserted = ROW_COUNT;

        RAISE NOTICE '>> CRM Customer Info loaded successfully: % rows',
            v_rows_inserted;


        ------------------------------------------------
        -- 2. CRM PRODUCT INFO
        ------------------------------------------------

        RAISE NOTICE '>> Step 2: Loading CRM Product Info';

        RAISE NOTICE '>> Truncating silver.crm_prd_info';

        TRUNCATE TABLE silver.crm_prd_info;

        RAISE NOTICE '>> Inserting data into silver.crm_prd_info';

        INSERT INTO silver.crm_prd_info(
            prd_id, prd_key, cat_id, prd_nm,
            prd_cost, prd_line, prd_start_dt, prd_end_dt
        )
        SELECT
            prd_id,
            SUBSTRING(prd_key, 7, LENGTH(TRIM(prd_key))),
            REPLACE(SUBSTRING(prd_key, 1, 5), '-', '_'),
            TRIM(prd_nm),

            CASE
                WHEN prd_cost IS NULL THEN 0
                ELSE prd_cost
            END,

            CASE
                WHEN TRIM(UPPER(prd_line)) = 'M' THEN 'Mountain'
                WHEN TRIM(UPPER(prd_line)) = 'R' THEN 'Road'
                WHEN TRIM(UPPER(prd_line)) = 'S' THEN 'Touring'
                ELSE 'not defined'
            END,

            prd_start_dt,

            LEAD(prd_start_dt, 1) OVER (
                PARTITION BY prd_key
                ORDER BY prd_start_dt ASC
            ) - 1

        FROM bronze.crm_prd_info;

        GET DIAGNOSTICS v_rows_inserted = ROW_COUNT;

        RAISE NOTICE '>> CRM Product Info loaded successfully: % rows',
            v_rows_inserted;


        ------------------------------------------------
        -- 3. CRM SALES DETAILS
        ------------------------------------------------

        RAISE NOTICE '>> Step 3: Loading CRM Sales Details';

        RAISE NOTICE '>> Truncating silver.crm_sales_details';

        TRUNCATE TABLE silver.crm_sales_details;

        RAISE NOTICE '>> Inserting data into silver.crm_sales_details';

        INSERT INTO silver.crm_sales_details(
            sls_ord_num, sls_prd_key, sls_cust_id,
            sls_order_dt, sls_ship_dt, sls_due_dt,
            sls_sales, sls_quantity, sls_price
        )
        SELECT
            sls_ord_num,
            sls_prd_key,
            sls_cust_id,

            CASE
                WHEN LENGTH(TRIM(sls_order_dt::TEXT)) = 8
                    THEN TO_DATE(TRIM(sls_order_dt::TEXT), 'YYYYMMDD')
                ELSE NULL
            END,

            CASE
                WHEN LENGTH(TRIM(sls_ship_dt::TEXT)) = 8
                    THEN TO_DATE(TRIM(sls_ship_dt::TEXT), 'YYYYMMDD')
                ELSE NULL
            END,

            CASE
                WHEN LENGTH(TRIM(sls_due_dt::TEXT)) = 8
                    THEN TO_DATE(TRIM(sls_due_dt::TEXT), 'YYYYMMDD')
                ELSE NULL
            END,

            CASE
                WHEN sls_sales IS NULL OR sls_sales <= 0
                    THEN sls_quantity * ABS(sls_price)
                ELSE sls_sales
            END,

            sls_quantity,

            CASE
                WHEN sls_price = 0 OR sls_price IS NULL
                    THEN ABS(sls_sales)::NUMERIC /
                         NULLIF(sls_quantity, 0)
                WHEN sls_price < 0
                    THEN ABS(sls_price)
                ELSE sls_price
            END

        FROM bronze.crm_sales_details;

        GET DIAGNOSTICS v_rows_inserted = ROW_COUNT;

        RAISE NOTICE '>> CRM Sales Details loaded successfully: % rows',
            v_rows_inserted;


        ------------------------------------------------
        -- 4. ERP CUSTOMER AZ12
        ------------------------------------------------

        RAISE NOTICE '>> Step 4: Loading ERP Customer AZ12';

        RAISE NOTICE '>> Truncating silver.erp_cust_az12';

        TRUNCATE TABLE silver.erp_cust_az12;

        RAISE NOTICE '>> Inserting data into silver.erp_cust_az12';

        INSERT INTO silver.erp_cust_az12(
            cid, bdate, gen
        )
        SELECT
            REGEXP_REPLACE(cid, '^NAS', '', 'i'),

            CASE
                WHEN bdate > CURRENT_DATE THEN NULL
                ELSE bdate
            END,

            CASE
                WHEN TRIM(UPPER(gen)) IN ('M', 'MALE')
                    THEN 'MALE'
                WHEN TRIM(UPPER(gen)) IN ('F', 'FEMALE')
                    THEN 'FEMALE'
                ELSE 'not defined'
            END

        FROM bronze.erp_cust_az12;

        GET DIAGNOSTICS v_rows_inserted = ROW_COUNT;

        RAISE NOTICE '>> ERP Customer AZ12 loaded successfully: % rows',
            v_rows_inserted;


        ------------------------------------------------
        -- 5. ERP LOCATION A101
        ------------------------------------------------

        RAISE NOTICE '>> Step 5: Loading ERP Location A101';

        RAISE NOTICE '>> Truncating silver.erp_loca101';

        TRUNCATE TABLE silver.erp_loca101;

        RAISE NOTICE '>> Inserting data into silver.erp_loca101';

        INSERT INTO silver.erp_loca101(
            cid, cntry
        )
        SELECT
            REPLACE(TRIM(cid), '-', ''),

            CASE
                WHEN UPPER(TRIM(cntry)) IN
                    ('UNITED STATES', 'US', 'USA')
                    THEN 'UNITED STATES'

                WHEN UPPER(TRIM(cntry)) IN ('DE', 'GERMANY')
                    THEN 'GERMANY'

                WHEN cntry IS NULL OR TRIM(cntry) = ''
                    THEN 'not defined'

                ELSE UPPER(TRIM(cntry))
            END

        FROM bronze.erp_loca101;

        GET DIAGNOSTICS v_rows_inserted = ROW_COUNT;

        RAISE NOTICE '>> ERP Location A101 loaded successfully: % rows',
            v_rows_inserted;


        ------------------------------------------------
        -- 6. ERP PRODUCT CATEGORY
        ------------------------------------------------

        RAISE NOTICE '>> Step 6: Loading ERP Product Category';

        RAISE NOTICE '>> Truncating silver.erp_px_cat_g1v2';

        TRUNCATE TABLE silver.erp_px_cat_g1v2;

        RAISE NOTICE '>> Inserting data into silver.erp_px_cat_g1v2';

        INSERT INTO silver.erp_px_cat_g1v2(
            id, cat, subcat, maintenance
        )
        SELECT
            id,
            TRIM(cat),
            TRIM(subcat),
            TRIM(maintenance)

        FROM bronze.erp_px_cat_g1v2;

        GET DIAGNOSTICS v_rows_inserted = ROW_COUNT;

        RAISE NOTICE '>> ERP Product Category loaded successfully: % rows',
            v_rows_inserted;


        ------------------------------------------------
        -- SUCCESS
        ------------------------------------------------

        RAISE NOTICE '================================================';
        RAISE NOTICE '       SILVER LAYER LOADED SUCCESSFULLY';
        RAISE NOTICE '================================================';


    EXCEPTION
        WHEN OTHERS THEN

            -- Capture error information
            GET STACKED DIAGNOSTICS
                v_error_message = MESSAGE_TEXT,
                v_error_detail  = PG_EXCEPTION_DETAIL,
                v_error_hint    = PG_EXCEPTION_HINT,
                v_error_context = PG_EXCEPTION_CONTEXT;

            RAISE NOTICE '================================================';
            RAISE NOTICE '       ERROR WHILE LOADING SILVER LAYER';
            RAISE NOTICE 'Error Message: %', v_error_message;
            RAISE NOTICE 'Creating / Updating Error Log';
            RAISE NOTICE '================================================';

            -- Create error log table if it does not exist
            CREATE TABLE IF NOT EXISTS silver.error_log (
                id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                procedure_name VARCHAR(255),
                error_message TEXT,
                error_detail TEXT,
                error_hint TEXT,
                error_context TEXT,
                error_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            );

            -- Insert error information
            INSERT INTO silver.error_log (
                procedure_name,
                error_message,
                error_detail,
                error_hint,
                error_context
            )
            VALUES (
                'silver.load_silver',
                v_error_message,
                v_error_detail,
                v_error_hint,
                v_error_context
            );

            RAISE NOTICE '>> Error successfully recorded in silver.error_log';

            RAISE NOTICE '================================================';
            RAISE NOTICE '       SILVER LAYER LOADING FAILED';
            RAISE NOTICE '================================================';

    END;

END;
$$;
