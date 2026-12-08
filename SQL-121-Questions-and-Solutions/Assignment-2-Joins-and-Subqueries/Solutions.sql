-- Assignment 2 — Joins and Subqueries

-- QUERY 1:

/*SELECT p.product_id,
         p.product_name,
          p.price
 FROM assignment_sql.products_q1 p
 LEFT JOIN assignment_sql.order_items_q1 oi
 ON p.product_id = oi.product_id
 WHERE oi.product_id IS NULL;*/

-- QUERY 2:

/*SELECT c.customer_name,
         SUM(o.order_amount) AS total_amount
 FROM assignment_sql.customers_q2 c
 JOIN assignment_sql.orders_q2 o
  ON c.customer_id = o.customer_id
  GROUP BY c.customer_id, c.customer_name
HAVING SUM(o.order_amount) > (
 SELECT AVG(t.total)
 FROM (
 SELECT SUM(order_amount) AS total
 FROM assignment_sql.orders_q2
 GROUP BY customer_id )
 );*/

-- QUERY 3:

/*SELECT e.emp_id AS emp_id,
 e.emp_name AS emp_name,
 m.emp_name AS manager_name,
 m.salary AS manager_salary
 FROM assignment_sql.emp_mgr e
 JOIN assignment_sql.emp_mgr m
 ON e.emp_id = m.manager_id
 WHERE m.salary > e.salary;
 */

-- QUERY 4:

/*SELECT department,
 ROUND(AVG(salary), 2) AS avg_salary
 FROM assignment_sql.dept_emp
 GROUP BY department
 ORDER BY avg_salary DESC
 LIMIT 1;*/
-- query 5:
/*SELECT o.order_id,
 o.customer_id,
 o.order_date,
 o.amount
 FROM assignment_sql.cust_orders_q5 o
 WHERE o.order_date = (
 SELECT MAX(o2.order_date)
 FROM assignment_sql.cust_orders_q5 o2
 WHERE o2.customer_id = o.customer_id
 )
 ORDER BY o.customer_id;*/

-- query 6:

/*SELECT COALESCE(p.product_id, s.product_id) AS product_id,
       p.product_name,
       s.sale_id,
       s.quantity
FROM assignment_sql.products_q6 p
LEFT JOIN assignment_sql.sales_q6 s
       ON p.product_id = s.product_id

UNION

SELECT COALESCE(p.product_id, s.product_id) AS product_id,
       p.product_name,
       s.sale_id,
       s.quantity
FROM assignment_sql.products_q6 p
RIGHT JOIN assignment_sql.sales_q6 s
       ON p.product_id = s.product_id

ORDER BY product_id, sale_id;;*/

-- query 7: EXISTS

/*SELECT c.customer_id,
         c.customer_name,
         c.email
 FROM assignment_sql.customers_q7 c
 WHERE EXISTS (
 SELECT 1
 FROM assignment_sql.orders_q7 o
 WHERE o.customer_id = c.customer_id
 AND o.order_date >= DATE_SUB('2024-01-30', INTERVAL 30 DAY)
 );*/

-- IN

/*SELECT customer_id,
         customer_name,
         email
 FROM assignment_sql.customers_q7
 WHERE customer_id IN (SELECT customer_id
                       FROM assignment_sql.orders_q7
                       WHERE order_date >= DATE_SUB('2024-01-30', INTERVAL 30 DAY)
 );*/

-- QUERY 8:

/*SELECT c.category_name,
         SUM(oi.quantity) AS total_quantity,
         SUM(oi.quantity * p.price) AS total_sales
 FROM assignment_sql.order_items_q8 oi
 JOIN assignment_sql.products_q8 p ON oi.product_id = p.product_id
 JOIN assignment_sql.categories_q8 c ON p.category_id = c.category_id
 GROUP BY c.category_id, c.category_name
 ORDER BY total_sales DESC;*/

-- query 9:

/*SELECT emp_name ,
       department ,
       salary ,
       AVG(salary) OVER() AS company_avg ,
       salary - AVG(salary) OVER() AS deff_from_avg
FROM assignment_sql.emp_scalar*/

-- query 10

/*SELECT s.student_id ,
       s.student_name
FROM assignment_sql.students_q10 s
LEFT JOIN assignment_sql.enrollments_q10 e
     ON s.student_id = e.student_id
WHERE e.student_id IS NULL*/

-- query 11:

/*SELECT d.dept_id ,
       d.dept_name
FROM assignment_sql.departments_q11 d
WHERE EXISTS(SELECT 1
             FROM assignment_sql.employees_q11 e
             WHERE d.dept_id = e.dept_id
             AND salary > 80000 );*/

-- query 12:

/*SELECT product_name,
       color_name
FROM assignment_sql.products_q12 p
CROSS JOIN assignment_sql.colors_q12 c
ORDER BY p.product_id , c.color_id*/

-- query 13:

/*SELECT e.emp_id ,
       e.emp_name
FROM assignment_sql.employees_q13 e
LEFT JOIN assignment_sql.expenses_q13 ex
     ON e.emp_id = ex.emp_id
WHERE ex.emp_id IS NULL*/

-- query 14:

/*SELECT o.customer_id ,
       o.amount AS first_order_amt
FROM assignment_sql.orders_q14 o
WHERE o.order_date = (SELECT MIN(o2.order_date)
                      FROM assignment_sql.orders_q14 o2
                      WHERE o2.customer_id = o.customer_id
                       )
AND o.amount > 500 ;*/

-- query 15:

/*SELECT product_id ,
       COUNT(*) AS order_count
FROM assignment_sql.order_items_q15
GROUP BY product_id
HAVING COUNT(*) > (SELECT AVG(t.cnt)
                   FROM(SELECT COUNT(*) AS cnt
                         FROM assignment_sql.order_items_q15
                         GROUP BY product_id
                         ) t
             )
ORDER BY order_count DESC;*/

-- query 16:

/*SELECT customer_id ,customer_name
FROM assignment_sql.customers_east

UNION

SELECT customer_id ,customer_name
FROM assignment_sql.customers_west

ORDER BY customer_id;*/

-- query 17:

/*SELECT product_id ,
       product_name
FROM assignment_sql.online_products

INTERSECT

SELECT product_id,
       product_name
FROM assignment_sql.retail_products*/

-- QUERY 18:

/*SELECT p.emp_id ,
       p.emp_name
FROM assignment_sql.payroll_employees p
LEFT JOIN assignment_sql.hr_employees h
     ON p.emp_id = h.emp_id
WHERE h.emp_id IS NULL*/

-- query 19:

/*SELECT e1.emp_name AS employee_1,
       e2.emp_name AS employee_2,
       e1.department
FROM assignment_sql.emp_pairs_q19 e1
JOIN assignment_sql.emp_pairs_q19 e2
     ON e1.department = e2.department
     AND e1.emp_id < e2.emp_id
ORDER BY e1.department DESC , e1.emp_id ,e2.emp_id;*/

-- query 20:

/*SELECT emp_id ,
       emp_name,
       department,
       salary
FROM assignment_sql.emp_nested
WHERE salary > (SELECT MAX(salary)
                FROM assignment_sql.emp_nested
                WHERE department = 'sales');*/

-- query 21:

/*SELECT department ,
       COUNT(*) AS total_count ,
       SUM(CASE
        WHEN salary > 60000 THEN 1
        ELSE 0
       END) AS above_60k_count
FROM assignment_sql.emp_counts
GROUP BY department;*/

-- query 22

/*SELECT DATE_FORMAT(order_date , '%Y-%M') AS month ,
       SUM(CASE
        WHEN status = 'completed' THEN 1
        ELSE 0
       END) AS completed,
       SUM(CASE
        WHEN status = 'pending' THEN 1
        ELSE  0
       END) AS pending,
       SUM(CASE
        WHEN status = 'cancelled' THEN 1
        ELSE 0
       END) AS cancelled
FROM assignment_sql.orders_status
GROUP BY DATE_FORMAT(order_date , '%Y-%M')
ORDER BY month;*/

-- query 23:

/*SELECT e.emp_name,
       e.performance_rating,
       b.bonus_percentage
FROM assignment_sql.employees_bonus e
JOIN assignment_sql.bonus_rates b
     ON e.performance_rating = b.rating
ORDER BY emp_id;*/

-- query 24:

/*SELECT department ,
       sum(salary) AS total_salary
FROM assignment_sql.dept_salary
GROUP BY department
ORDER BY total_salary DESC
LIMIT 1;*/

-- query 25:

/*SELECT product_id ,
       product_name,
       category,
       price
FROM assignment_sql.products_any
WHERE price > ANY (select price
               FROM assignment_sql.products_any
               WHERE category = 'accessories'
               )
ORDER BY product_id;*/

-- query 26:

/*SELECT salesperson,
       SUM(CASE
        WHEN QUARTER(sale_date) = 1 THEN amount
        ELSE 0
       END) AS q1 ,
       SUM(CASE
        WHEN QUARTER(sale_date) = 2 THEN amount
        ELSE 0
       END) AS q2
FROM assignment_sql.sales_filter
GROUP BY salesperson
ORDER BY salesperson;*/

-- query 27:

/*SELECT c.customer_name,
       t.order_id ,
       t.amount
FROM assignment_sql.customers_lat c
JOIN LATERAL( SELECT o.order_id,
             o.amount
             FROM assignment_sql.orders_lat o
             WHERE o.customer_id = c.customer_id
             ORDER BY o.amount DESC
             LIMIT 2
) t ON TRUE
ORDER BY c.customer_name , t.amount DESC;*/

-- query 28

/*WITH RECURSIVE dates AS (
    SELECT DATE('2024-01-01') AS date_value
    UNION ALL
    SELECT DATE_ADD(date_value, INTERVAL 1 DAY)
    FROM dates
    WHERE date_value < '2024-01-07')
SELECT date_value
FROM dates;*/

-- query 29:

/*SELECT department ,
       GROUP_CONCAT (emp_name ORDER BY emp_name SEPARATOR ', ') AS employee_names
FROM assignment_sql.emp_string_agg
GROUP BY department
ORDER BY department;*/

-- query 30:

SELECT c.customer_name,
       p.product_name,
       COUNT(DISTINCT oi.order_id) AS times_ordered
FROM assignment_sql.order_items_q30 oi
JOIN assignment_sql.orders_q30 o
  ON oi.order_id = o.order_id
JOIN assignment_sql.customers_q30 c
  ON o.customer_id = c.customer_id
JOIN assignment_sql.products_q30 p
  ON oi.product_id = p.product_id
GROUP BY c.customer_id, c.customer_name, p.product_id, p.product_name
HAVING COUNT(DISTINCT oi.order_id) > 1;
