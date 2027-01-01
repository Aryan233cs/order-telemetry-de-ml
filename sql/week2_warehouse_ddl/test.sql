SELECT dp.category, SUM(f.price) AS total_sales
FROM fact_sales AS f
JOIN dim_product AS dp ON dp.product_key = f.product_key
JOIN dim_date AS d      ON d.date_key = f.date_key
WHERE d.year = 2017
GROUP BY dp.category
ORDER BY total_sales DESC
LIMIT 5;