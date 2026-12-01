-- =============================================================
-- Silver Layer DDL
-- Creates silver schema tables if they do not already exist.
-- =============================================================

CREATE SCHEMA IF NOT EXISTS silver;

-- Customer information
CREATE TABLE IF NOT EXISTS silver.crm_cust_info (
    cst_id              INTEGER,
    cst_key             VARCHAR(50),
    cst_firstname       VARCHAR(50),
    cst_lastname        VARCHAR(50),
    cst_marital_status  VARCHAR(20),
    cst_gndr            VARCHAR(20),
    cst_create_date     DATE,
    dwh_create_time date default current_timestamp
);

-- Product information

 CREATE TABLE IF NOT EXISTS silver.crm_prd_info (
    prd_id        INTEGER,
    prd_key       VARCHAR(50),
	cat_id		  VARCHAR(20),
    prd_nm        VARCHAR(100),
    prd_cost      NUMERIC(10,2),
    prd_line      VARCHAR(50),
    prd_start_dt  DATE,
    prd_end_dt    DATE ,
	dwh_create_time date default current_timestamp
);

-- Sales details
CREATE TABLE IF NOT EXISTS silver.crm_sales_details (
    sls_ord_num   VARCHAR(50),
    sls_prd_key   VARCHAR(50),
    sls_cust_id   INTEGER,
    sls_order_dt  VARCHAR(10),
    sls_ship_dt   VARCHAR(10),
    sls_due_dt    VARCHAR(10),
    sls_sales     NUMERIC(12,2),
    sls_quantity  INTEGER,
    sls_price     NUMERIC(12,2),
    dwh_create_time date default current_timestamp
);

-- ERP source tables

-- Customer
CREATE TABLE IF NOT EXISTS silver.erp_cust_az12 (
    cid    VARCHAR(50),
    bdate  DATE,
    gen    VARCHAR(20),
    dwh_create_time date default current_timestamp
);

-- Location
CREATE TABLE IF NOT EXISTS silver.erp_loca101 (
    cid    VARCHAR(50),
    cntry  VARCHAR(100),
    dwh_create_time date default current_timestamp
);

-- Product category data
CREATE TABLE IF NOT EXISTS silver.erp_px_cat_g1v2 (
    id           VARCHAR(50),
    cat          VARCHAR(100),
    subcat       VARCHAR(100),
    maintenance  VARCHAR(10),
    dwh_create_time date default current_timestamp
);

