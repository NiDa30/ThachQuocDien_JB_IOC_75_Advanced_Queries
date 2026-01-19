
-- Xóa các bảng nếu đã tồn tại (theo thứ tự phụ thuộc)
DROP TABLE IF EXISTS order_items CASCADE;
DROP TABLE IF EXISTS orders CASCADE;
DROP TABLE IF EXISTS products CASCADE;
DROP TABLE IF EXISTS categories CASCADE;
DROP TABLE IF EXISTS customers CASCADE;
DROP TABLE IF EXISTS email_marketing CASCADE;
DROP TABLE IF EXISTS customer_addresses CASCADE;

-- 1. TẠO CÁC BẢNG
-- Bảng categories (tạo trước vì products phụ thuộc vào nó)
CREATE TABLE categories (
    category_id SERIAL PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL,
    description TEXT
);

-- Bảng customers
CREATE TABLE customers (
    customer_id SERIAL PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    city VARCHAR(50),
    join_date DATE NOT NULL DEFAULT CURRENT_DATE
);

-- Bảng products
CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    product_name VARCHAR(200) NOT NULL,
    category VARCHAR(50) NOT NULL,
    price DECIMAL(10, 2) NOT NULL CHECK (price >= 0),
    stock_quantity INTEGER NOT NULL DEFAULT 0 CHECK (stock_quantity >= 0)
);

-- Bảng orders
CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    customer_id INTEGER NOT NULL,
    order_date DATE NOT NULL DEFAULT CURRENT_DATE,
    total_amount DECIMAL(10, 2) NOT NULL CHECK (total_amount >= 0),
    status VARCHAR(20) NOT NULL DEFAULT 'pending',
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

-- Bảng order_items
CREATE TABLE order_items (
    item_id SERIAL PRIMARY KEY,
    order_id INTEGER NOT NULL,
    product_id INTEGER NOT NULL,
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(10, 2) NOT NULL CHECK (unit_price >= 0),
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- Bảng phụ cho UNION/INTERSECT exercises
CREATE TABLE email_marketing (
    email VARCHAR(100) PRIMARY KEY,
    subscription_date DATE DEFAULT CURRENT_DATE
);

-- Bảng phụ cho bài tập INTERSECT (khách hàng có nhiều địa chỉ)
CREATE TABLE customer_addresses (
    address_id SERIAL PRIMARY KEY,
    customer_id INTEGER NOT NULL,
    city VARCHAR(50) NOT NULL,
    address TEXT,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);
-- 2. THÊM DỮ LIỆU MẪU
-- Thêm categories
INSERT INTO categories (category_name, description) VALUES
('Electronics', 'Electronic devices and accessories'),
('Books', 'Physical and digital books'),
('Clothing', 'Apparel and fashion items'),
('Home & Garden', 'Home improvement and garden supplies'),
('Sports', 'Sports equipment and accessories');

-- Thêm customers (15 khách hàng từ các thành phố khác nhau)
INSERT INTO customers (customer_name, email, city, join_date) VALUES
('Nguyễn Văn An', 'an.nguyen@email.com', 'Hà Nội', '2023-01-15'),
('Trần Thị Bình', 'binh.tran@email.com', 'Hà Nội', '2023-02-20'),
('Lê Văn Cường', 'cuong.le@email.com', 'TP.HCM', '2023-03-10'),
('Phạm Thị Dung', 'dung.pham@email.com', 'TP.HCM', '2023-03-25'),
('Hoàng Văn Em', 'em.hoang@email.com', 'Đà Nẵng', '2023-04-05'),
('Võ Thị Phượng', 'phuong.vo@email.com', 'Hà Nội', '2023-04-20'),
('Đặng Văn Giang', 'giang.dang@email.com', 'TP.HCM', '2023-05-15'),
('Bùi Thị Hoa', 'hoa.bui@email.com', 'Hà Nội', '2023-06-01'),
('Lý Văn Khoa', 'khoa.ly@email.com', 'TP.HCM', '2023-06-15'),
('Trương Thị Lan', 'lan.truong@email.com', 'Hà Nội', '2023-07-20'),
('Phan Văn Minh', 'minh.phan@email.com', 'TP.HCM', '2023-08-10'),
('Đỗ Thị Nga', 'nga.do@email.com', 'Hà Nội', '2023-09-05'),
('Mai Văn Oanh', 'oanh.mai@email.com', 'Đà Nẵng', '2023-10-12'),
('Chu Thị Phương', 'phuong.chu@email.com', 'Cần Thơ', '2023-11-18'),
('Đinh Văn Quân', 'quan.dinh@email.com', 'Hải Phòng', '2023-12-05');

-- Thêm products (25 sản phẩm với các danh mục khác nhau)
INSERT INTO products (product_name, category, price, stock_quantity) VALUES
-- Electronics
('iPhone 15 Pro', 'Electronics', 29990000, 50),
('Samsung Galaxy S24', 'Electronics', 24990000, 45),
('MacBook Air M3', 'Electronics', 34990000, 30),
('Dell XPS 15', 'Electronics', 32990000, 25),
('AirPods Pro', 'Electronics', 6990000, 120),
('Sony WH-1000XM5', 'Electronics', 8990000, 80),
('iPad Air', 'Electronics', 17990000, 40),
-- Books
('Sapiens', 'Books', 299000, 150),
('Atomic Habits', 'Books', 249000, 200),
('The Lean Startup', 'Books', 189000, 180),
('Thinking Fast and Slow', 'Books', 349000, 90),
('Clean Code', 'Books', 450000, 75),
-- Clothing
('Nike Air Max', 'Clothing', 3290000, 60),
('Adidas Ultraboost', 'Clothing', 4590000, 55),
('Uniqlo T-Shirt', 'Clothing', 299000, 300),
('Zara Jacket', 'Clothing', 1990000, 85),
('Levi''s Jeans', 'Clothing', 1590000, 120),
-- Home & Garden
('Dyson Vacuum V15', 'Home & Garden', 15990000, 35),
('Philips Air Purifier', 'Home & Garden', 8990000, 45),
('IKEA Desk', 'Home & Garden', 2990000, 20),
-- Sports
('Yoga Mat Premium', 'Sports', 890000, 150),
('Dumbbells Set 20kg', 'Sports', 2490000, 70),
('Treadmill ProForm', 'Sports', 18990000, 15),
('Tennis Racket Wilson', 'Sports', 3490000, 50),
('Mountain Bike Giant', 'Sports', 12990000, 25);

-- Thêm orders (30 đơn hàng với các trạng thái khác nhau)
INSERT INTO orders (customer_id, order_date, total_amount, status) VALUES
-- Tháng 12/2023
(1, '2023-12-05', 30289000, 'completed'),
(1, '2023-12-15', 6990000, 'completed'),
(2, '2023-12-10', 299000, 'completed'),
(3, '2023-12-12', 24990000, 'completed'),
(4, '2023-12-18', 3290000, 'completed'),
-- Tháng 1/2024
(1, '2024-01-08', 17990000, 'completed'),
(5, '2024-01-10', 548000, 'completed'),
(6, '2024-01-12', 15990000, 'completed'),
(7, '2024-01-15', 34990000, 'completed'),
(8, '2024-01-20', 8990000, 'completed'),
(9, '2024-01-22', 4590000, 'completed'),
(10, '2024-01-25', 299000, 'completed'),
(2, '2024-01-28', 1990000, 'completed'),
-- Tháng 2-11/2024
(3, '2024-02-05', 2990000, 'completed'),
(4, '2024-03-10', 890000, 'completed'),
(6, '2024-04-15', 12990000, 'completed'),
(7, '2024-05-20', 3490000, 'completed'),
(11, '2024-06-12', 29990000, 'completed'),
(11, '2024-07-08', 249000, 'completed'),
(12, '2024-08-14', 1590000, 'completed'),
(12, '2024-09-22', 18990000, 'completed'),
(11, '2024-10-18', 8990000, 'completed'),
(13, '2024-11-25', 2490000, 'completed'),
-- Tháng 12/2024
(2, '2024-12-05', 34990000, 'completed'),
(14, '2024-12-08', 6990000, 'processing'),
(15, '2024-12-10', 450000, 'shipped'),
-- Tháng 1/2025 (tháng hiện tại theo đề bài)
(1, '2025-01-02', 8990000, 'completed'),
(3, '2025-01-05', 17990000, 'processing'),
(6, '2025-01-08', 3290000, 'pending'),
(8, '2025-01-12', 24990000, 'shipped');

-- Thêm order_items (chi tiết đơn hàng)
INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
-- Order 1: iPhone + AirPods
(1, 1, 1, 29990000),
(1, 5, 1, 6990000),
-- Order 2: AirPods
(2, 5, 1, 6990000),
-- Order 3: Sapiens
(3, 8, 1, 299000),
-- Order 4: Samsung Galaxy
(4, 2, 1, 24990000),
-- Order 5: Nike Air Max
(5, 13, 1, 3290000),
-- Order 6: iPad Air
(6, 7, 1, 17990000),
-- Order 7: Books
(7, 8, 1, 299000),
(7, 9, 1, 249000),
-- Order 8: Dyson Vacuum
(8, 18, 1, 15990000),
-- Order 9: MacBook Air
(9, 3, 1, 34990000),
-- Order 10: Sony Headphones
(10, 6, 1, 8990000),
-- Order 11: Adidas shoes
(11, 14, 1, 4590000),
-- Order 12: Sapiens
(12, 8, 1, 299000),
-- Order 13: Zara Jacket
(13, 16, 1, 1990000),
-- Order 14: IKEA Desk
(14, 20, 1, 2990000),
-- Order 15: Yoga Mat
(15, 21, 1, 890000),
-- Order 16: Mountain Bike
(16, 25, 1, 12990000),
-- Order 17: Tennis Racket
(17, 24, 1, 3490000),
-- Order 18: iPhone
(18, 1, 1, 29990000),
-- Order 19: Atomic Habits
(19, 9, 1, 249000),
-- Order 20: Levi's Jeans
(20, 17, 1, 1590000),
-- Order 21: Treadmill
(21, 23, 1, 18990000),
-- Order 22: Sony Headphones
(22, 6, 1, 8990000),
-- Order 23: Dumbbells
(23, 22, 1, 2490000),
-- Order 24: MacBook Air
(24, 3, 1, 34990000),
-- Order 25: AirPods
(25, 5, 1, 6990000),
-- Order 26: Clean Code
(26, 12, 1, 450000),
-- Order 27: Sony Headphones
(27, 6, 1, 8990000),
-- Order 28: iPad Air
(28, 7, 1, 17990000),
-- Order 29: Nike Air Max
(29, 13, 1, 3290000),
-- Order 30: Samsung Galaxy
(30, 2, 1, 24990000),
-- Thêm một số items có quantity > 1
(7, 15, 10, 299000),
(10, 21, 5, 890000),
(15, 15, 20, 299000),
(19, 8, 15, 299000),
(22, 9, 20, 249000);

-- Thêm email marketing
INSERT INTO email_marketing (email, subscription_date) VALUES
('an.nguyen@email.com', '2023-01-10'),
('binh.tran@email.com', '2023-02-15'),
('cuong.le@email.com', '2023-03-05'),
('marketing1@email.com', '2023-05-20'),
('marketing2@email.com', '2023-06-15'),
('marketing3@email.com', '2023-08-10'),
('phuong.vo@email.com', '2023-09-25'),
('marketing4@email.com', '2023-11-12');

-- Thêm customer addresses (một số khách hàng có địa chỉ ở cả Hà Nội và TP.HCM)
INSERT INTO customer_addresses (customer_id, city, address) VALUES
(1, 'Hà Nội', '123 Đường Láng, Đống Đa'),
(1, 'TP.HCM', '456 Nguyễn Huệ, Quận 1'),
(2, 'Hà Nội', '789 Trần Duy Hưng, Cầu Giấy'),
(3, 'TP.HCM', '321 Lê Lợi, Quận 1'),
(3, 'Hà Nội', '654 Giảng Võ, Ba Đình'),
(6, 'Hà Nội', '111 Nguyễn Chí Thanh, Đống Đa'),
(6, 'TP.HCM', '222 Pasteur, Quận 3');

-- 3. TẠO INDEXES ĐỂ TỐI ƯU HIỆU SUẤT
CREATE INDEX idx_orders_customer_id ON orders(customer_id);
CREATE INDEX idx_orders_order_date ON orders(order_date);
CREATE INDEX idx_order_items_order_id ON order_items(order_id);
CREATE INDEX idx_order_items_product_id ON order_items(product_id);
CREATE INDEX idx_products_category ON products(category);
CREATE INDEX idx_customers_city ON customers(city);

-- DỮ LIỆU BỔ SUNG: Để câu 8 có kết quả 
INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
-- Sản phẩm 15: Uniqlo T-Shirt - Sản phẩm bán chạy nhất (giá rẻ, phổ biến)
(1, 15, 15, 299000), 
(5, 15, 10, 299000), 
(10, 15, 8, 299000),  
(20, 15, 12, 299000),  

-- Sản phẩm 8: Sapiens - Sách bán chạy
(2, 8, 10, 299000),    
(4, 8, 8, 299000),   
(6, 8, 12, 299000),   
(8, 8, 15, 299000),    

-- Sản phẩm 9: Atomic Habits - Sách bán chạy
(3, 9, 10, 249000),  
(5, 9, 15, 249000),    
(7, 9, 8, 249000),   
(11, 9, 12, 249000),   

-- Sản phẩm 21: Yoga Mat Premium - Thể thao phổ biến
(4, 21, 10, 890000),   
(9, 21, 15, 890000),   
(12, 21, 8, 890000),  
(14, 21, 12, 890000),  
(16, 21, 10, 890000);

-- Ghi chú: 
-- Sau khi thêm dữ liệu này, có 4 sản phẩm có tổng SL bán > 50:
-- 1. Uniqlo T-Shirt (product_id=15): ~90 units
-- 2. Atomic Habits (product_id=9): ~66 units  
-- 3. Yoga Mat Premium (product_id=21): ~61 units
-- 4. Sapiens (product_id=8): ~61 units

-- Bổ sung cho câu 19 (INTERSECT tháng này & tháng trước):
-- Tạo sản phẩm bán được ở CẢ tháng 12/2024 và 01/2025
-- Product 5 (AirPods Pro) đã bán ở Order 25 (T12/2024), thêm vào Order 27 (T01/2025)
INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES (27, 5, 2, 6990000);

-- Product 6 (Sony Headphones) đã bán ở Order 27 (T01/2025), thêm vào Order 24 (T12/2024)
INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES (24, 6, 1, 8990000);
 

