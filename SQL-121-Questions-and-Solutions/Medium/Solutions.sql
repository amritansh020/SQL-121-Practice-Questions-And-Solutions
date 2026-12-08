-- Medium Practice Questions

-- query 1:

/*SELECT user_id, ride_id, ride_date
FROM (
    SELECT user_id, ride_id, ride_date,
           ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY ride_date, ride_id) AS rn
    FROM medium_sql.grab_rides
    WHERE ride_status = 'COMPLETED'
) t
WHERE rn = 3
ORDER BY user_id;*/

-- query 2:

/*SELECT ROUND(SUM(origin_country <> destination_country) * 100.0 / COUNT(*), 2)
       AS international_percentage
FROM medium_sql.shipments;*/

-- query 3:

/*SELECT ROUND(SUM(preferred_activation_date = signup_date) * 100.0 / COUNT(*), 2)
       AS immediate_activation_percent
FROM (
    SELECT signup_date, preferred_activation_date,
           ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY signup_date) AS rn
    FROM medium_sql.subscriptions
) t
WHERE rn = 1;*/

-- query 4:

/*SELECT SUM(CASE WHEN activity_type = 'VIDEO'      THEN time_spent_min ELSE 0 END) AS video_min,
       SUM(CASE WHEN activity_type = 'QUIZ'       THEN time_spent_min ELSE 0 END) AS quiz_min,
       SUM(CASE WHEN activity_type = 'ASSIGNMENT' THEN time_spent_min ELSE 0 END) AS assignment_min
FROM medium_sql.learning_activity_logs;*/

-- query 5:

/*SELECT c.first_name, c.last_name
FROM medium_sql.customers c
WHERE NOT EXISTS (
    SELECT 1
    FROM medium_sql.sales s
    JOIN medium_sql.products p ON p.product_id = s.product_id
    WHERE s.customer_id = c.customer_id
      AND p.brand_name = 'Fabulous'
);*/

-- query 6:

/*SELECT username, activity, startDate, endDate
FROM (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY username ORDER BY startDate DESC) AS rn,
           COUNT(*)     OVER (PARTITION BY username) AS cnt
    FROM medium_sql.useractivity
) t
WHERE rn = 2 OR cnt = 1;*/

-- query 7:

/*SELECT company_id
FROM (
    SELECT company_id, user_id
    FROM medium_sql.company_users
    WHERE language IN ('English', 'German')
    GROUP BY company_id, user_id
    HAVING COUNT(DISTINCT language) = 2
) bilingual
GROUP BY company_id
HAVING COUNT(*) >= 2;*/

-- query 8:

/*SELECT COUNT(DISTINCT i.user_id) AS next_day_buyers_count
FROM medium_sql.app_activity i
JOIN medium_sql.app_activity p
  ON p.user_id = i.user_id
 AND p.event_name = 'app-purchase'
 AND p.event_date = DATE_ADD(i.event_date, INTERVAL 1 DAY)
WHERE i.event_name = 'app-installed';*/

-- query 9:

/*WITH RECURSIVE dates AS (
    SELECT MIN(booking_date) AS d FROM medium_sql.bookings
    UNION ALL
    SELECT DATE_ADD(d, INTERVAL 1 DAY)
    FROM dates
    WHERE d < (SELECT MAX(booking_date) FROM medium_sql.bookings)
),
cities AS (SELECT DISTINCT city FROM medium_sql.hotels),
paid AS (
    SELECT h.city, b.booking_date,
           SUM(b.rooms_booked * DATEDIFF(b.checkout_date, b.checkin_date)) AS prn
    FROM medium_sql.bookings b
    JOIN medium_sql.hotels h   ON h.hotel_id = b.hotel_id
    JOIN medium_sql.payments p ON p.booking_id = b.booking_id
    WHERE b.booking_status = 'CONFIRMED' AND p.payment_status = 'PAID'
    GROUP BY h.city, b.booking_date
)
SELECT c.city,
       d.d AS booking_date,
       COALESCE(p.prn, 0) AS paid_room_nights,
       ROUND(AVG(COALESCE(p.prn, 0)) OVER (PARTITION BY c.city
                                           ORDER BY d.d
                                           ROWS BETWEEN 6 PRECEDING AND CURRENT ROW), 2)
           AS rolling_avg_7d_paid_room_nights
FROM cities c
CROSS JOIN dates d
LEFT JOIN paid p ON p.city = c.city AND p.booking_date = d.d
ORDER BY c.city, d.d;*/

-- query 10:

/*WITH m AS (
    SELECT DISTINCT customer_id,
           DATE_SUB(order_date, INTERVAL DAYOFMONTH(order_date) - 1 DAY) AS mon
    FROM medium_sql.orders
)
SELECT a.customer_id,
       DATE_FORMAT(a.mon, '%Y-%m') AS first_month,
       DATE_FORMAT(b.mon, '%Y-%m') AS second_month
FROM m a
JOIN m b
  ON b.customer_id = a.customer_id
 AND b.mon = DATE_ADD(a.mon, INTERVAL 1 MONTH)
ORDER BY a.customer_id, a.mon;*/

-- query 11:

/*SELECT a.user_id AS user1_id, a.username AS username1,
       b.user_id AS user2_id, b.username AS username2
FROM medium_sql.users a
JOIN medium_sql.users b ON a.user_id < b.user_id
WHERE NOT EXISTS (
    SELECT 1
    FROM medium_sql.interactions i
    WHERE (i.user_id = a.user_id AND i.target_user_id = b.user_id)
       OR (i.user_id = b.user_id AND i.target_user_id = a.user_id)
)
ORDER BY a.user_id, b.user_id;*/

-- query 12:

/*SELECT account_id, transaction_id, transaction_date, transaction_type, amount,
       SUM(CASE WHEN transaction_type IN ('DEPOSIT', 'TRANSFER_IN')
                THEN amount ELSE -amount END)
           OVER (PARTITION BY account_id
                 ORDER BY transaction_date, transaction_id
                 ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_balance
FROM medium_sql.transactions
ORDER BY account_id, transaction_date, transaction_id;*/

-- query 13:

/*SELECT d.doctor_id, d.doctor_name,
       a.appointment_id AS appointment1_id,
       a.appointment_start AS appointment1_start,
       a.appointment_end   AS appointment1_end,
       b.appointment_id AS appointment2_id,
       b.appointment_start AS appointment2_start,
       b.appointment_end   AS appointment2_end
FROM medium_sql.appointments a
JOIN medium_sql.appointments b
  ON a.doctor_id = b.doctor_id
 AND a.appointment_id < b.appointment_id
 AND a.appointment_start < b.appointment_end
 AND b.appointment_start < a.appointment_end
JOIN medium_sql.doctors d ON d.doctor_id = a.doctor_id
ORDER BY d.doctor_id;*/

-- query 14:

/*SELECT CASE WHEN HOUR(pickup_time) BETWEEN 6  AND 11 THEN 'Morning'
            WHEN HOUR(pickup_time) BETWEEN 12 AND 17 THEN 'Afternoon'
            WHEN HOUR(pickup_time) BETWEEN 18 AND 23 THEN 'Evening' END AS time_window,
       COUNT(*) AS total_deliveries,
       SUM(delivery_time <= estimated_time) AS on_time_deliveries,
       ROUND(SUM(delivery_time <= estimated_time) * 100.0 / COUNT(*), 2) AS on_time_rate,
       ROUND(AVG(TIMESTAMPDIFF(MINUTE, pickup_time, delivery_time)), 2) AS average_delivery_time_minutes
FROM medium_sql.deliveries
GROUP BY time_window
ORDER BY FIELD(time_window, 'Morning', 'Afternoon', 'Evening');*/

-- query 15:

/*SELECT c.course_id, c.course_name,
       COUNT(*) AS total_enrollments,
       SUM(DATEDIFF(e.enrollment_date, c.launch_date) <= 7) AS early_enrollments,
       ROUND(SUM(DATEDIFF(e.enrollment_date, c.launch_date) <= 7) * 100.0 / COUNT(*), 2)
           AS early_enrollment_rate
FROM medium_sql.courses c
JOIN medium_sql.enrollments e ON e.course_id = c.course_id
GROUP BY c.course_id, c.course_name
HAVING COUNT(*) >= 10;*/

-- query 16:

/*SELECT r.restaurant_id, r.restaurant_name,
       ROUND(AVG(CASE WHEN HOUR(o.order_time) BETWEEN 17 AND 20 THEN o.rating END), 2) AS peak_avg_rating,
       ROUND(AVG(CASE WHEN HOUR(o.order_time) NOT BETWEEN 17 AND 20 THEN o.rating END), 2) AS off_peak_avg_rating,
       SUM(HOUR(o.order_time) BETWEEN 17 AND 20)     AS peak_order_count,
       SUM(HOUR(o.order_time) NOT BETWEEN 17 AND 20) AS off_peak_order_count
FROM medium_sql.restaurants r
JOIN medium_sql.food_orders o ON o.restaurant_id = r.restaurant_id
GROUP BY r.restaurant_id, r.restaurant_name
ORDER BY r.restaurant_id;*/

-- query 17:

/*SELECT employee_id, month_year, monthly_salary, cumulative_salary
FROM (
    SELECT employee_id,
           DATE_FORMAT(salary_date, '%Y-%m') AS month_year,
           monthly_salary,
           SUM(monthly_salary) OVER (PARTITION BY employee_id
                                     ORDER BY salary_date
                                     ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS cumulative_salary,
           ROW_NUMBER() OVER (PARTITION BY employee_id ORDER BY salary_date DESC) AS rn_desc
    FROM medium_sql.salary_history
) t
WHERE rn_desc > 1
ORDER BY employee_id, month_year;*/

-- query 18:

/*SELECT c.customer_id, c.customer_name,
       i.transaction_date AS invalid_transaction_date,
       MIN(v.transaction_date) AS valid_transaction_date,
       DATEDIFF(MIN(v.transaction_date), i.transaction_date) AS days_between
FROM medium_sql.txn_transactions i
JOIN medium_sql.txn_transactions v
  ON v.customer_id = i.customer_id
 AND v.is_valid = 1
 AND v.transaction_date > i.transaction_date
 AND v.transaction_date <= DATE_ADD(i.transaction_date, INTERVAL 30 DAY)
JOIN medium_sql.txn_customers c ON c.customer_id = i.customer_id
WHERE i.is_valid = 0
GROUP BY i.transaction_id, c.customer_id, c.customer_name, i.transaction_date
ORDER BY c.customer_id;*/
