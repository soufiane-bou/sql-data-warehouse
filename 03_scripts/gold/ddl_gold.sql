CREATE TABLE gold.dim_customer
(
    customer_key BIGINT GENERATED ALWAYS AS IDENTITY,--Surrogate Key
    customer_id INT  ,
    customer_number VARCHAR(50),

    first_name VARCHAR(100),
    last_name VARCHAR(100),
    marital_status VARCHAR(50),
    gender VARCHAR(50),
    birth_date DATE,
    country VARCHAR(100),

    cst_create_date DATE,

    CONSTRAINT pk_dim_customer
        PRIMARY KEY (customer_key)

   
);


CREATE TABLE gold.dim_product
(
    product_key BIGINT GENERATED ALWAYS AS IDENTITY,--Surrogate Key

    product_id INT  ,
    product_number VARCHAR(50)  ,

    category_id VARCHAR(50),
    product_name VARCHAR(255),
    product_cost NUMERIC(12,2),
    product_line VARCHAR(100),
    product_category VARCHAR(100),
    product_subcategory VARCHAR(100),
    maintenance VARCHAR(100),

    prd_start_dt DATE,

    CONSTRAINT pk_dim_product
        PRIMARY KEY (product_key)

);


CREATE TABLE gold.fact_sales
(
    order_number    VARCHAR(50) NOT NULL,

    product_key    BIGINT NOT NULL,
    customer_key   BIGINT NOT NULL,

    order_date     DATE,
    ship_date      DATE,
    due_date       DATE,

    sales_amount   NUMERIC(12,2),
    sales_quantity INT,
    price          NUMERIC(12,2)

    
);

