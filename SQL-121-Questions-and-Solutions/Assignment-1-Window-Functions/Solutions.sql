-- Assignment 1 — Window Functions

-- query 1:

/*SELECT emp_name,
       department,
       salary,
       DENSE_RANK() OVER (PARTITION BY department
                          ORDER BY salary DESC) AS salary_rank
FROM assignment_sql.emp_salary
ORDER BY department , salary_rank , emp_name*/

-- query 2:

/*SELECT sale_date,
       amount,
       SUM(amount) OVER (ORDER BY sale_date) AS running_total
FROM assignment_sql.daily_sales
ORDER BY sale_total*/

-- query 3:

/*SELECT product_name,
      category,
      revenue,
      rnk AS 'rank'
FROM(SELECT product_name,
            category,
            revenue,
           RANK() OVER (PARTITION BY category
                        ORDER BY revenue DESC) AS rnk
            FROM assignment_sql.product_revenue
            ) t
WHERE rnk <= 3
ORDER BY category , rnk;*/

-- query 4:

/*select order_id,
       customer_id,
       order_date,
       amount,
       LAG(amount) OVER (PARTITION BY customer_id ORDER BY order_date) AS pervious_amount,
       LEAD(amount) OVER (PARTITION BY customer_id ORDER BY order_date) AS next_amount
FROM assignment_sql.customer_orders
ORDER BY customer_id, order_date;*/

-- query 5:

/*SELECT symbol,
       trade_date,
       closing_price,
       ROUND(AVG(closing_price) OVER (PARTITION BY symbol
                                      ORDER BY trade_date
                                      ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 2) AS moving_avg_3day
FROM assignment_sql.stock_prices
ORDER BY symbol, trade_date;*/

-- query 6:

/*SELECT emp_name,
       department,
       salary,
       dept_avg_salary
FROM (SELECT emp_name,
             department,
             salary,
             ROUND(AVG(salary) OVER (PARTITION BY department), 2) AS dept_avg_salary
             FROM assignment_sql.employees
              ) t
WHERE salary > dept_avg_salary
ORDER BY department , salary DESC;*/

-- query 7:

/*SELECT product_name,
       year,
       total_sales,
       ROUND((total_sales - prev_year_sales)/ prev_year_sales * 100 , 2) AS yoy_growth_pct
FROM(SELECT product_name,
            year,
            total_sales,
            LAG(total_sales) OVER (PARTITION BY product_id
                                   ORDER BY year) AS prev_year_sales
     FROM assignment_sql.yearly_sales
) t
ORDER BY product_name , year;*/

-- query 8:

/*SELECT customer_id,
       MIN(purchase_date) AS first_purchase,
       MAX(purchase_date) AS last_purchase,
       DATEDIFF(MAX(purchase_date) , MIN(purchase_date)) AS day_as_customer
FROM assignment_sql.purchases
GROUP BY customer_id
ORDER BY customer_id;*/

-- query 9:

/*WITH numbered AS (
    SELECT user_id,
           login_date,
           ROW_NUMBER() OVER (PARTITION BY user_id
                              ORDER BY login_date) AS rn
    FROM assignment_sql.user_logins
),
grouped AS (
    SELECT user_id,
           DATE_SUB(login_date, INTERVAL rn DAY) AS grp
    FROM numbered
),
streaks AS (
    SELECT user_id, grp, COUNT(*) AS streak
    FROM grouped
    GROUP BY user_id, grp
)
SELECT user_id,
       MAX(streak) AS max_streak
FROM streaks
GROUP BY user_id
HAVING MAX(streak) >= 3
ORDER BY user_id;*/

-- query 10:

/*SELECT product_name,
       sales_amount,
       ROUND(sales_amount * 100.0 / SUM(sales_amount) OVER () , 2) AS sales_percentage
FROM assignment_sql.product_sales
ORDER BY sales_amount DESC;*/

-- query 11:

/*SELECT product_name,
       category,
       ROW_NUMBER() OVER (PARTITION BY category
                          ORDER BY product_name) AS row_num
FROM assignment_sql.products
ORDER BY category, row_num;*/

-- query 12:

/*SELECT salesperson,
       sale_month,
       sale_amount,
       SUM(sale_amount) OVER (PARTITION BY salesperson , sale_month
                              ORDER BY sale_id
                              ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS cumulative_sum
FROM assignment_sql.sales_data
ORDER BY salesperson, sale_month ,sale_id;*/

-- query 13:

/*SELECT department,
       ROUND(AVG(salary), 2) AS median_salary
FROM ranked
WHERE rn IN (FLOOR((cnt + 1) / 2), CEIL((cnt + 1) / 2))
GROUP BY department
ORDER BY department;*/

-- query 14:

/*SELECT emp_name,
       department,
       salary
FROM (SELECT emp_name,
       department,
       salary,
       DENSE_RANK() OVER (PARTITION BY department
                          ORDER BY salary DESC) AS rnk
FROM assignment_sql.emp_salaries) t
WHERE rnk = 3
ORDER BY department DESC;*/

-- query 15

/*WITH RECURSIVE all_ids AS (
    SELECT 1 AS id
    UNION ALL
    SELECT id + 1
    FROM all_ids
    WHERE id < (SELECT MAX(order_id) FROM assignment_sql.orders)
)
SELECT a.id AS missing_order_id
FROM all_ids a
LEFT JOIN assignment_sql.orders o
       ON a.id = o.order_id
WHERE o.order_id IS NULL
ORDER BY a.id;*/

-- query 16:

/*SELECT student_name,
       score,
       RANK()       OVER (ORDER BY score DESC) AS `rank`,
       DENSE_RANK() OVER (ORDER BY score DESC) AS `dense_rank`
FROM assignment_sql.student_scores
ORDER BY score DESC, student_name;*/

-- query 17:

/*SELECT txn_id,
       customer_id,
       txn_date,
       amount ,
       FIRST_VALUE(amount) OVER (PARTITION BY customer_id
                                 ORDER BY txn_date) AS frist_amount ,
       LAST_VALUE(amount) OVER (PARTITION BY customer_id
                                 ORDER BY txn_date
                                 ROWS BETWEEN UNBOUNDED PRECEDING
                                      AND UNBOUNDED FOLLOWING) AS last_amount
FROM assignment_sql.transactions
ORDER BY customer_id , txn_date;*/

-- query 18:

/*WITH RECURSIVE hierarchy AS (
    SELECT emp_id,
           emp_name,
           1 AS level,
           CAST(emp_name AS CHAR(500)) AS hierarchy_path
    FROM assignment_sql.emp_hierarchy
    WHERE manager_id IS NULL

    UNION ALL

    SELECT e.emp_id,
           e.emp_name,
           h.level + 1,
           CONCAT(h.hierarchy_path, ' -> ', e.emp_name)
    FROM assignment_sql.emp_hierarchy e
    JOIN hierarchy h
      ON e.manager_id = h.emp_id
)
SELECT emp_id,
       emp_name,
       level,
       hierarchy_path
FROM hierarchy
ORDER BY emp_id;*/

-- query 19:

/*SELECT city,
       record_date,
       temperature,
       temperature - LAG(temperature) OVER (PARTITION BY city
                                            ORDER BY record_date) AS temp_change
FROM assignment_sql.weather
ORDER BY city, record_date;*/

-- query 20:

/*SELECT emp_name,
       salary,
       NTILE(4) OVER (PARTITION BY department
                      ORDER BY salary DESC) AS quartile
FROM assignment_sql.emp_quartiles
ORDER BY department, salary DESC;*/

-- query 21:

/*SELECT product,
       SUM(CASE WHEN month = 'January'  THEN sales ELSE 0 END) AS January,
       SUM(CASE WHEN month = 'February' THEN sales ELSE 0 END) AS February,
       SUM(CASE WHEN month = 'March'    THEN sales ELSE 0 END) AS March
FROM assignment_sql.monthly_sales
GROUP BY product
ORDER BY product;*/

-- query 22:

/*SELECT customer_id, customer_name, email
FROM assignment_sql.customers
WHERE email IN (
    SELECT email
    FROM assignment_sql.customers
    GROUP BY email
    HAVING COUNT(*) > 1
)
ORDER BY email, customer_id;*/

-- query 23:

/*SELECT user_id, page_name, view_time,
       TIMESTAMPDIFF(MINUTE, view_time,
           LEAD(view_time) OVER (PARTITION BY user_id ORDER BY view_time)) AS time_on_page_mins
FROM assignment_sql.page_views
ORDER BY user_id, view_time;*/

-- query 24:

/*SELECT e1.emp_name AS employee_1, e2.emp_name AS employee_2, e1.salary
FROM assignment_sql.emp_pairs e1
JOIN assignment_sql.emp_pairs e2
  ON e1.salary = e2.salary
 AND e1.emp_id < e2.emp_id
ORDER BY e1.emp_id;*/

-- query 25:

/*SELECT store_id, order_date, order_count,
       SUM(order_count) OVER (PARTITION BY store_id
                              ORDER BY order_date
                              ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) AS rolling_3day_sum
FROM assignment_sql.store_orders
ORDER BY store_id, order_date;*/

-- query 26:

/*WITH flagged AS (
    SELECT order_id, customer_id, product_id, order_date,
           CASE WHEN ROW_NUMBER() OVER (PARTITION BY customer_id, product_id
                                        ORDER BY order_date, order_id) = 1
                THEN 1 ELSE 0 END AS is_new
    FROM assignment_sql.cust_orders
)
SELECT order_id, customer_id, product_id,
       SUM(is_new) OVER (PARTITION BY customer_id
                         ORDER BY order_date, order_id
                         ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS distinct_products_so_far
FROM flagged
ORDER BY customer_id, order_date, order_id;*/

-- query 27:

/*WITH active AS (
    SELECT status_date,
           ROW_NUMBER() OVER (ORDER BY status_date) AS rn
    FROM assignment_sql.server_status
    WHERE is_active = 1
)
SELECT MIN(status_date) AS period_start,
       MAX(status_date) AS period_end,
       COUNT(*)         AS days_active
FROM active
GROUP BY DATE_SUB(status_date, INTERVAL rn DAY)
ORDER BY period_start;*/

-- query 28:

/*SELECT emp_name, salary,
       ROUND(PERCENT_RANK() OVER (ORDER BY salary), 2) AS percent_rank_val,
       ROUND(CUME_DIST()    OVER (ORDER BY salary), 2) AS cume_dist_val
FROM assignment_sql.emp_dist
ORDER BY salary;*/

-- query 29:

/*SELECT id, value,
       SUM(value) OVER (PARTITION BY category
                        ORDER BY value, id
                        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS rows_sum,
       SUM(value) OVER (PARTITION BY category
                        ORDER BY value
                        RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS range_sum
FROM assignment_sql.frame_demo
ORDER BY value, id;*/

-- query 30:

/*WITH monthly AS (
    SELECT DATE_FORMAT(txn_date, '%Y-%m') AS month,
           customer_id,
           SUM(amount) AS customer_spend
    FROM assignment_sql.sales_transactions
    GROUP BY DATE_FORMAT(txn_date, '%Y-%m'), customer_id
),
ranked AS (
    SELECT month, customer_id, customer_spend,
           SUM(customer_spend) OVER (PARTITION BY month) AS monthly_total,
           ROW_NUMBER() OVER (PARTITION BY month
                              ORDER BY customer_spend DESC) AS rn
    FROM monthly
)
SELECT month,
       customer_id AS top_customer_id,
       customer_spend,
       monthly_total,
       ROUND(customer_spend * 100.0 / monthly_total, 2) AS pct_of_monthly
FROM ranked
WHERE rn = 1
ORDER BY month;*/
