-- PHẦN 3: SUBQUERIES - TRUY VẤN CON (2 điểm)
-- Câu 9: Tìm khách hàng có tổng giá trị đơn hàng cao nhất
-- Mục đích: Tìm khách hàng chi tiêu nhiều nhất (VIP)
SELECT 
    c.customer_id AS "Mã KH",
    c.customer_name AS "Tên khách hàng",
    c.email AS "Email",
    c.city AS "Thành phố",
    TO_CHAR(c.join_date, 'DD/MM/YYYY') AS "Ngày tham gia",
    COUNT(o.order_id) AS "Số đơn hàng",
    TO_CHAR(SUM(o.total_amount), 'FM999,999,999,999') AS "Tổng chi tiêu"
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name, c.email, c.city, c.join_date
HAVING SUM(o.total_amount) = (
    -- Subquery: Tìm tổng chi tiêu cao nhất
    SELECT MAX(total_spent)
    FROM (
        SELECT SUM(total_amount) AS total_spent
        FROM orders
        GROUP BY customer_id
    ) AS customer_totals
);
-- Câu 10: Liệt kê sản phẩm chưa từng được bán
-- Mục đích: Tìm sản phẩm tồn kho chưa có doanh thu
SELECT 
    p.product_id AS "Mã SP",
    p.product_name AS "Tên sản phẩm",
    p.category AS "Danh mục",
    TO_CHAR(p.price, 'FM999,999,999') AS "Giá bán",
    p.stock_quantity AS "Tồn kho",
    TO_CHAR(p.price * p.stock_quantity, 'FM999,999,999,999') AS "Giá trị tồn"
FROM products p
WHERE p.product_id NOT IN (
    -- Subquery: Lấy danh sách product_id đã được bán
    SELECT DISTINCT product_id 
    FROM order_items
)
ORDER BY p.price DESC;

-- Câu 11: Tìm khách hàng có đơn hàng đầu tiên trong tháng hiện tại
-- Mục đích: Tìm đơn hàng đầu tiên của tháng (first order)
WITH first_orders AS (
    SELECT 
        customer_id,
        MIN(order_date) AS first_order_date
    FROM orders
    WHERE EXTRACT(YEAR FROM order_date) = 2025
      AND EXTRACT(MONTH FROM order_date) = 1
    GROUP BY customer_id
)
SELECT 
    c.customer_id AS "Mã KH",
    c.customer_name AS "Tên khách hàng",
    c.email AS "Email",
    o.order_id AS "Mã đơn hàng",
    TO_CHAR(o.order_date, 'DD/MM/YYYY') AS "Ngày đặt hàng",
    TO_CHAR(o.total_amount, 'FM999,999,999,999') AS "Giá trị",
    o.status AS "Trạng thái"
FROM customers c
INNER JOIN first_orders fo ON c.customer_id = fo.customer_id
INNER JOIN orders o ON c.customer_id = o.customer_id AND o.order_date = fo.first_order_date
ORDER BY o.order_date;

-- Câu 12: Liệt kê sản phẩm có giá cao hơn giá trung bình của danh mục đó
-- Mục đích: Tìm sản phẩm cao cấp trong mỗi danh mục
SELECT 
    p.product_id AS "Mã SP",
    p.product_name AS "Tên sản phẩm",
    p.category AS "Danh mục",
    TO_CHAR(p.price, 'FM999,999,999') AS "Giá bán",
    TO_CHAR(cat_avg.avg_price, 'FM999,999,999') AS "Giá TB danh mục",
    TO_CHAR(p.price - cat_avg.avg_price, 'FM999,999,999') AS "Chênh lệch",
    ROUND((p.price / cat_avg.avg_price - 1) * 100, 2) AS "% cao hơn TB"
FROM products p
INNER JOIN (
    -- Subquery: Tính giá trung bình cho mỗi danh mục
    SELECT category, AVG(price) AS avg_price
    FROM products
    GROUP BY category
) cat_avg ON p.category = cat_avg.category
WHERE p.price > cat_avg.avg_price
ORDER BY p.category, p.price DESC;

-- TRUY VẤN BỔ SUNG: Subqueries nâng cao
-- Tìm sản phẩm bán chạy hơn trung bình của danh mục
SELECT 
    p.product_name AS "Sản phẩm",
    p.category AS "Danh mục",
    COALESCE(SUM(oi.quantity), 0) AS "Tổng SL bán",
    (
        SELECT COALESCE(AVG(total_qty), 0)
        FROM (
            SELECT SUM(oi2.quantity) AS total_qty
            FROM order_items oi2
            INNER JOIN products p2 ON oi2.product_id = p2.product_id
            WHERE p2.category = p.category
            GROUP BY p2.product_id
        ) AS cat_sales
    ) AS "TB bán/SP danh mục"
FROM products p
LEFT JOIN order_items oi ON p.product_id = oi.product_id
GROUP BY p.product_id, p.product_name, p.category
HAVING COALESCE(SUM(oi.quantity), 0) > (
    SELECT COALESCE(AVG(total_qty), 0)
    FROM (
        SELECT SUM(oi2.quantity) AS total_qty
        FROM order_items oi2
        INNER JOIN products p2 ON oi2.product_id = p2.product_id
        WHERE p2.category = p.category
        GROUP BY p2.product_id
    ) AS cat_sales
)
ORDER BY p.category, "Tổng SL bán" DESC;

-- Tìm khách hàng có tổng đơn hàng lớn hơn trung bình nhóm thành phố
SELECT 
    c.customer_name AS "Khách hàng",
    c.city AS "Thành phố",
    COUNT(o.order_id) AS "Số đơn",
    TO_CHAR(SUM(o.total_amount), 'FM999,999,999,999') AS "Tổng chi tiêu",
    TO_CHAR(
        (SELECT AVG(city_total)
         FROM (
             SELECT SUM(o2.total_amount) AS city_total
             FROM customers c2
             INNER JOIN orders o2 ON c2.customer_id = o2.customer_id
             WHERE c2.city = c.city
             GROUP BY c2.customer_id
         ) AS city_avg),
        'FM999,999,999'
    ) AS "TB chi tiêu TP"
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name, c.city
HAVING SUM(o.total_amount) > (
    SELECT AVG(city_total)
    FROM (
        SELECT SUM(o2.total_amount) AS city_total
        FROM customers c2
        INNER JOIN orders o2 ON c2.customer_id = o2.customer_id
        WHERE c2.city = c.city
        GROUP BY c2.customer_id
    ) AS city_avg
)
ORDER BY c.city, "Tổng chi tiêu" DESC;

-- Tìm tháng có doanh thu cao hơn doanh thu trung bình của năm đó
SELECT 
    EXTRACT(YEAR FROM o.order_date) AS "Năm",
    EXTRACT(MONTH FROM o.order_date) AS "Tháng",
    COUNT(*) AS "Số đơn hàng",
    TO_CHAR(SUM(o.total_amount), 'FM999,999,999,999') AS "Doanh thu",
    TO_CHAR(
        (SELECT AVG(monthly_revenue)
         FROM (
             SELECT SUM(total_amount) AS monthly_revenue
             FROM orders o2
             WHERE EXTRACT(YEAR FROM o2.order_date) = EXTRACT(YEAR FROM o.order_date)
             GROUP BY EXTRACT(MONTH FROM o2.order_date)
         ) AS year_avg),
        'FM999,999,999'
    ) AS "TB tháng/năm"
FROM orders o
GROUP BY 
    EXTRACT(YEAR FROM o.order_date),
    EXTRACT(MONTH FROM o.order_date)
HAVING SUM(o.total_amount) > (
    SELECT AVG(monthly_revenue)
    FROM (
        SELECT SUM(total_amount) AS monthly_revenue
        FROM orders o2
        WHERE EXTRACT(YEAR FROM o2.order_date) = EXTRACT(YEAR FROM o.order_date)
        GROUP BY EXTRACT(MONTH FROM o2.order_date)
    ) AS year_avg
)
ORDER BY "Năm" DESC, "Tháng" DESC;
