-- PHẦN 2: GROUP BY VÀ HAVING (2 điểm)
-- Câu 5: Tìm các khách hàng có từ 3 đơn hàng trở lên
-- Mục đích: Xác định khách hàng trung thành (có nhiều đơn hàng)
SELECT 
    c.customer_id AS "Mã KH",
    c.customer_name AS "Tên khách hàng",
    c.email AS "Email",
    c.city AS "Thành phố",
    COUNT(o.order_id) AS "Số đơn hàng",
    TO_CHAR(SUM(o.total_amount), 'FM999,999,999,999') AS "Tổng chi tiêu",
    TO_CHAR(AVG(o.total_amount), 'FM999,999,999') AS "Chi tiêu TB/đơn",
    TO_CHAR(MAX(o.order_date), 'DD/MM/YYYY') AS "Đơn hàng gần nhất"
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name, c.email, c.city
HAVING COUNT(o.order_id) >= 3
ORDER BY "Số đơn hàng" DESC, "Tổng chi tiêu" DESC;

-- Câu 6: Liệt kê các danh mục có tổng số lượng tồn kho > 100
-- Mục đích: Tìm các danh mục có nhiều hàng tồn kho
SELECT 
    category AS "Danh mục",
    COUNT(*) AS "Số loại SP",
    SUM(stock_quantity) AS "Tổng tồn kho",
    TO_CHAR(AVG(stock_quantity), 'FM999,999.99') AS "TB tồn kho/SP",
    TO_CHAR(SUM(price * stock_quantity), 'FM999,999,999,999') AS "Giá trị tồn kho",
    TO_CHAR(MIN(price), 'FM999,999,999') AS "Giá thấp nhất",
    TO_CHAR(MAX(price), 'FM999,999,999') AS "Giá cao nhất"
FROM products
GROUP BY category
HAVING SUM(stock_quantity) > 100
ORDER BY "Tổng tồn kho" DESC;

-- Câu 7: Tìm các thành phố có số khách hàng >= 5
-- Mục đích: Xác định thị trường lớn (nhiều khách hàng)
SELECT 
    c.city AS "Thành phố",
    COUNT(DISTINCT c.customer_id) AS "Số khách hàng",
    COUNT(o.order_id) AS "Tổng đơn hàng",
    ROUND(
        COUNT(o.order_id)::NUMERIC / NULLIF(COUNT(DISTINCT c.customer_id), 0), 
        2
    ) AS "Đơn hàng TB/KH",
    TO_CHAR(COALESCE(SUM(o.total_amount), 0), 'FM999,999,999,999') AS "Tổng doanh thu",
    TO_CHAR(
        COALESCE(SUM(o.total_amount), 0) / NULLIF(COUNT(DISTINCT c.customer_id), 0), 
        'FM999,999,999'
    ) AS "Doanh thu TB/KH"
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.city
HAVING COUNT(DISTINCT c.customer_id) >= 5
ORDER BY "Số khách hàng" DESC, "Tổng doanh thu" DESC;


-- Câu 8: Liệt kê các sản phẩm có tổng số lượng bán ra > 50
-- Mục đích: Tìm sản phẩm bán chạy
SELECT 
    p.product_id AS "Mã SP",
    p.product_name AS "Tên sản phẩm",
    p.category AS "Danh mục",
    TO_CHAR(p.price, 'FM999,999,999') AS "Đơn giá",
    SUM(oi.quantity) AS "Tổng SL bán",
    COUNT(DISTINCT oi.order_id) AS "Số đơn hàng",
    TO_CHAR(SUM(oi.quantity * oi.unit_price), 'FM999,999,999,999') AS "Tổng doanh thu",
    ROUND(
        SUM(oi.quantity)::NUMERIC / COUNT(DISTINCT oi.order_id), 
        2
    ) AS "SL TB/đơn"
FROM products p
INNER JOIN order_items oi ON p.product_id = oi.product_id
GROUP BY p.product_id, p.product_name, p.category, p.price
HAVING SUM(oi.quantity) > 50
ORDER BY "Tổng SL bán" DESC, "Tổng doanh thu" DESC;

-- TRUY VẤN BỔ SUNG: Phân tích nâng cao với GROUP BY & HAVING
-- Phân tích theo quý
SELECT 
    EXTRACT(YEAR FROM o.order_date) AS "Năm",
    EXTRACT(QUARTER FROM o.order_date) AS "Quý",
    COUNT(*) AS "Số đơn hàng",
    COUNT(DISTINCT o.customer_id) AS "Số KH",
    TO_CHAR(SUM(o.total_amount), 'FM999,999,999,999') AS "Doanh thu",
    TO_CHAR(AVG(o.total_amount), 'FM999,999,999') AS "Giá trị TB/đơn"
FROM orders o
GROUP BY 
    EXTRACT(YEAR FROM o.order_date),
    EXTRACT(QUARTER FROM o.order_date)
HAVING COUNT(*) >= 3  -- Chỉ hiển thị quý có ít nhất 3 đơn hàng
ORDER BY "Năm" DESC, "Quý" DESC;


-- Tìm sản phẩm có doanh thu cao nhưng bán ít đơn (sản phẩm cao cấp)
SELECT 
    p.product_name AS "Sản phẩm",
    p.category AS "Danh mục",
    COUNT(DISTINCT oi.order_id) AS "Số đơn hàng",
    SUM(oi.quantity) AS "Tổng SL bán",
    TO_CHAR(SUM(oi.quantity * oi.unit_price), 'FM999,999,999,999') AS "Doanh thu",
    TO_CHAR(
        SUM(oi.quantity * oi.unit_price) / COUNT(DISTINCT oi.order_id), 
        'FM999,999,999'
    ) AS "Doanh thu TB/đơn"
FROM products p
INNER JOIN order_items oi ON p.product_id = oi.product_id
GROUP BY p.product_id, p.product_name, p.category
HAVING 
    COUNT(DISTINCT oi.order_id) <= 5 AND  -- Bán ít đơn
    SUM(oi.quantity * oi.unit_price) >= 5000000  -- Nhưng doanh thu cao
ORDER BY "Doanh thu" DESC;


-- Phân tích xu hướng khách hàng theo tháng tham gia
SELECT 
    TO_CHAR(c.join_date, 'YYYY-MM') AS "Tháng tham gia",
    COUNT(c.customer_id) AS "Số KH mới",
    COUNT(o.order_id) AS "Tổng đơn hàng",
    ROUND(
        COUNT(o.order_id)::NUMERIC / NULLIF(COUNT(c.customer_id), 0), 
        2
    ) AS "Tỷ lệ mua hàng",
    TO_CHAR(COALESCE(SUM(o.total_amount), 0), 'FM999,999,999,999') AS "Doanh thu"
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY TO_CHAR(c.join_date, 'YYYY-MM')
HAVING COUNT(c.customer_id) >= 1
ORDER BY "Tháng tham gia" DESC;


-- Tìm combo sản phẩm (sản phẩm thường được mua cùng nhau)
SELECT 
    p1.product_name AS "Sản phẩm 1",
    p2.product_name AS "Sản phẩm 2",
    COUNT(DISTINCT oi1.order_id) AS "Số lần mua cùng"
FROM order_items oi1
INNER JOIN order_items oi2 ON oi1.order_id = oi2.order_id AND oi1.product_id < oi2.product_id
INNER JOIN products p1 ON oi1.product_id = p1.product_id
INNER JOIN products p2 ON oi2.product_id = p2.product_id
GROUP BY p1.product_id, p1.product_name, p2.product_id, p2.product_name
HAVING COUNT(DISTINCT oi1.order_id) >= 2  -- Mua cùng ít nhất 2 lần
ORDER BY "Số lần mua cùng" DESC
LIMIT 10;
