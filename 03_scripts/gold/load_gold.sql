

CREATE OR REPLACE PROCEDURE gold.load_gold()
LANGUAGE plpgsql
AS $procedure$

DECLARE
    v_start_time       TIMESTAMP;
    v_end_time         TIMESTAMP;
    v_batch_duration  INTERVAL;
    v_rows_inserted   BIGINT;

BEGIN

    -- Create error log table if it does not exist
    CREATE TABLE IF NOT EXISTS gold.error_log
    (
        id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
        error_log TEXT,
        error_time TIMESTAMP DEFAULT clock_timestamp()
    );

    v_start_time := clock_timestamp();

    RAISE NOTICE '=========================================';
    RAISE NOTICE 'Loading Gold Layer';
    RAISE NOTICE 'Start time: %', v_start_time;
    RAISE NOTICE '=========================================';

    BEGIN

        ------------------------------------------------
        -- 1. TRUNCATE GOLD TABLES
        ------------------------------------------------

        RAISE NOTICE '>> Truncating Gold tables';

        TRUNCATE TABLE
            gold.fact_sales,
            gold.dim_customer,
            gold.dim_product
        RESTART IDENTITY;

        RAISE NOTICE '>> Gold tables truncated successfully';


        ------------------------------------------------
        -- 2. LOAD DIM_CUSTOMER
        ------------------------------------------------

        RAISE NOTICE '-----------------------------------------';
        RAISE NOTICE '>> Loading gold.dim_customer';

        INSERT INTO gold.dim_customer
        (
            customer_id,
            customer_number,
            first_name,
            last_name,
            marital_status,
            gender,
            birth_date,
            country,
            cst_create_date
        )

        SELECT
            cc.cst_id AS customer_id,
            cc.cst_key AS customer_number,
            cc.cst_firstname AS first_name,
            cc.cst_lastname AS last_name,
            cc.cst_marital_status AS marital_status,

            CASE
                WHEN cc.cst_gndr <> 'not defined'
                    THEN cc.cst_gndr
                ELSE COALESCE(ec.gen, 'not defined')
            END AS gender,

            ec.bdate AS birth_date,
            el.cntry AS country,
            cc.cst_create_date

        FROM silver.crm_cust_info cc

        LEFT JOIN silver.erp_cust_az12 ec
            ON cc.cst_key = ec.cid

        LEFT JOIN silver.erp_loca101 el
            ON cc.cst_key = el.cid;

        GET DIAGNOSTICS v_rows_inserted = ROW_COUNT;

        RAISE NOTICE '>> dim_customer: % rows inserted', v_rows_inserted;


        ------------------------------------------------
        -- 3. LOAD DIM_PRODUCT
        ------------------------------------------------

        RAISE NOTICE '-----------------------------------------';
        RAISE NOTICE '>> Loading gold.dim_product';

        INSERT INTO gold.dim_product
        (
            product_id,
            product_number,
            category_id,
            product_name,
            product_cost,
            product_line,
            product_category,
            product_subcategory,
            maintenance,
            prd_start_dt
        )

        SELECT
            cp.prd_id AS product_id,
            cp.prd_key AS product_number,
            cp.cat_id AS category_id,
            cp.prd_nm AS product_name,
            cp.prd_cost AS product_cost,
            cp.prd_line AS product_line,
            ec.cat AS product_category,
            ec.subcat AS product_subcategory,
            ec.maintenance,
            cp.prd_start_dt

        FROM silver.crm_prd_info cp

        LEFT JOIN silver.erp_px_cat_g1v2 ec
            ON cp.cat_id = ec.id

        WHERE cp.prd_end_dt IS NULL;

        GET DIAGNOSTICS v_rows_inserted = ROW_COUNT;

        RAISE NOTICE '>> dim_product: % rows inserted', v_rows_inserted;


        ------------------------------------------------
        -- 4. LOAD FACT_SALES
        ------------------------------------------------

        RAISE NOTICE '-----------------------------------------';
        RAISE NOTICE '>> Loading gold.fact_sales';

        INSERT INTO gold.fact_sales
        (
            order_number,
            customer_key,
            product_key,
            order_date,
            ship_date,
            due_date,
            sales_amount,
            sales_quantity,
            price
        )

        SELECT
            sc.sls_ord_num AS order_number,
            dc.customer_key,
            dp.product_key,

            CAST(sc.sls_order_dt AS DATE) AS order_date,
            CAST(sc.sls_ship_dt AS DATE) AS ship_date,
            CAST(sc.sls_due_dt AS DATE) AS due_date,

            sc.sls_sales AS sales_amount,
            sc.sls_quantity AS sales_quantity,
            sc.sls_price AS price

        FROM silver.crm_sales_details sc

        LEFT JOIN gold.dim_customer dc
            ON sc.sls_cust_id = dc.customer_id

        LEFT JOIN gold.dim_product dp
            ON sc.sls_prd_key = dp.product_number;

        GET DIAGNOSTICS v_rows_inserted = ROW_COUNT;

        RAISE NOTICE '>> fact_sales: % rows inserted', v_rows_inserted;


        ------------------------------------------------
        -- 5. FINISH
        ------------------------------------------------

        v_end_time := clock_timestamp();

        v_batch_duration := v_end_time - v_start_time;

        RAISE NOTICE '=========================================';
        RAISE NOTICE 'Gold Layer Loading Completed Successfully';
        RAISE NOTICE 'Start time: %', v_start_time;
        RAISE NOTICE 'End time: %', v_end_time;
        RAISE NOTICE 'Total duration: %', v_batch_duration;
        RAISE NOTICE '=========================================';


    EXCEPTION
        WHEN OTHERS THEN

            RAISE NOTICE '=========================================';
            RAISE NOTICE 'ERROR OCCURRED WHILE LOADING GOLD LAYER';
            RAISE NOTICE 'Error message: %', SQLERRM;
            RAISE NOTICE 'SQLSTATE: %', SQLSTATE;
            RAISE NOTICE '=========================================';

            INSERT INTO gold.error_log
            (
                error_log,
                error_time
            )
            VALUES
            (
                SQLERRM,
                clock_timestamp()
            );

            RAISE;

    END;

END;

$procedure$;