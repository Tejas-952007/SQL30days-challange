SELECT product_id, product_name, description
FROM products
WHERE REGEXP_LIKE(description, '(^|[^a-zA-Z0-9])SN[0-9]{4}-[0-9]{4}([^0-9]|$)', 'c')
ORDER BY product_id ASC;
