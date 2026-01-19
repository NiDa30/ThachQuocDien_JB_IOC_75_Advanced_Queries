-- PHẦN 4: JOINs - KẾT NỐI BẢNG (2 điểm)
-- Câu 13: Hiển thị thông tin đơn hàng kèm tên khách hàng và email (INNER JOIN)
-- Mục đích: Kết hợp thông tin từ bảng orders và customers
SELECT 
    o.order_id AS "Mã đơn hàng",
    o.order_date AS "Ngày đặt",
    c.customer_id AS "Mã KH",
    c.customer_name AS "Tên khách hàng",
    c.email AS "Email",
    c.city AS "Thành phố",
    TO_CHAR(o.total_amount, 'FM999,999,999,999') AS "Giá trị đơn",
    o.status AS "Trạng thái",
    -- Tính số ngày từ khi đặt hàng
    CURRENT_DATE - o.order_date AS "Số ngày từ đặt hàng"
FROM orders o
INNER JOIN customers c ON o.customer_id = c.customer_id
ORDER BY o.order_date DESC;

-- Thống kê chi tiết hơn với JOIN nhiều bảng
SELECT 
    o.order_id AS "Mã đơn hàng",
    TO_CHAR(o.order_date, 'DD/MM/YYYY') AS "Ngày đặt",
    c.customer_name AS "Khách hàng",
    c.email AS "Email",
    c.city AS "Thành phố",
    COUNT(oi.item_id) AS "Số loại SP",
    SUM(oi.quantity) AS "Tổng SL",
    TO_CHAR(o.total_amount, 'FM999,999,999,999') AS "Tổng tiền",
    o.status AS "Trạng thái",
    STRING_AGG(p.product_name, ', ' ORDER BY p.product_name) AS "Các sản phẩm"
FROM orders o
INNER JOIN customers c ON o.customer_id = c.customer_id
INNER JOIN order_items oi ON o.order_id = oi.order_id
INNER JOIN products p ON oi.product_id = p.product_id
GROUP BY o.order_id, o.order_date, c.customer_name, c.email, c.city, o.total_amount, o.status
ORDER BY o.order_date DESC;


-- Câu 14: Liệt kê tất cả khách hàng và số đơn hàng của họ (LEFT JOIN)
-- Mục đích: Hiển thị TẤT CẢ khách hàng, kể cả chưa mua hàng
SELECT 
    c.customer_id AS "Mã KH",
    c.customer_name AS "Tên khách hàng",
    c.email AS "Email",
    c.city AS "Thành phố",
    TO_CHAR(c.join_date, 'DD/MM/YYYY') AS "Ngày tham gia",
    COUNT(o.order_id) AS "Số đơn hàng",
    TO_CHAR(COALESCE(SUM(o.total_amount), 0), 'FM999,999,999,999') AS "Tổng chi tiêu",
    CASE 
        WHEN COUNT(o.order_id) = 0 THEN 'Chưa mua hàng'
        WHEN COUNT(o.order_id) = 1 THEN 'Khách hàng mới'
        WHEN COUNT(o.order_id) BETWEEN 2 AND 4 THEN 'Khách hàng thường'
        ELSE 'Khách hàng VIP'
    END AS "Phân loại",
    TO_CHAR(MAX(o.order_date), 'DD/MM/YYYY') AS "Đơn hàng gần nhất",
    CASE 
        WHEN MAX(o.order_date) IS NULL THEN NULL
        ELSE CURRENT_DATE - MAX(o.order_date)
    END AS "Số ngày từ đơn cuối"
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name, c.email, c.city, c.join_date
ORDER BY "Số đơn hàng" DESC, c.customer_name;
-- Phân tích khách hàng không hoạt động
SELECT 
    c.customer_id AS "Mã KH",
    c.customer_name AS "Tên khách hàng",
    c.email AS "Email",
    c.city AS "Thành phố",
    TO_CHAR(c.join_date, 'DD/MM/YYYY') AS "Ngày tham gia",
    CURRENT_DATE - c.join_date AS "Số ngày từ tham gia",
    'Chưa có đơn hàng nào' AS "Ghi chú"
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL  -- Khách hàng chưa có đơn hàng
ORDER BY c.join_date;

-- Câu 15: Hiển thị tất cả sản phẩm và số lượng đã bán (LEFT JOIN)
-- Mục đích: Hiển thị TẤT CẢ sản phẩm, kể cả chưa bán được

SELECT 
    p.product_id AS "Mã SP",
    p.product_name AS "Tên sản phẩm",
    p.category AS "Danh mục",
    TO_CHAR(p.price, 'FM999,999,999') AS "Giá bán",
    p.stock_quantity AS "Tồn kho",
    COALESCE(SUM(oi.quantity), 0) AS "Tổng SL đã bán",
    COUNT(DISTINCT oi.order_id) AS "Số đơn hàng",
    TO_CHAR(COALESCE(SUM(oi.quantity * oi.unit_price), 0), 'FM999,999,999,999') AS "Doanh thu",
    CASE 
        WHEN SUM(oi.quantity) IS NULL THEN 'Chưa bán'
        WHEN SUM(oi.quantity) < 10 THEN 'Bán chậm'
        WHEN SUM(oi.quantity) < 50 THEN 'Bán trung bình'
        ELSE 'Bán chạy'
    END AS "Đánh giá",
    -- Tính tỷ lệ hàng đã bán (nếu có dữ liệu bán)
    CASE 
        WHEN SUM(oi.quantity) IS NULL OR p.stock_quantity + COALESCE(SUM(oi.quantity), 0) = 0 
        THEN 0
        ELSE ROUND(
            COALESCE(SUM(oi.quantity), 0)::NUMERIC * 100 / 
            (p.stock_quantity + COALESCE(SUM(oi.quantity), 0)),
            2
        )
    END AS "% đã bán"
FROM products p
LEFT JOIN order_items oi ON p.product_id = oi.product_id
GROUP BY p.product_id, p.product_name, p.category, p.price, p.stock_quantity
ORDER BY "Tổng SL đã bán" DESC NULLS LAST, p.product_name;

-- Phân tích sản phẩm bán chậm
SELECT 
    p.product_id AS "Mã SP",
    p.product_name AS "Tên sản phẩm",
    p.category AS "Danh mục",
    TO_CHAR(p.price, 'FM999,999,999') AS "Giá bán",
    p.stock_quantity AS "Tồn kho",
    COALESCE(SUM(oi.quantity), 0) AS "Đã bán",
    TO_CHAR(p.price * p.stock_quantity, 'FM999,999,999,999') AS "Giá trị tồn kho"
FROM products p
LEFT JOIN order_items oi ON p.product_id = oi.product_id
GROUP BY p.product_id, p.product_name, p.category, p.price, p.stock_quantity
HAVING COALESCE(SUM(oi.quantity), 0) < 10  -- Bán ít hơn 10 sản phẩm
ORDER BY p.stock_quantity DESC, p.price DESC;

-- Câu 16: Liệt kê tất cả danh mục và số sản phẩm trong mỗi danh mục (LEFT JOIN)
-- Mục đích: Thống kê sản phẩm theo danh mục
-- Trường hợp 1: Thống kê từ bảng products (GROUP BY category)
SELECT 
    p.category AS "Danh mục",
    COUNT(p.product_id) AS "Số sản phẩm",
    SUM(p.stock_quantity) AS "Tổng tồn kho",
    TO_CHAR(AVG(p.price), 'FM999,999,999') AS "Giá TB",
    TO_CHAR(MIN(p.price), 'FM999,999,999') AS "Giá thấp nhất",
    TO_CHAR(MAX(p.price), 'FM999,999,999') AS "Giá cao nhất",
    TO_CHAR(SUM(p.price * p.stock_quantity), 'FM999,999,999,999') AS "Giá trị tồn kho",
    -- Tính số lượng đã bán
    COALESCE(SUM(sold.total_sold), 0) AS "Tổng đã bán",
    TO_CHAR(COALESCE(SUM(sold.revenue), 0), 'FM999,999,999,999') AS "Doanh thu"
FROM products p
LEFT JOIN (
    SELECT 
        product_id,
        SUM(quantity) AS total_sold,
        SUM(quantity * unit_price) AS revenue
    FROM order_items
    GROUP BY product_id
) sold ON p.product_id = sold.product_id
GROUP BY p.category
ORDER BY "Số sản phẩm" DESC;


-- Trường hợp 2: Nếu có bảng categories riêng, dùng LEFT JOIN để hiển thị cả danh mục chưa có sản phẩm
SELECT 
    cat.category_id AS "Mã danh mục",
    cat.category_name AS "Tên danh mục",
    cat.description AS "Mô tả",
    COUNT(p.product_id) AS "Số sản phẩm",
    COALESCE(SUM(p.stock_quantity), 0) AS "Tổng tồn kho",
    TO_CHAR(COALESCE(AVG(p.price), 0), 'FM999,999,999') AS "Giá TB",
    TO_CHAR(COALESCE(SUM(p.price * p.stock_quantity), 0), 'FM999,999,999,999') AS "Giá trị tồn"
FROM categories cat
LEFT JOIN products p ON cat.category_name = p.category
GROUP BY cat.category_id, cat.category_name, cat.description
ORDER BY "Số sản phẩm" DESC;

-- TRUY VẤN BỔ SUNG: JOINs nâng cao
SELECT 
    COALESCE(c.customer_id, o.customer_id) AS "Mã KH",
    c.customer_name AS "Tên KH",
    c.email AS "Email",
    o.order_id AS "Mã đơn hàng",
    o.order_date AS "Ngày đặt",
    TO_CHAR(o.total_amount, 'FM999,999,999,999') AS "Giá trị",
    CASE 
        WHEN c.customer_id IS NULL THEN 'Đơn hàng không có KH'
        WHEN o.order_id IS NULL THEN 'KH chưa có đơn'
        ELSE 'Bình thường'
    END AS "Trạng thái"
FROM customers c
FULL OUTER JOIN orders o ON c.customer_id = o.customer_id
ORDER BY c.customer_id NULLS LAST, o.order_date;


-- CROSS JOIN: Tạo ma trận sản phẩm x khách hàng (để phân tích recommendation)
-- Cảnh báo: CROSS JOIN tạo ra Cartesian product, dữ liệu rất lớn!
SELECT 
    c.customer_name AS "Khách hàng",
    p.product_name AS "Sản phẩm",
    p.category AS "Danh mục",
    CASE 
        WHEN purchased.product_id IS NOT NULL THEN 'Đã mua'
        ELSE 'Chưa mua'
    END AS "Trạng thái"
FROM customers c
CROSS JOIN products p
LEFT JOIN (
    SELECT DISTINCT o.customer_id, oi.product_id
    FROM orders o
    INNER JOIN order_items oi ON o.order_id = oi.order_id
) purchased ON c.customer_id = purchased.customer_id AND p.product_id = purchased.product_id
WHERE c.customer_id <= 3  -- Giới hạn để tránh quá nhiều dữ liệu
ORDER BY c.customer_name, p.category, p.product_name;


-- SELF JOIN: Tìm khách hàng từ cùng một thành phố
SELECT 
    c1.customer_id AS "Mã KH 1",
    c1.customer_name AS "Khách hàng 1",
    c2.customer_id AS "Mã KH 2",
    c2.customer_name AS "Khách hàng 2",
    c1.city AS "Thành phố chung",
    c1.email AS "Email KH1",
    c2.email AS "Email KH2"
FROM customers c1
INNER JOIN customers c2 ON c1.city = c2.city AND c1.customer_id < c2.customer_id
ORDER BY c1.city, c1.customer_name;


-- JOIN nhiều bảng: Phân tích chi tiết đơn hàng
SELECT 
    o.order_id AS "Mã đơn",
    TO_CHAR(o.order_date, 'DD/MM/YYYY') AS "Ngày đặt",
    c.customer_name AS "Khách hàng",
    c.city AS "Thành phố",
    p.product_name AS "Sản phẩm",
    p.category AS "Danh mục",
    oi.quantity AS "SL",
    TO_CHAR(oi.unit_price, 'FM999,999,999') AS "Đơn giá",
    TO_CHAR(oi.quantity * oi.unit_price, 'FM999,999,999') AS "Thành tiền",
    o.status AS "Trạng thái"
FROM orders o
INNER JOIN customers c ON o.customer_id = c.customer_id
INNER JOIN order_items oi ON o.order_id = oi.order_id
INNER JOIN products p ON oi.product_id = p.product_id
ORDER BY o.order_date DESC, o.order_id, p.product_name;


-- Phân tích RFM (Recency, Frequency, Monetary) với JOIN
WITH customer_rfm AS (
    SELECT 
        c.customer_id,
        c.customer_name,
        c.email,
        c.city,
        -- Recency: Số ngày từ đơn hàng gần nhất
        CURRENT_DATE - MAX(o.order_date) AS recency_days,
        -- Frequency: Số lượng đơn hàng
        COUNT(o.order_id) AS frequency,
        -- Monetary: Tổng chi tiêu
        SUM(o.total_amount) AS monetary
    FROM customers c
    LEFT JOIN orders o ON c.customer_id = o.customer_id
    GROUP BY c.customer_id, c.customer_name, c.email, c.city
)
SELECT 
    customer_id AS "Mã KH",
    customer_name AS "Tên KH",
    email AS "Email",
    city AS "Thành phố",
    recency_days AS "Ngày từ đơn cuối",
    frequency AS "Số đơn hàng",
    TO_CHAR(monetary, 'FM999,999,999,999') AS "Tổng chi tiêu",
    CASE 
        WHEN frequency = 0 THEN 'Inactive'
        WHEN recency_days <= 30 AND frequency >= 3 THEN 'Champions'
        WHEN recency_days <= 30 THEN 'Recent Customers'
        WHEN frequency >= 5 THEN 'Loyal Customers'
        WHEN recency_days > 90 THEN 'At Risk'
        ELSE 'Regular'
    END AS "Phân khúc RFM"
FROM customer_rfm
ORDER BY frequency DESC, monetary DESC;
