CREATE OR REPLACE PROCEDURE bronze.load_bronze()
LANGUAGE plpgsql
AS $procedure$

DECLARE
    v_start         TIMESTAMP;
    v_end           TIMESTAMP;
    v_proc_start    TIMESTAMP;
    v_rows_loaded   BIGINT;

    -- Error variables
    v_error_message TEXT;
    v_error_detail  TEXT;
    v_error_hint    TEXT;
    v_error_context TEXT;
    v_error_state   TEXT;

BEGIN

    v_proc_start := CLOCK_TIMESTAMP();

    RAISE NOTICE '================================================';
    RAISE NOTICE '             LOADING BRONZE LAYER';
    RAISE NOTICE 'Start time: %', v_proc_start;
    RAISE NOTICE '================================================';

    -- Main exception handling block
    BEGIN

        -- =====================================================
        -- CRM TABLES
        -- =====================================================

        RAISE NOTICE ' ';
        RAISE NOTICE '========================================';
        RAISE NOTICE '          LOADING CRM TABLES';
        RAISE NOTICE '========================================';


        ---------------------------------------------------------
        -- 1. CRM CUSTOMER INFO
        ---------------------------------------------------------

        RAISE NOTICE '>> Step 1: crm_cust_info';

        RAISE NOTICE '>> Truncating bronze.crm_cust_info';

        v_start := CLOCK_TIMESTAMP();

        TRUNCATE TABLE bronze.crm_cust_info;

        v_end := CLOCK_TIMESTAMP();

        RAISE NOTICE '>> Truncate completed in % seconds',
            EXTRACT(EPOCH FROM v_end - v_start);

        RAISE NOTICE '>> Loading bronze.crm_cust_info';

        v_start := CLOCK_TIMESTAMP();

        COPY bronze.crm_cust_info (
            cst_id,
            cst_key,
            cst_firstname,
            cst_lastname,
            cst_marital_status,
            cst_gndr,
            cst_create_date
        )
        FROM 'R:\Data engineer\sql-data-warehouse-project-main -postgres\01_datasets\source_crm\cust_info.csv'
        WITH (FORMAT CSV, HEADER, DELIMITER ',', ENCODING 'UTF8');

        GET DIAGNOSTICS v_rows_loaded = ROW_COUNT;

        v_end := CLOCK_TIMESTAMP();

        RAISE NOTICE '>> crm_cust_info loaded successfully';
        RAISE NOTICE '>> Rows loaded: %', v_rows_loaded;
        RAISE NOTICE '>> Load completed in % seconds',
            EXTRACT(EPOCH FROM v_end - v_start);


        ---------------------------------------------------------
        -- 2. CRM PRODUCT INFO
        ---------------------------------------------------------

        RAISE NOTICE '>> Step 2: crm_prd_info';

        RAISE NOTICE '>> Truncating bronze.crm_prd_info';

        v_start := CLOCK_TIMESTAMP();

        TRUNCATE TABLE bronze.crm_prd_info;

        v_end := CLOCK_TIMESTAMP();

        RAISE NOTICE '>> Truncate completed in % seconds',
            EXTRACT(EPOCH FROM v_end - v_start);

        RAISE NOTICE '>> Loading bronze.crm_prd_info';

        v_start := CLOCK_TIMESTAMP();

        COPY bronze.crm_prd_info (
            prd_id,
            prd_key,
            prd_nm,
            prd_cost,
            prd_line,
            prd_start_dt,
            prd_end_dt
        )
        FROM 'R:\Data engineer\sql-data-warehouse-project-main -postgres\01_datasets\source_crm\prd_info.csv'
        WITH (FORMAT CSV, HEADER, DELIMITER ',', ENCODING 'UTF8');

        GET DIAGNOSTICS v_rows_loaded = ROW_COUNT;

        v_end := CLOCK_TIMESTAMP();

        RAISE NOTICE '>> crm_prd_info loaded successfully';
        RAISE NOTICE '>> Rows loaded: %', v_rows_loaded;
        RAISE NOTICE '>> Load completed in % seconds',
            EXTRACT(EPOCH FROM v_end - v_start);


        ---------------------------------------------------------
        -- 3. CRM SALES DETAILS
        ---------------------------------------------------------

        RAISE NOTICE '>> Step 3: crm_sales_details';

        RAISE NOTICE '>> Truncating bronze.crm_sales_details';

        v_start := CLOCK_TIMESTAMP();

        TRUNCATE TABLE bronze.crm_sales_details;

        v_end := CLOCK_TIMESTAMP();

        RAISE NOTICE '>> Truncate completed in % seconds',
            EXTRACT(EPOCH FROM v_end - v_start);

        RAISE NOTICE '>> Loading bronze.crm_sales_details';

        v_start := CLOCK_TIMESTAMP();

        COPY bronze.crm_sales_details (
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
        FROM 'R:\Data engineer\sql-data-warehouse-project-main -postgres\01_datasets\source_crm\sales_details.csv'
        WITH (FORMAT CSV, HEADER, DELIMITER ',', ENCODING 'UTF8');

        GET DIAGNOSTICS v_rows_loaded = ROW_COUNT;

        v_end := CLOCK_TIMESTAMP();

        RAISE NOTICE '>> crm_sales_details loaded successfully';
        RAISE NOTICE '>> Rows loaded: %', v_rows_loaded;
        RAISE NOTICE '>> Load completed in % seconds',
            EXTRACT(EPOCH FROM v_end - v_start);


        -- =====================================================
        -- ERP TABLES
        -- =====================================================

        RAISE NOTICE ' ';
        RAISE NOTICE '========================================';
        RAISE NOTICE '          LOADING ERP TABLES';
        RAISE NOTICE '========================================';


        ---------------------------------------------------------
        -- 4. ERP CUSTOMER AZ12
        ---------------------------------------------------------

        RAISE NOTICE '>> Step 4: erp_cust_az12';

        RAISE NOTICE '>> Truncating bronze.erp_cust_az12';

        v_start := CLOCK_TIMESTAMP();

        TRUNCATE TABLE bronze.erp_cust_az12;

        v_end := CLOCK_TIMESTAMP();

        RAISE NOTICE '>> Truncate completed in % seconds',
            EXTRACT(EPOCH FROM v_end - v_start);

        RAISE NOTICE '>> Loading bronze.erp_cust_az12';

        v_start := CLOCK_TIMESTAMP();

        COPY bronze.erp_cust_az12 (
            cid,
            bdate,
            gen
        )
        FROM 'R:\Data engineer\sql-data-warehouse-project-main -postgres\01_datasets\source_erp\CUST_AZ12.csv'
        WITH (FORMAT CSV, HEADER, DELIMITER ',', ENCODING 'UTF8');

        GET DIAGNOSTICS v_rows_loaded = ROW_COUNT;

        v_end := CLOCK_TIMESTAMP();

        RAISE NOTICE '>> erp_cust_az12 loaded successfully';
        RAISE NOTICE '>> Rows loaded: %', v_rows_loaded;
        RAISE NOTICE '>> Load completed in % seconds',
            EXTRACT(EPOCH FROM v_end - v_start);


        ---------------------------------------------------------
        -- 5. ERP LOCATION A101
        ---------------------------------------------------------

        RAISE NOTICE '>> Step 5: erp_loca101';

        RAISE NOTICE '>> Truncating bronze.erp_loca101';

        v_start := CLOCK_TIMESTAMP();

        TRUNCATE TABLE bronze.erp_loca101;

        v_end := CLOCK_TIMESTAMP();

        RAISE NOTICE '>> Truncate completed in % seconds',
            EXTRACT(EPOCH FROM v_end - v_start);

        RAISE NOTICE '>> Loading bronze.erp_loca101';

        v_start := CLOCK_TIMESTAMP();

        COPY bronze.erp_loca101 (
            cid,
            cntry
        )
        FROM 'R:\Data engineer\sql-data-warehouse-project-main -postgres\01_datasets\source_erp\LOC_A101.csv'
        WITH (FORMAT CSV, HEADER, DELIMITER ',', ENCODING 'UTF8');

        GET DIAGNOSTICS v_rows_loaded = ROW_COUNT;

        v_end := CLOCK_TIMESTAMP();

        RAISE NOTICE '>> erp_loca101 loaded successfully';
        RAISE NOTICE '>> Rows loaded: %', v_rows_loaded;
        RAISE NOTICE '>> Load completed in % seconds',
            EXTRACT(EPOCH FROM v_end - v_start);


        ---------------------------------------------------------
        -- 6. ERP PRODUCT CATEGORY
        ---------------------------------------------------------

        RAISE NOTICE '>> Step 6: erp_px_cat_g1v2';

        RAISE NOTICE '>> Truncating bronze.erp_px_cat_g1v2';

        v_start := CLOCK_TIMESTAMP();

        TRUNCATE TABLE bronze.erp_px_cat_g1v2;

        v_end := CLOCK_TIMESTAMP();

        RAISE NOTICE '>> Truncate completed in % seconds',
            EXTRACT(EPOCH FROM v_end - v_start);

        RAISE NOTICE '>> Loading bronze.erp_px_cat_g1v2';

        v_start := CLOCK_TIMESTAMP();

        COPY bronze.erp_px_cat_g1v2 (
            id,
            cat,
            subcat,
            maintenance
        )
        FROM 'R:\Data engineer\sql-data-warehouse-project-main -postgres\01_datasets\source_erp\PX_CAT_G1V2.csv'
        WITH (FORMAT CSV, HEADER, DELIMITER ',', ENCODING 'UTF8');

        GET DIAGNOSTICS v_rows_loaded = ROW_COUNT;

        v_end := CLOCK_TIMESTAMP();

        RAISE NOTICE '>> erp_px_cat_g1v2 loaded successfully';
        RAISE NOTICE '>> Rows loaded: %', v_rows_loaded;
        RAISE NOTICE '>> Load completed in % seconds',
            EXTRACT(EPOCH FROM v_end - v_start);


        -- =====================================================
        -- SUCCESS SUMMARY
        -- =====================================================

        v_end := CLOCK_TIMESTAMP();

        RAISE NOTICE ' ';
        RAISE NOTICE '================================================';
        RAISE NOTICE '       BRONZE LAYER LOADED SUCCESSFULLY';
        RAISE NOTICE 'Total duration: % seconds',
            EXTRACT(EPOCH FROM v_end - v_proc_start);
        RAISE NOTICE 'End time: %', v_end;
        RAISE NOTICE '================================================';


    EXCEPTION
        WHEN OTHERS THEN

            -- Retrieve error diagnostics
            GET STACKED DIAGNOSTICS
                v_error_message = MESSAGE_TEXT,
                v_error_detail  = PG_EXCEPTION_DETAIL,
                v_error_hint    = PG_EXCEPTION_HINT,
                v_error_context = PG_EXCEPTION_CONTEXT,
                v_error_state   = RETURNED_SQLSTATE;

            RAISE NOTICE ' ';
            RAISE NOTICE '================================================';
            RAISE NOTICE '       ERROR DURING BRONZE LOADING';
            RAISE NOTICE 'SQLSTATE: %', v_error_state;
            RAISE NOTICE 'Error: %', v_error_message;
            RAISE NOTICE '================================================';

            -- Create error log table if it does not exist
            CREATE TABLE IF NOT EXISTS bronze.error_log (
                id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                procedure_name VARCHAR(255),
                error_message TEXT,
                error_detail TEXT,
                error_hint TEXT,
                error_context TEXT,
                sql_state VARCHAR(10),
                error_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            );

            -- Insert error information
            INSERT INTO bronze.error_log (
                procedure_name,
                error_message,
                error_detail,
                error_hint,
                error_context,
                sql_state
            )
            VALUES (
                'bronze.load_bronze',
                v_error_message,
                v_error_detail,
                v_error_hint,
                v_error_context,
                v_error_state
            );

            RAISE NOTICE '>> Error successfully recorded in bronze.error_log';

            RAISE NOTICE '>> Bronze Layer loading FAILED';
            RAISE NOTICE '================================================';

    END;

END;
$procedure$;