-- Assignment 3 — SQL Analytics

-- query 1:

/*WITH m AS (
    SELECT DISTINCT customer_id,
           DATE_SUB(purchase_date, INTERVAL DAYOFMONTH(purchase_date) - 1 DAY) AS mon
    FROM assignment_sql.purchases_ret
)
SELECT DATE_FORMAT(c.mon, '%Y-%m')                              AS month,
       COUNT(*)                                                 AS total_customers,
       COUNT(p.customer_id)                                     AS retained_customers,
       ROUND(COUNT(p.customer_id) * 100.0 / COUNT(*), 2)        AS retention_rate
FROM m c
LEFT JOIN m p
       ON p.customer_id = c.customer_id
      AND p.mon = DATE_SUB(c.mon, INTERVAL 1 MONTH)
GROUP BY c.mon
ORDER BY c.mon;*/

-- query 2:

/*SELECT c.product_id,
       c.cogs,
       i.avg_inventory,
       ROUND(c.cogs / i.avg_inventory, 2) AS turnover_ratio
FROM (SELECT product_id, SUM(quantity_sold * unit_cost) AS cogs
      FROM assignment_sql.sales_inv
      GROUP BY product_id) c
JOIN (SELECT product_id, AVG(quantity * unit_cost) AS avg_inventory
      FROM assignment_sql.inventory
      GROUP BY product_id) i
  ON c.product_id = i.product_id;*/

-- query 3:

/*SELECT event_type,
       COUNT(DISTINCT user_id) AS user_count,
       ROUND(COUNT(DISTINCT user_id) * 100.0 /
             (SELECT COUNT(DISTINCT user_id)
              FROM assignment_sql.user_events
              WHERE event_type = 'Visit'), 2) AS conversion_rate
FROM assignment_sql.user_events
GROUP BY event_type
ORDER BY FIELD(event_type, 'Visit', 'Signup', 'Purchase');*/

-- query 4:

/*WITH prev AS (
    SELECT user_id, view_time,
           LAG(view_time) OVER (PARTITION BY user_id ORDER BY view_time) AS prev_time
    FROM assignment_sql.page_views_sess
),
flagged AS (
    SELECT user_id, view_time,
           CASE WHEN prev_time IS NULL
                  OR TIMESTAMPDIFF(SECOND, prev_time, view_time) > 1800
                THEN 1 ELSE 0 END AS new_session
    FROM prev
),
numbered AS (
    SELECT user_id, view_time,
           SUM(new_session) OVER (PARTITION BY user_id
                                  ORDER BY view_time
                                  ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS session_id
    FROM flagged
)
SELECT user_id, session_id,
       MIN(view_time) AS session_start,
       MAX(view_time) AS session_end,
       COUNT(*)       AS page_count
FROM numbered
GROUP BY user_id, session_id
ORDER BY user_id, session_id;*/

-- query 5:

/*SELECT a.product_name AS product_1,
       b.product_name AS product_2,
       COUNT(*)       AS times_together
FROM assignment_sql.order_items_mba a
JOIN assignment_sql.order_items_mba b
  ON a.order_id = b.order_id
 AND a.product_id < b.product_id
GROUP BY a.product_name, b.product_name
ORDER BY times_together DESC, product_1, product_2;*/

-- query 6:

/*WITH RECURSIVE dates AS (
    SELECT MIN(sale_date) AS d FROM assignment_sql.daily_sales_gap
    UNION ALL
    SELECT DATE_ADD(d, INTERVAL 1 DAY)
    FROM dates
    WHERE d < (SELECT MAX(sale_date) FROM assignment_sql.daily_sales_gap)
)
SELECT dt.d AS sale_date,
       COALESCE(s.amount, 0) AS amount
FROM dates dt
LEFT JOIN assignment_sql.daily_sales_gap s
       ON s.sale_date = dt.d
ORDER BY dt.d;*/

-- query 7:

/*WITH x AS (
    SELECT u.user_id,
           DATE_FORMAT(u.signup_date, '%Y-%m') AS cohort_month,
           (YEAR(a.activity_date) * 12 + MONTH(a.activity_date))
         - (YEAR(u.signup_date)   * 12 + MONTH(u.signup_date)) AS mdiff
    FROM assignment_sql.users_cohort u
    LEFT JOIN assignment_sql.user_activity a
           ON a.user_id = u.user_id
)
SELECT cohort_month,
       COUNT(DISTINCT CASE WHEN mdiff = 0 THEN user_id END) AS month_0,
       COUNT(DISTINCT CASE WHEN mdiff = 1 THEN user_id END) AS month_1,
       COUNT(DISTINCT CASE WHEN mdiff = 2 THEN user_id END) AS month_2
FROM x
GROUP BY cohort_month
ORDER BY cohort_month;*/

-- query 8:

/*SELECT txn_id, customer_id, amount,
       ROUND(avg_amt, 2) AS avg_amt,
       ROUND(std_dev, 2) AS std_dev,
       'Yes' AS is_suspicious
FROM (
    SELECT txn_id, customer_id, amount,
           AVG(amount)        OVER (PARTITION BY customer_id) AS avg_amt,
           STDDEV_POP(amount) OVER (PARTITION BY customer_id) AS std_dev
    FROM assignment_sql.transactions_susp
) t
WHERE ABS(amount - avg_amt) > 2 * std_dev;*/

-- query 9:

/*SELECT product_name,
       COUNT(DISTINCT customer_id) AS laptop_buyers_count
FROM assignment_sql.purchases_rec
WHERE product_name <> 'Laptop'
  AND customer_id IN (SELECT customer_id
                      FROM assignment_sql.purchases_rec
                      WHERE product_name = 'Laptop')
GROUP BY product_name
ORDER BY laptop_buyers_count DESC, product_name;*/

-- query 10:

/*SELECT d.login_date,
       COUNT(DISTINCT l.user_id) AS unique_users_7day
FROM (SELECT DISTINCT login_date FROM assignment_sql.user_logins_7d) d
JOIN assignment_sql.user_logins_7d l
  ON l.login_date BETWEEN DATE_SUB(d.login_date, INTERVAL 6 DAY) AND d.login_date
GROUP BY d.login_date
ORDER BY d.login_date;*/

-- query 11:

/*WITH first_touch AS (
    SELECT customer_id, channel,
           ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY touch_date) AS rn
    FROM assignment_sql.marketing_touches
)
SELECT f.channel,
       COUNT(*)             AS customer_count,
       SUM(r.total_revenue) AS total_revenue
FROM first_touch f
JOIN assignment_sql.customer_revenue r ON r.customer_id = f.customer_id
WHERE f.rn = 1
GROUP BY f.channel
ORDER BY f.channel;*/

-- query 12:

/*SELECT customer_id,
       MAX(purchase_date) AS last_purchase_date,
       DATEDIFF('2024-03-01', MAX(purchase_date)) AS days_since_last
FROM assignment_sql.customer_purchases
GROUP BY customer_id
HAVING DATEDIFF('2024-03-01', MAX(purchase_date)) >= 60
ORDER BY customer_id;*/

-- query 13:

/*SELECT product_id, price_date,
       ROUND(price_change, 2) AS price_change,
       ROUND(qty_change, 2)   AS qty_change,
       ROUND(qty_change / price_change, 2) AS elasticity
FROM (
    SELECT product_id, price_date,
           (price - LAG(price) OVER (PARTITION BY product_id ORDER BY price_date))
             * 100.0 / LAG(price) OVER (PARTITION BY product_id ORDER BY price_date) AS price_change,
           (quantity_sold - LAG(quantity_sold) OVER (PARTITION BY product_id ORDER BY price_date))
             * 100.0 / LAG(quantity_sold) OVER (PARTITION BY product_id ORDER BY price_date) AS qty_change
    FROM assignment_sql.price_history
) t
WHERE price_change IS NOT NULL
ORDER BY product_id, price_date;*/

-- query 14:

/*SELECT test_group,
       COUNT(*)       AS total_users,
       SUM(converted) AS conversions,
       ROUND(AVG(converted) * 100, 2) AS conversion_rate
FROM assignment_sql.ab_test
GROUP BY test_group
ORDER BY test_group;*/

-- query 15:

/*SELECT CASE WHEN total_spent < 1000  THEN 'Low'
            WHEN total_spent <= 5000 THEN 'Medium'
            ELSE 'High' END AS ltv_tier,
       COUNT(*)         AS customer_count,
       SUM(total_spent) AS total_revenue
FROM assignment_sql.customer_ltv
GROUP BY ltv_tier
ORDER BY FIELD(ltv_tier, 'Low', 'Medium', 'High');*/

-- query 16:

/*SELECT a.room_id,
       a.booking_id AS booking1_id, a.guest_name AS guest1,
       b.booking_id AS booking2_id, b.guest_name AS guest2
FROM assignment_sql.room_bookings a
JOIN assignment_sql.room_bookings b
  ON a.room_id = b.room_id
 AND a.booking_id < b.booking_id
 AND a.start_date < b.end_date
 AND b.start_date < a.end_date;*/

-- query 17:

/*SELECT c.sale_date, c.amount,
       p.amount AS last_week_amount,
       ROUND((c.amount - p.amount) * 100.0 / p.amount, 2) AS week_over_week
FROM assignment_sql.weekly_sales c
LEFT JOIN assignment_sql.weekly_sales p
       ON p.sale_date = DATE_SUB(c.sale_date, INTERVAL 7 DAY)
ORDER BY c.sale_date;*/

-- query 18:

/*SELECT sale_date, category,
       SUM(quantity)              AS total_quantity,
       SUM(quantity * unit_price) AS total_sales
FROM assignment_sql.sales_detail
GROUP BY sale_date, category
ORDER BY sale_date, total_sales DESC;*/

-- query 19:

/*SELECT product_name,
       SUM(CASE WHEN QUARTER(sale_date) = 1 THEN amount ELSE 0 END) AS Q1,
       SUM(CASE WHEN QUARTER(sale_date) = 2 THEN amount ELSE 0 END) AS Q2,
       SUM(CASE WHEN QUARTER(sale_date) = 3 THEN amount ELSE 0 END) AS Q3,
       SUM(CASE WHEN QUARTER(sale_date) = 4 THEN amount ELSE 0 END) AS Q4
FROM assignment_sql.quarterly_data
GROUP BY product_id, product_name
ORDER BY product_name;*/

-- query 20:

/*WITH d AS (
    SELECT symbol, closing_price,
           ROW_NUMBER() OVER (PARTITION BY symbol ORDER BY trade_date) AS rn_all,
           LAG(closing_price) OVER (PARTITION BY symbol ORDER BY trade_date) AS prev
    FROM assignment_sql.stock_daily
),
up AS (
    SELECT symbol, rn_all,
           ROW_NUMBER() OVER (PARTITION BY symbol ORDER BY rn_all) AS rn_up
    FROM d
    WHERE closing_price > prev
),
streaks AS (
    SELECT symbol, COUNT(*) AS ups
    FROM up
    GROUP BY symbol, rn_all - rn_up
)
SELECT symbol, MAX(ups) + 1 AS consecutive_days
FROM streaks
GROUP BY symbol
HAVING MAX(ups) >= 3;*/

-- query 21:

/*WITH RECURSIVE tree AS (
    SELECT dept_id AS root_id, dept_id AS node_id
    FROM assignment_sql.org_hierarchy
    UNION ALL
    SELECT t.root_id, o.dept_id
    FROM tree t
    JOIN assignment_sql.org_hierarchy o ON o.parent_id = t.node_id
)
SELECT r.dept_name,
       r.revenue        AS direct_revenue,
       SUM(n.revenue)   AS total_revenue
FROM tree t
JOIN assignment_sql.org_hierarchy r ON r.dept_id = t.root_id
JOIN assignment_sql.org_hierarchy n ON n.dept_id = t.node_id
GROUP BY r.dept_id, r.dept_name, r.revenue
ORDER BY r.dept_id;*/

-- query 22:

/*SELECT customer_id, customer_name, email, status
FROM (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY email
                              ORDER BY CASE WHEN status = 'Premium' THEN 1 ELSE 0 END DESC,
                                       created_date DESC) AS rn
    FROM assignment_sql.customer_dupes
) t
WHERE rn = 1
ORDER BY customer_id;*/

-- query 23:

/*SELECT account_id, txn_date, txn_type, amount,
       SUM(CASE WHEN txn_type = 'CREDIT' THEN amount ELSE -amount END)
           OVER (PARTITION BY account_id
                 ORDER BY txn_date, txn_id
                 ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_balance
FROM assignment_sql.bank_transactions
ORDER BY account_id, txn_date, txn_id;*/


-- query 24:

/*WITH ranked AS (
    SELECT department, salary,
           ROW_NUMBER() OVER (PARTITION BY department ORDER BY salary) AS rn,
           COUNT(*)     OVER (PARTITION BY department) AS cnt
    FROM assignment_sql.emp_median
)
SELECT department,
       AVG(salary) AS median_salary
FROM ranked
WHERE rn IN (FLOOR((cnt + 1) / 2), CEIL((cnt + 1) / 2))
GROUP BY department
ORDER BY department DESC;*/

-- query 25:

/*SELECT customer_id, recency, frequency, monetary,
       CASE WHEN frequency >= 4 THEN 'Champion'
            WHEN frequency = 1  THEN 'New'
            WHEN recency > 20   THEN 'At Risk'
            ELSE 'Medium' END AS segment
FROM (
    SELECT customer_id,
           DATEDIFF('2024-02-01', MAX(purchase_date)) AS recency,
           COUNT(*)    AS frequency,
           SUM(amount) AS monetary
    FROM assignment_sql.customer_rfm
    GROUP BY customer_id
) t
ORDER BY customer_id;*/

-- query 26:

/*SELECT sale_date, amount,
       SUM(amount) OVER (ORDER BY sale_date
                         ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) AS moving_sum_3
FROM assignment_sql.sales_moving
ORDER BY sale_date;*/

-- query 27:

/*WITH RECURSIVE dates AS (
    SELECT MIN(order_date) AS d FROM assignment_sql.order_gaps
    UNION ALL
    SELECT DATE_ADD(d, INTERVAL 1 DAY)
    FROM dates
    WHERE d < (SELECT MAX(order_date) FROM assignment_sql.order_gaps)
)
SELECT dt.d AS missing_date
FROM dates dt
LEFT JOIN (SELECT DISTINCT order_date FROM assignment_sql.order_gaps) o
       ON o.order_date = dt.d
WHERE o.order_date IS NULL
ORDER BY dt.d;*/

-- query 28:

/*SELECT product_name, sales,
       ROUND(sales * 100.0 / SUM(sales) OVER (), 2) AS pct_of_total,
       ROUND(SUM(sales) OVER (ORDER BY sales DESC
                              ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
             * 100.0 / SUM(sales) OVER (), 2) AS cumulative_pct
FROM assignment_sql.product_cumulative
ORDER BY sales DESC;*/

-- query 29:

/*SELECT loyalty_tier,
       SUM(order_amount) AS gross_amount,
       SUM(order_amount * CASE loyalty_tier
                              WHEN 'Gold'   THEN 0.20
                              WHEN 'Silver' THEN 0.10
                              WHEN 'Bronze' THEN 0.05
                              ELSE 0 END) AS discount_amt,
       SUM(order_amount) - SUM(order_amount * CASE loyalty_tier
                              WHEN 'Gold'   THEN 0.20
                              WHEN 'Silver' THEN 0.10
                              WHEN 'Bronze' THEN 0.05
                              ELSE 0 END) AS net_amount
FROM assignment_sql.orders_loyalty
GROUP BY loyalty_tier
ORDER BY FIELD(loyalty_tier, 'Gold', 'Silver', 'Bronze');*/

-- query 30:

/*SELECT DATE_FORMAT(order_date, '%Y-%m') AS month,
       product_category,
       COUNT(*)                                          AS total_orders,
       SUM(CASE WHEN status = 'Completed' THEN 1 ELSE 0 END)      AS completed_orders,
       SUM(amount)                                       AS total_amount,
       SUM(CASE WHEN status = 'Completed' THEN amount ELSE 0 END) AS completed_amount,
       ROUND(AVG(amount), 2)                             AS avg_order
FROM assignment_sql.order_analytics
GROUP BY DATE_FORMAT(order_date, '%Y-%m'), product_category
ORDER BY month, total_amount DESC;*/
