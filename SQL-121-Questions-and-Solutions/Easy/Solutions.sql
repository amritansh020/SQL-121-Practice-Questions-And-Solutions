-- Easy Practice Questions

-- QUERY 1:

/*SELECT employee_name,
       MAX(sales_amount) - MIN(sales_amount) AS sales_variation
FROM easy_sql.employee_sales
GROUP BY employee_name
ORDER BY sales_variation DESC;*/

-- QUERY 2:

/*SELECT customer_id,
       COUNT(*) AS purchase_count
FROM easy_sql.purchases
WHERE purchase_date >= '2025-01-01'
  AND purchase_date <  '2025-02-01'
GROUP BY customer_id
ORDER BY purchase_count DESC
LIMIT 2;*/

-- QUERY 3:

/*SELECT customer_id,
       SUM(CASE WHEN txn_type = 'EARN' THEN points
                ELSE -points END) AS final_balance
FROM easy_sql.loyalty_points
GROUP BY customer_id
ORDER BY customer_id;*/

-- query 4:

SELECT employee_id,
       COUNT(*) OVER (PARTITION BY store_id) AS store_size
FROM easy_sql.store_employees;
