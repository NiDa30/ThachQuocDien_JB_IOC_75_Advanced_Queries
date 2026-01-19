-- PHẦN 5: UNION VÀ INTERSECT (2 điểm)
-- Câu 17: Gộp danh sách email từ bảng customers và email marketing
-- Mục đích: Tạo danh sách email tổng hợp từ nhiều nguồn
-- Cách 1: UNION - Loại bỏ email trùng lặp
SELECT 
    email AS "Email",
    'Customer' AS "Nguồn",
    customer_name AS "Họ tên",
    city AS "Thành phố"
FROM customers
UNION
SELECT 
    email AS "Email",
    'Marketing List' AS "Nguồn",
    NULL AS "Họ tên",
    NULL AS "Thành phố"
FROM email_marketing
ORDER BY "Email";

-- Câu 18: Tìm khách hàng vừa mua Electronics vừa mua Books
-- Mục đích: Tìm khách hàng mua cả 2 danh mục (cross-category buyer)
-- Cách 1: Sử dụng INTERSECT
SELECT 
    c.customer_id,
    c.customer_name AS "Tên khách hàng",
    c.email AS "Email",
    c.city AS "Thành phố"
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
INNER JOIN order_items oi ON o.order_id = oi.order_id
INNER JOIN products p ON oi.product_id = p.product_id
WHERE p.category = 'Electronics'

INTERSECT

SELECT 
    c.customer_id,
    c.customer_name,
    c.email,
    c.city
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
INNER JOIN order_items oi ON o.order_id = oi.order_id
INNER JOIN products p ON oi.product_id = p.product_id
WHERE p.category = 'Books'

ORDER BY customer_name;

-- Câu 19: So sánh danh sách sản phẩm bán chạy tháng này và tháng trước
-- Mục đích: Phân tích xu hướng sản phẩm bán chạy
-- So sánh sản phẩm bán chạy (sold > 3 units)
-- Tháng này (01/2025)
WITH current_month_bestsellers AS (
    SELECT 
        p.product_id,
        p.product_name,
        p.category,
        SUM(oi.quantity) AS total_sold
    FROM products p
    INNER JOIN order_items oi ON p.product_id = oi.product_id
    INNER JOIN orders o ON oi.order_id = o.order_id
    WHERE EXTRACT(YEAR FROM o.order_date) = 2025
      AND EXTRACT(MONTH FROM o.order_date) = 1
    GROUP BY p.product_id, p.product_name, p.category
    HAVING SUM(oi.quantity) >= 1  -- Ngưỡng bán chạy
),
-- Tháng trước (12/2024)
previous_month_bestsellers AS (
    SELECT 
        p.product_id,
        p.product_name,
        p.category,
        SUM(oi.quantity) AS total_sold
    FROM products p
    INNER JOIN order_items oi ON p.product_id = oi.product_id
    INNER JOIN orders o ON oi.order_id = o.order_id
    WHERE EXTRACT(YEAR FROM o.order_date) = 2024
      AND EXTRACT(MONTH FROM o.order_date) = 12
    GROUP BY p.product_id, p.product_name, p.category
    HAVING SUM(oi.quantity) >= 1
)
-- Gộp danh sách với phân loại
SELECT 
    product_id AS "Mã SP",
    product_name AS "Tên sản phẩm",
    category AS "Danh mục",
    'Tháng hiện tại (01/2025)' AS "Thời gian",
    total_sold AS "SL bán"
FROM current_month_bestsellers

UNION

SELECT 
    product_id,
    product_name,
    category,
    'Tháng trước (12/2024)' AS "Thời gian",
    total_sold
FROM previous_month_bestsellers

ORDER BY "Tên sản phẩm", "Thời gian";

-- Tìm sản phẩm bán chạy Ở CẢ HAI THÁNG (INTERSECT)
SELECT product_id, product_name, category
FROM (
    SELECT 
        p.product_id,
        p.product_name,
        p.category
    FROM products p
    INNER JOIN order_items oi ON p.product_id = oi.product_id
    INNER JOIN orders o ON oi.order_id = o.order_id
    WHERE EXTRACT(YEAR FROM o.order_date) = 2025
      AND EXTRACT(MONTH FROM o.order_date) = 1
    GROUP BY p.product_id, p.product_name, p.category
    HAVING SUM(oi.quantity) >= 1
    
    INTERSECT
    
    SELECT 
        p.product_id,
        p.product_name,
        p.category
    FROM products p
    INNER JOIN order_items oi ON p.product_id = oi.product_id
    INNER JOIN orders o ON oi.order_id = o.order_id
    WHERE EXTRACT(YEAR FROM o.order_date) = 2024
      AND EXTRACT(MONTH FROM o.order_date) = 12
    GROUP BY p.product_id, p.product_name, p.category
    HAVING SUM(oi.quantity) >= 1
) AS common_bestsellers
ORDER BY product_name;

-- Sản phẩm MỚI bán chạy tháng này (có tháng này, KHÔNG có tháng trước)
SELECT product_id, product_name, category, 'Mới nổi' AS status
FROM (
    SELECT 
        p.product_id,
        p.product_name,
        p.category
    FROM products p
    INNER JOIN order_items oi ON p.product_id = oi.product_id
    INNER JOIN orders o ON oi.order_id = o.order_id
    WHERE EXTRACT(YEAR FROM o.order_date) = 2025
      AND EXTRACT(MONTH FROM o.order_date) = 1
    GROUP BY p.product_id, p.product_name, p.category
    HAVING SUM(oi.quantity) >= 1
    
    EXCEPT
    
    SELECT 
        p.product_id,
        p.product_name,
        p.category
    FROM products p
    INNER JOIN order_items oi ON p.product_id = oi.product_id
    INNER JOIN orders o ON oi.order_id = o.order_id
    WHERE EXTRACT(YEAR FROM o.order_date) = 2024
      AND EXTRACT(MONTH FROM o.order_date) = 12
    GROUP BY p.product_id, p.product_name, p.category
    HAVING SUM(oi.quantity) >= 1
) AS new_bestsellers
ORDER BY product_name;

-- Câu 20: Tìm khách hàng có ở cả Hà Nội và TP.HCM
-- Mục đích: Tìm khách hàng có nhiều địa chỉ ở các thành phố lớn
SELECT 
    c.customer_id,
    c.customer_name AS "Tên khách hàng",
    c.email AS "Email"
FROM customers c
INNER JOIN customer_addresses ca ON c.customer_id = ca.customer_id
WHERE ca.city = 'Hà Nội'

INTERSECT

SELECT 
    c.customer_id,
    c.customer_name,
    c.email
FROM customers c
INNER JOIN customer_addresses ca ON c.customer_id = ca.customer_id
WHERE ca.city = 'TP.HCM'

ORDER BY "Tên khách hàng";

-- TRUY VẤN BỔ SUNG: UNION/INTERSECT nâng cao
-- Tổng hợp thống kê từ nhiều nguồn
SELECT 'Customers' AS "Bảng", COUNT(*)::TEXT AS "Số bản ghi", 'Active' AS "Trạng thái"
FROM customers
UNION ALL
SELECT 'Products', COUNT(*)::TEXT, 'Available'
FROM products
UNION ALL
SELECT 'Orders', COUNT(*)::TEXT, 'All Status'
FROM orders
UNION ALL
SELECT 'Order Items', COUNT(*)::TEXT, 'Detailed'
FROM order_items
ORDER BY "Bảng";

-- Top customer theo nhiều tiêu chí
(
    SELECT 
        c.customer_id,
        c.customer_name,
        'Highest Spender' AS category
    FROM customers c
    INNER JOIN orders o ON c.customer_id = o.customer_id
    GROUP BY c.customer_id, c.customer_name
    ORDER BY SUM(o.total_amount) DESC
    LIMIT 3
)
UNION ALL
(
    SELECT 
        c.customer_id,
        c.customer_name,
        'Most Orders' AS category
    FROM customers c
    INNER JOIN orders o ON c.customer_id = o.customer_id
    GROUP BY c.customer_id, c.customer_name
    ORDER BY COUNT(o.order_id) DESC
    LIMIT 3
)
UNION ALL
(
    SELECT 
        customer_id,
        customer_name,
        'Newest Member' AS category
    FROM customers
    ORDER BY join_date DESC
    LIMIT 3
)
ORDER BY category, customer_id;

-- Phân tích khách hàng active vs inactive
SELECT 
    'Active Customers' AS "Loại",
    COUNT(DISTINCT c.customer_id) AS "Số lượng",
    TO_CHAR(SUM(o.total_amount), 'FM999,999,999,999') AS "Doanh thu"
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_date >= CURRENT_DATE - INTERVAL '90 days'

UNION ALL

SELECT 
    'Inactive Customers (>90 days)',
    COUNT(DISTINCT c.customer_id),
    TO_CHAR(COALESCE(SUM(o.total_amount), 0), 'FM999,999,999,999')
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id 
    AND o.order_date >= CURRENT_DATE - INTERVAL '90 days'
WHERE o.order_id IS NULL

UNION ALL

SELECT 
    'Total Customers',
    COUNT(*),
    TO_CHAR(COALESCE(SUM(o.total_amount), 0), 'FM999,999,999,999')
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id;

-- So sánh danh mục sản phẩm: Có tồn kho vs Đã bán hết
(
    SELECT 
        category AS "Danh mục",
        'In Stock' AS "Trạng thái",
        COUNT(*) AS "Số SP"
    FROM products
    WHERE stock_quantity > 0
    GROUP BY category
)
UNION
(
    SELECT 
        category,
        'Out of Stock',
        COUNT(*)
    FROM products
    WHERE stock_quantity = 0
    GROUP BY category
)
ORDER BY "Danh mục", "Trạng thái";

-- Tìm sản phẩm bán chạy NHẤT QUÁN (bán tốt mọi tháng)
SELECT 
    p.product_name AS "Sản phẩm nhất quán",
    COUNT(DISTINCT TO_CHAR(o.order_date, 'YYYY-MM')) AS "Số tháng bán được",
    SUM(oi.quantity) AS "Tổng SL bán"
FROM products p
INNER JOIN order_items oi ON p.product_id = oi.product_id
INNER JOIN orders o ON oi.order_id = o.order_id
GROUP BY p.product_id, p.product_name
HAVING COUNT(DISTINCT TO_CHAR(o.order_date, 'YYYY-MM')) >= 3  -- Bán ít nhất 3 tháng khác nhau
ORDER BY "Số tháng bán được" DESC, "Tổng SL bán" DESC;
