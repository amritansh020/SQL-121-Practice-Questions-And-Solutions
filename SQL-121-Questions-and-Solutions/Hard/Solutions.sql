-- Hard Practice Questions

-- query 1:

/*SELECT node,
       CASE WHEN parent IS NULL THEN 'ROOT'
            WHEN node IN (SELECT parent FROM hard_sql.tree WHERE parent IS NOT NULL) THEN 'INNER'
            ELSE 'LEAF' END AS node_type
FROM hard_sql.tree;*/

-- query 2:

/*SELECT COUNT(*) AS repeated_payment_count
FROM (
    SELECT transaction_timestamp,
           LAG(transaction_timestamp) OVER (PARTITION BY biller_id, upi_id, amount
                                            ORDER BY transaction_timestamp) AS prev_ts
    FROM hard_sql.paytm_transactions
) t
WHERE prev_ts IS NOT NULL
  AND TIMESTAMPDIFF(SECOND, prev_ts, transaction_timestamp) <= 600;*/

-- query 3:

/*SELECT t.request_at AS day,
       ROUND(SUM(t.status IN ('cancelled_by_traveler', 'cancelled_by_driver')) / COUNT(*), 2)
           AS cancellation_rate
FROM hard_sql.trips t
JOIN hard_sql.trip_users tu ON tu.user_id = t.traveler_id AND tu.banned = 'No'
JOIN hard_sql.trip_users du ON du.user_id = t.driver_id   AND du.banned = 'No'
WHERE t.request_at BETWEEN '2024-11-01' AND '2024-11-03'
GROUP BY t.request_at
ORDER BY t.request_at;*/

-- query 4:

/*SELECT u.user_id AS seller_id,
       CASE WHEN i.item_brand = u.favorite_brand THEN 'yes' ELSE 'no' END
           AS second_item_fav_brand
FROM hard_sql.users u
LEFT JOIN (
    SELECT seller_id, item_id
    FROM (
        SELECT seller_id, item_id,
               ROW_NUMBER() OVER (PARTITION BY seller_id ORDER BY order_date) AS rn
        FROM hard_sql.orders
    ) o
    WHERE rn = 2
) s ON s.seller_id = u.user_id
LEFT JOIN hard_sql.items i ON i.item_id = s.item_id
ORDER BY u.user_id;*/

-- query 5:

/*SELECT month,
       ROUND((cnt - prev_cnt) * 100.0 / prev_cnt, 2) AS growth_percent
FROM (
    SELECT month, cnt,
           LAG(cnt) OVER (ORDER BY month) AS prev_cnt
    FROM (
        SELECT DATE_SUB(session_start, INTERVAL DAYOFMONTH(session_start) - 1 DAY) AS month,
               COUNT(*) AS cnt
        FROM hard_sql.data_sessions
        WHERE duration_seconds > 300
        GROUP BY DATE_SUB(session_start, INTERVAL DAYOFMONTH(session_start) - 1 DAY)
    ) m
) t
WHERE prev_cnt IS NOT NULL
ORDER BY month;*/

-- query 6:

/*SELECT symbol,
       price_date AS recovery_date,
       price      AS price_on_recovery,
       ROUND((p1 + p2 + p3) / 3, 2) AS previous_3_days_avg_price
FROM (
    SELECT symbol, price_date, price,
           LAG(price, 1) OVER (PARTITION BY symbol ORDER BY price_date) AS p1,
           LAG(price, 2) OVER (PARTITION BY symbol ORDER BY price_date) AS p2,
           LAG(price, 3) OVER (PARTITION BY symbol ORDER BY price_date) AS p3,
           LAG(price, 4) OVER (PARTITION BY symbol ORDER BY price_date) AS p4,
           LAG(price, 5) OVER (PARTITION BY symbol ORDER BY price_date) AS p5
    FROM hard_sql.stock_prices
) t
WHERE price > p1
  AND p1 < p2 AND p2 < p3 AND p3 < p4
  AND (p5 IS NULL OR p4 >= p5)
ORDER BY symbol, price_date;*/

-- query 7:

/*SELECT p.patient_id,
       p.patient_name,
       x.medication_name,
       COUNT(*) AS doctor_count,
       GROUP_CONCAT(d.doctor_name ORDER BY d.doctor_id SEPARATOR ', ') AS doctor_names
FROM (
    SELECT DISTINCT patient_id, medication_name, doctor_id
    FROM hard_sql.prescriptions
) x
JOIN hard_sql.patients p ON p.patient_id = x.patient_id
JOIN hard_sql.doctors  d ON d.doctor_id  = x.doctor_id
GROUP BY p.patient_id, p.patient_name, x.medication_name
HAVING COUNT(*) >= 2
ORDER BY p.patient_id;*/

-- query 8:

/*SELECT c.customer_id,
       c.customer_name,
       MIN(CASE WHEN r.rn = 1 THEN r.order_date END) AS first_purchase_date,
       MIN(CASE WHEN r.rn = 2 THEN r.order_date END) AS second_purchase_date,
       DATEDIFF(MIN(CASE WHEN r.rn = 2 THEN r.order_date END),
                MIN(CASE WHEN r.rn = 1 THEN r.order_date END)) AS days_between_purchases,
       COUNT(*)            AS total_orders,
       SUM(r.amount)       AS total_spent,
       ROUND(AVG(r.amount), 2) AS avg_order_value
FROM (
    SELECT customer_id, order_date, amount,
           ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date) AS rn
    FROM hard_sql.ecom_orders
) r
JOIN hard_sql.ecom_customers c ON c.customer_id = r.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(*) >= 2
ORDER BY days_between_purchases DESC;*/

-- query 9:

/*WITH m AS (
    SELECT DISTINCT customer_id, product_id,
           DATE_SUB(order_date, INTERVAL DAYOFMONTH(order_date) - 1 DAY) AS mon
    FROM hard_sql.gd_orders
)
SELECT c.customer_id,
       c.customer_name,
       p.product_id,
       p.product_name,
       DATE_FORMAT(a.mon, '%Y-%m') AS first_month,
       DATE_FORMAT(b.mon, '%Y-%m') AS second_month
FROM m a
JOIN m b
  ON b.customer_id = a.customer_id
 AND b.product_id  = a.product_id
 AND b.mon = DATE_ADD(a.mon, INTERVAL 1 MONTH)
JOIN hard_sql.customers c ON c.customer_id = a.customer_id
JOIN hard_sql.products  p ON p.product_id  = a.product_id
ORDER BY c.customer_id, a.mon;*/
