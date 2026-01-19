-- PHẦN 1: ALIAS VÀ AGGREGATE FUNCTIONS (2 điểm)
-- Câu 1: Liệt kê danh sách sản phẩm với ALIAS
-- Mục đích: Sử dụng ALIAS để đặt tên tiếng Việt cho các cột
SELECT 
    product_id AS "Mã SP",
    product_name AS "Tên SP",
    category AS "Danh mục",
    price AS "Đơn giá",
    stock_quantity AS "Số lượng tồn"
FROM products
ORDER BY product_id;

-- Câu 2: Tính tổng số khách hàng theo từng thành phố
-- Mục đích: Sử dụng COUNT và GROUP BY để đếm khách hàng theo thành phố

SELECT 
    city AS "Thành phố",
    COUNT(*) AS "Số lượng khách hàng"
FROM customers
GROUP BY city
ORDER BY "Số lượng khách hàng" DESC, city;

-- Câu 3: Tìm giá cao nhất, thấp nhất và trung bình theo danh mục
-- Mục đích: Sử dụng các hàm MAX, MIN, AVG với GROUP BY
SELECT 
    category AS "Danh mục",
    COUNT(*) AS "Số sản phẩm",
    TO_CHAR(MAX(price), 'FM999,999,999') AS "Giá cao nhất",
    TO_CHAR(MIN(price), 'FM999,999,999') AS "Giá thấp nhất",
    TO_CHAR(AVG(price), 'FM999,999,999') AS "Giá trung bình",
    TO_CHAR(SUM(stock_quantity), 'FM999,999') AS "Tổng tồn kho"
FROM products
GROUP BY category
ORDER BY AVG(price) DESC;

-- Câu 4: Đếm số đơn hàng theo từng trạng thái
-- Mục đích: Phân tích phân bố đơn hàng theo trạng thái
SELECT 
    status AS "Trạng thái",
    COUNT(*) AS "Số đơn hàng",
    ROUND(
        COUNT(*) * 100.0 / (SELECT COUNT(*) FROM orders), 
        2
    ) AS "Phần trăm (%)",
    TO_CHAR(SUM(total_amount), 'FM999,999,999,999') AS "Tổng giá trị",
    TO_CHAR(AVG(total_amount), 'FM999,999,999') AS "Giá trị TB"
FROM orders
GROUP BY status
ORDER BY "Số đơn hàng" DESC;

-- TRUY VẤN BỔ SUNG: Thống kê tổng hợp tất cả
-- Tổng quan về doanh thu
SELECT 
    'Tổng số đơn hàng' AS "Chỉ số",
    COUNT(*)::TEXT AS "Giá trị"
FROM orders
UNION ALL
SELECT 
    'Tổng doanh thu',
    TO_CHAR(SUM(total_amount), 'FM999,999,999,999') || ' VND'
FROM orders
UNION ALL
SELECT 
    'Doanh thu trung bình/đơn',
    TO_CHAR(AVG(total_amount), 'FM999,999,999') || ' VND'
FROM orders
UNION ALL
SELECT 
    'Đơn hàng lớn nhất',
    TO_CHAR(MAX(total_amount), 'FM999,999,999') || ' VND'
FROM orders
UNION ALL
SELECT 
    'Đơn hàng nhỏ nhất',
    TO_CHAR(MIN(total_amount), 'FM999,999,999') || ' VND'
FROM orders;

-- Thống kê khách hàng
SELECT 
    TO_CHAR(join_date, 'YYYY-MM') AS "Tháng tham gia",
    COUNT(*) AS "Số khách hàng mới",
    STRING_AGG(city, ', ' ORDER BY city) AS "Các thành phố"
FROM customers
GROUP BY TO_CHAR(join_date, 'YYYY-MM')
ORDER BY "Tháng tham gia";

-- Thống kê sản phẩm theo khoảng giá
SELECT 
    CASE 
        WHEN price < 500000 THEN 'Dưới 500K'
        WHEN price < 5000000 THEN '500K - 5M'
        WHEN price < 15000000 THEN '5M - 15M'
        WHEN price < 30000000 THEN '15M - 30M'
        ELSE 'Trên 30M'
    END AS "Khoảng giá",
    COUNT(*) AS "Số sản phẩm",
    TO_CHAR(AVG(price), 'FM999,999,999') AS "Giá TB",
    STRING_AGG(DISTINCT category, ', ') AS "Danh mục"
FROM products
GROUP BY 
    CASE 
        WHEN price < 500000 THEN 'Dưới 500K'
        WHEN price < 5000000 THEN '500K - 5M'
        WHEN price < 15000000 THEN '5M - 15M'
        WHEN price < 30000000 THEN '15M - 30M'
        ELSE 'Trên 30M'
    END
ORDER BY MIN(price);
