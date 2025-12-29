WITH base AS (
    SELECT
        sale_date,
        SUM(total_amount) AS total_amount
    FROM wf_study.sales
    GROUP BY sale_date
),
lagged AS (
    SELECT
        sale_date,
        total_amount,
        LAG(total_amount) OVER (ORDER BY sale_date ASC) AS prev_total_amount
    FROM base
)
SELECT
    sale_date,
    total_amount,
    prev_total_amount,
    CAST(
        (
            CASE
                WHEN prev_total_amount IS NULL
                     OR total_amount - prev_total_amount = 0
                THEN 1
                ELSE total_amount - prev_total_amount
            END
            / total_amount
        ) * 100
        AS DECIMAL(10, 1)
    ) AS variation
FROM lagged;
