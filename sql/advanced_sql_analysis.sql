
WITH contract_summary AS (

    SELECT
        contract,

        COUNT(*) AS total_customers,

        SUM(churn_flag) AS churned_customers,

        AVG(churn_flag) * 100 AS churn_rate

    FROM customer_churn_analysis

    GROUP BY contract

)

SELECT
    contract,
    total_customers,
    churned_customers,

    ROUND(churn_rate, 2) AS churn_rate_percentage

FROM contract_summary

ORDER BY churn_rate DESC;






WITH segment_summary AS (

    SELECT
        contract,
        tenure_group,
        COUNT(*) AS total_customers,
        SUM(churn_flag) AS churned_customers,
        AVG(churn_flag) * 100 AS churn_rate

    FROM customer_churn_analysis

    GROUP BY contract, tenure_group

),

high_risk_segments AS (

    SELECT
        contract,
        tenure_group,
        total_customers,
        churned_customers,
        ROUND(churn_rate, 2) AS churn_rate_percentage

    FROM segment_summary

    WHERE churn_rate > 30

)

SELECT *
FROM high_risk_segments
ORDER BY churn_rate_percentage DESC;



SELECT
    customer_id,
    contract,
    monthly_charges,
    churn,

    ROW_NUMBER() OVER (
        ORDER BY monthly_charges DESC
    ) AS customer_rank

FROM customers

ORDER BY monthly_charges DESC

LIMIT 20;



SELECT
    customer_id,
    contract,
    monthly_charges,
    churn,

    ROW_NUMBER() OVER (
        PARTITION BY contract
        ORDER BY monthly_charges DESC
    ) AS rank_within_contract

FROM customers

ORDER BY
    contract,
    rank_within_contract;















WITH ranked_customers AS (

    SELECT
        customer_id,
        contract,
        monthly_charges,
        churn,

        ROW_NUMBER() OVER (
            PARTITION BY contract
            ORDER BY monthly_charges DESC, customer_id
        ) AS customer_rank

    FROM customers

)

SELECT
    customer_id,
    contract,
    monthly_charges,
    churn,
    customer_rank

FROM ranked_customers

WHERE customer_rank <= 5

ORDER BY
    contract,
    customer_rank;



WITH tenure_summary AS (
    SELECT
        CASE
            WHEN tenure BETWEEN 0 AND 12 THEN '0-12 months'
            WHEN tenure BETWEEN 13 AND 24 THEN '13-24 months'
            WHEN tenure BETWEEN 25 AND 36 THEN '25-36 months'
            WHEN tenure BETWEEN 37 AND 48 THEN '37-48 months'
            WHEN tenure BETWEEN 49 AND 72 THEN '49-72 months'
        END AS tenure_group,

        MIN(tenure) AS group_order,
        COUNT(*) AS total_customers,
        SUM(churn_flag) AS churned_customers,
        AVG(churn_flag) * 100 AS churn_rate

    FROM customer_churn_analysis

    GROUP BY
        CASE
            WHEN tenure BETWEEN 0 AND 12 THEN '0-12 months'
            WHEN tenure BETWEEN 13 AND 24 THEN '13-24 months'
            WHEN tenure BETWEEN 25 AND 36 THEN '25-36 months'
            WHEN tenure BETWEEN 37 AND 48 THEN '37-48 months'
            WHEN tenure BETWEEN 49 AND 72 THEN '49-72 months'
        END
),

churn_comparison AS (
    SELECT
        tenure_group,
        group_order,
        total_customers,
        churned_customers,
        churn_rate,

        LAG(churn_rate) OVER (
            ORDER BY group_order
        ) AS previous_churn_rate

    FROM tenure_summary
)

SELECT
    tenure_group,
    total_customers,
    churned_customers,
    ROUND(churn_rate, 2) AS churn_rate_percentage,
    ROUND(previous_churn_rate, 2) AS previous_churn_rate,

    ROUND(
        churn_rate - previous_churn_rate, 2
    ) AS change_in_percentage_points

FROM churn_comparison
ORDER BY group_order;





WITH tenure_summary AS (
    SELECT
        CASE
            WHEN tenure BETWEEN 0 AND 12 THEN '0-12 months'
            WHEN tenure BETWEEN 13 AND 24 THEN '13-24 months'
            WHEN tenure BETWEEN 25 AND 36 THEN '25-36 months'
            WHEN tenure BETWEEN 37 AND 48 THEN '37-48 months'
            WHEN tenure BETWEEN 49 AND 72 THEN '49-72 months'
        END AS tenure_group,

        MIN(tenure) AS group_order,
        AVG(churn_flag) * 100 AS churn_rate

    FROM customer_churn_analysis

    GROUP BY
        CASE
            WHEN tenure BETWEEN 0 AND 12 THEN '0-12 months'
            WHEN tenure BETWEEN 13 AND 24 THEN '13-24 months'
            WHEN tenure BETWEEN 25 AND 36 THEN '25-36 months'
            WHEN tenure BETWEEN 37 AND 48 THEN '37-48 months'
            WHEN tenure BETWEEN 49 AND 72 THEN '49-72 months'
        END
)

SELECT
    tenure_group,
    ROUND(churn_rate, 2) AS current_churn_rate,

    ROUND(
        LEAD(churn_rate) OVER (
            ORDER BY group_order
        ), 2
    ) AS next_group_churn_rate

FROM tenure_summary
ORDER BY group_order;













SELECT
    contract,

    COUNT(*) AS total_customers,

    COUNT(*) FILTER (
        WHERE churn = 'Yes'
    ) AS churned_customers,

    COUNT(*) FILTER (
        WHERE churn = 'No'
    ) AS retained_customers,

    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE churn = 'Yes'
        ) / COUNT(*),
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

    COUNT(*) FILTER (
        WHERE churn = 'No'
    ) AS retained_customers,

    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE churn = 'Yes'
        ) / COUNT(*),
        2
    ) AS churn_rate_percentage,

    ROUND(
        AVG(monthly_charges),
        2
    ) AS average_monthly_charges

FROM customers

GROUP BY payment_method

ORDER BY churn_rate_percentage DESC;






SELECT
    contract,

    COUNT(*) AS total_customers,

    COUNT(*) FILTER (
        WHERE payment_method = 'Electronic check'
    ) AS electronic_check_customers,

    COUNT(*) FILTER (
        WHERE churn = 'Yes'
          AND payment_method = 'Electronic check'
    ) AS electronic_check_churned,

    COUNT(*) FILTER (
        WHERE churn = 'No'
          AND payment_method = 'Electronic check'
    ) AS electronic_check_retained,

    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE churn = 'Yes'
              AND payment_method = 'Electronic check'
        )
        / NULLIF(
            COUNT(*) FILTER (
                WHERE payment_method = 'Electronic check'
            ), 0
        ),
        2
    ) AS electronic_check_churn_rate

FROM customers

GROUP BY contract

ORDER BY electronic_check_churn_rate DESC;




WITH customer_segments AS (
    SELECT
        contract,

        CASE
            WHEN tenure BETWEEN 0 AND 12 THEN '0-12 months'
            WHEN tenure BETWEEN 13 AND 24 THEN '13-24 months'
            WHEN tenure BETWEEN 25 AND 36 THEN '25-36 months'
            WHEN tenure BETWEEN 37 AND 48 THEN '37-48 months'
            WHEN tenure BETWEEN 49 AND 72 THEN '49-72 months'
        END AS tenure_group,

        COUNT(*) AS total_customers,

        SUM(churn_flag) AS churned_customers,

        AVG(churn_flag) * 100 AS churn_rate

    FROM customer_churn_analysis

    GROUP BY
        contract,
        CASE
            WHEN tenure BETWEEN 0 AND 12 THEN '0-12 months'
            WHEN tenure BETWEEN 13 AND 24 THEN '13-24 months'
            WHEN tenure BETWEEN 25 AND 36 THEN '25-36 months'
            WHEN tenure BETWEEN 37 AND 48 THEN '37-48 months'
            WHEN tenure BETWEEN 49 AND 72 THEN '49-72 months'
        END
),

classified_segments AS (
    SELECT
        *,

        CASE
            WHEN churn_rate >= 40 THEN 'High Priority'
            WHEN churn_rate >= 20 THEN 'Medium Priority'
            ELSE 'Low Priority'
        END AS retention_priority

    FROM customer_segments
)

SELECT
    contract,
    tenure_group,
    total_customers,
    churned_customers,
    ROUND(churn_rate, 2) AS churn_rate_percentage,
    retention_priority

FROM classified_segments

ORDER BY
    churn_rate DESC,
    total_customers DESC;