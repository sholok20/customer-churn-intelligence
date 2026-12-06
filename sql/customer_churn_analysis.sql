
CREATE TABLE customers (
    customer_id VARCHAR(20) PRIMARY KEY,
    gender VARCHAR(10) NOT NULL,
    senior_citizen SMALLINT NOT NULL CHECK (senior_citizen IN (0, 1)),
    partner VARCHAR(5) NOT NULL,
    dependents VARCHAR(5) NOT NULL,
    tenure INTEGER NOT NULL CHECK (tenure >= 0),
    phone_service VARCHAR(5) NOT NULL,
    multiple_lines VARCHAR(25) NOT NULL,
    internet_service VARCHAR(20) NOT NULL,
    online_security VARCHAR(25) NOT NULL,
    online_backup VARCHAR(25) NOT NULL,
    device_protection VARCHAR(25) NOT NULL,
    tech_support VARCHAR(25) NOT NULL,
    streaming_tv VARCHAR(25) NOT NULL,
    streaming_movies VARCHAR(25) NOT NULL,
    contract VARCHAR(20) NOT NULL,
    paperless_billing VARCHAR(5) NOT NULL,
    payment_method VARCHAR(35) NOT NULL,
    monthly_charges NUMERIC(10, 2) NOT NULL CHECK (monthly_charges >= 0),
    total_charges NUMERIC(10, 2) NOT NULL CHECK (total_charges >= 0),
    churn VARCHAR(5) NOT NULL CHECK (churn IN ('Yes', 'No'))
);
SELECT *
FROM customers
LIMIT 5;

SELECT
    column_name,
    data_type,
    is_nullable
FROM information_schema.columns
WHERE table_name = 'customers'
ORDER BY ordinal_position;





SELECT COUNT(*) AS total_customers
FROM customers;


SELECT *
FROM customers
LIMIT 10;

SELECT COUNT(*) AS total_customers
FROM customers;

SELECT
    customer_id,
    COUNT(*) AS occurrences
FROM customers
GROUP BY customer_id
HAVING COUNT(*) > 1;


SELECT
    COUNT(*) FILTER (WHERE customer_id IS NULL) AS missing_customer_id,
    COUNT(*) FILTER (WHERE gender IS NULL) AS missing_gender,
    COUNT(*) FILTER (WHERE tenure IS NULL) AS missing_tenure,
    COUNT(*) FILTER (WHERE monthly_charges IS NULL) AS missing_monthly_charges,
    COUNT(*) FILTER (WHERE total_charges IS NULL) AS missing_total_charges,
    COUNT(*) FILTER (WHERE churn IS NULL) AS missing_churn
FROM customers;

SELECT DISTINCT churn
FROM customers
ORDER BY churn;

SELECT
    contract,
    COUNT(*) AS customer_count
FROM customers
GROUP BY contract
ORDER BY customer_count DESC;


SELECT
    payment_method,
    COUNT(*) AS customer_count
FROM customers
GROUP BY payment_method
ORDER BY customer_count DESC;

SELECT
    MIN(tenure) AS min_tenure,
    MAX(tenure) AS max_tenure,
    MIN(monthly_charges) AS min_monthly_charges,
    MAX(monthly_charges) AS max_monthly_charges,
    MIN(total_charges) AS min_total_charges,
    MAX(total_charges) AS max_total_charges
FROM customers;

SELECT
    churn,
    COUNT(*) AS customer_count,
    ROUND(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER (),
        2
    ) AS percentage
FROM customers
GROUP BY churn
ORDER BY churn;


SELECT COUNT(*) AS empty_customer_ids
FROM customers
WHERE TRIM(customer_id) = '';


SELECT
    COUNT(*) AS total_customers,

    COUNT(*) FILTER (
        WHERE churn = 'Yes'
    ) AS churned_customers,

    COUNT(*) FILTER (
        WHERE churn = 'No'
    ) AS retained_customers,

    ROUND(
        COUNT(*) FILTER (WHERE churn = 'Yes') * 100.0
        / COUNT(*),
        2
    ) AS churn_rate_percentage

FROM customers;


SELECT
    contract,

    COUNT(*) AS total_customers,

    COUNT(*) FILTER (
        WHERE churn = 'Yes'
    ) AS churned_customers,

    ROUND(
        COUNT(*) FILTER (WHERE churn = 'Yes') * 100.0
        / COUNT(*),
        2
    ) AS churn_rate_percentage

FROM customers

GROUP BY contract

ORDER BY churn_rate_percentage DESC;



SELECT
    payment_method,

    COUNT(*) AS total_customers,

    COUNT(*) FILTER (
        WHERE churn = 'Yes'
    ) AS churned_customers,

    ROUND(
        COUNT(*) FILTER (WHERE churn = 'Yes') * 100.0
        / COUNT(*),
        2
    ) AS churn_rate_percentage

FROM customers

GROUP BY payment_method

ORDER BY churn_rate_percentage DESC;



SELECT
    CASE
        WHEN tenure BETWEEN 0 AND 12 THEN '0-12 months'
        WHEN tenure BETWEEN 13 AND 24 THEN '13-24 months'
        WHEN tenure BETWEEN 25 AND 36 THEN '25-36 months'
        WHEN tenure BETWEEN 37 AND 48 THEN '37-48 months'
        WHEN tenure BETWEEN 49 AND 72 THEN '49-72 months'
    END AS tenure_group,

    COUNT(*) AS total_customers,

    COUNT(*) FILTER (
        WHERE churn = 'Yes'
    ) AS churned_customers,

    ROUND(
        COUNT(*) FILTER (WHERE churn = 'Yes') * 100.0
        / COUNT(*),
        2
    ) AS churn_rate_percentage

FROM customers

GROUP BY
    CASE
        WHEN tenure BETWEEN 0 AND 12 THEN '0-12 months'
        WHEN tenure BETWEEN 13 AND 24 THEN '13-24 months'
        WHEN tenure BETWEEN 25 AND 36 THEN '25-36 months'
        WHEN tenure BETWEEN 37 AND 48 THEN '37-48 months'
        WHEN tenure BETWEEN 49 AND 72 THEN '49-72 months'
    END

ORDER BY MIN(tenure);



SELECT
    internet_service,
    tech_support,

    COUNT(*) AS total_customers,

    COUNT(*) FILTER (
        WHERE churn = 'Yes'
    ) AS churned_customers,

    ROUND(
        COUNT(*) FILTER (WHERE churn = 'Yes') * 100.0
        / COUNT(*),
        2
    ) AS churn_rate_percentage

FROM customers

GROUP BY
    internet_service,
    tech_support

ORDER BY
    internet_service,
    tech_support;




CREATE OR REPLACE VIEW customer_churn_analysis AS

SELECT
    customer_id,
    gender,
    senior_citizen,
    partner,
    dependents,
    tenure,
    monthly_charges,
    total_charges,
    contract,
    payment_method,
    internet_service,
    tech_support,
    churn,

    CASE
        WHEN tenure BETWEEN 0 AND 12 THEN '0-12 months'
        WHEN tenure BETWEEN 13 AND 24 THEN '13-24 months'
        WHEN tenure BETWEEN 25 AND 36 THEN '25-36 months'
        WHEN tenure BETWEEN 37 AND 48 THEN '37-48 months'
        WHEN tenure BETWEEN 49 AND 72 THEN '49-72 months'
    END AS tenure_group,

    CASE
        WHEN churn = 'Yes' THEN 1
        ELSE 0
    END AS churn_flag

FROM customers;





SELECT *
FROM customer_churn_analysis
LIMIT 10;


SELECT
    churn,
    churn_flag,
    COUNT(*) AS customer_count
FROM customer_churn_analysis
GROUP BY churn, churn_flag
ORDER BY churn_flag;





SELECT
    contract,
    tenure_group,

    COUNT(*) AS total_customers,

    SUM(churn_flag) AS churned_customers,

    ROUND(
        AVG(churn_flag) * 100,
        2
    ) AS churn_rate_percentage

FROM customer_churn_analysis

GROUP BY
    contract,
    tenure_group

ORDER BY
    churn_rate_percentage DESC;

