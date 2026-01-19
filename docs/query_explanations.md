## PHẦN 1: ALIAS & AGGREGATE FUNCTIONS
### Câu 1: Liệt kê sản phẩm với ALIAS
**Mục đích**: Đổi tên cột sang tiếng Việt để dễ đọc  
**Kỹ thuật**: Sử dụng `AS` để đặt alias  
**Ứng dụng**: Báo cáo cho người dùng cuối, export Excel
```sql
SELECT 
    product_name AS "Tên SP",
    price AS "Đơn giá"
FROM products;
```
**Lưu ý**: Dùng dấu ngoặc kép `" "` cho alias có ký tự đặc biệt hoặc tiếng Việt.

---

### Câu 2: Tính tổng khách hàng theo thành phố
**Mục đích**: Đếm số lượng khách hàng mỗi thành phố  
**Kỹ thuật**: `COUNT(*)` với `GROUP BY`  
**Ứng dụng**: Phân tích thị trường, chiến lược mở rộng

```sql
SELECT 
    city AS "Thành phố",
    COUNT(*) AS "Số lượng khách hàng"
FROM customers
GROUP BY city;
```

**Giải thích**:
- `COUNT(*)`: Đếm tất cả dòng trong nhóm
- `GROUP BY city`: Nhóm theo thành phố
- Kết quả: Mỗi thành phố một dòng với số lượng khách hàng

### Câu 3: Giá cao/thấp/TB theo danh mục
**Mục đích**: Phân tích khoảng giá của từng danh mục sản phẩm  
**Kỹ thuật**: `MAX()`, `MIN()`, `AVG()` với `GROUP BY`

```sql
SELECT 
    category,
    MAX(price) AS "Giá cao nhất",
    MIN(price) AS "Giá thấp nhất",
    AVG(price) AS "Giá trung bình"
FROM products
GROUP BY category;
```

**Các hàm aggregate quan trọng**:
- `COUNT()`: Đếm số lượng
- `SUM()`: Tính tổng
- `AVG()`: Tính trung bình
- `MAX()`: Giá trị lớn nhất
- `MIN()`: Giá trị nhỏ nhất

---

### Câu 4: Đếm đơn hàng theo trạng thái
**Mục đích**: Phân tích phân bố đơn hàng  
**Kỹ thuật**: `COUNT()` với tính phần trăm

```sql
SELECT 
    status,
    COUNT(*) AS "Số đơn",
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM orders), 2) AS "Phần trăm"
FROM orders
GROUP BY status;
```

**Lưu ý**: 
- Nhân với `100.0` (không phải `100`) để PostgreSQL tính số thập phân
- Dùng subquery `(SELECT COUNT(*) FROM orders)` để lấy tổng

---

## PHẦN 2: GROUP BY & HAVING

### Sự khác biệt WHERE vs HAVING

| Tiêu chí | WHERE | HAVING |
|----------|-------|--------|
| **Thời điểm lọc** | TRƯỚC khi `GROUP BY` | SAU khi `GROUP BY` |
| **Lọc gì** | Lọc từng dòng dữ liệu | Lọc nhóm dữ liệu |
| **Dùng với hàm tổng hợp** | KHÔNG được | ĐƯỢC |

**Ví dụ sai**: 
```sql
-- SAI! Không dùng WHERE với COUNT(*)
SELECT city, COUNT(*) 
FROM customers 
WHERE COUNT(*) >= 5  -- LỖI!
GROUP BY city;
```

**Ví dụ đúng**:
```sql
-- ĐÚNG! Dùng HAVING với COUNT(*)
SELECT city, COUNT(*) 
FROM customers 
GROUP BY city
HAVING COUNT(*) >= 5;
```

---

### Câu 5: Khách hàng có >= 3 đơn hàng
**Mục đích**: Tìm khách hàng trung thành (VIP)  
**Kỹ thuật**: `JOIN` + `GROUP BY` + `HAVING`

```sql
SELECT 
    c.customer_name,
    COUNT(o.order_id) AS "Số đơn"
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(o.order_id) >= 3;
```

**Quy trình**:
1. JOIN customers với orders
2. GROUP BY theo khách hàng
3. Đếm số đơn hàng mỗi khách
4. HAVING lọc chỉ giữ khách >= 3 đơn

---

### Câu 6: Danh mục có tồn kho > 100
**Mục đích**: Quản lý kho, tìm danh mục tồn nhiều  
**Kỹ thuật**: `SUM()` với `HAVING`

```sql
SELECT 
    category,
    SUM(stock_quantity) AS "Tổng tồn kho"
FROM products
GROUP BY category
HAVING SUM(stock_quantity) > 100;
```

---

### Câu 7: Thành phố có >= 5 khách hàng
**Mục đích**: Xác định thị trường lớn  
**Kỹ thuật**: Tương tự câu 5

---

### Câu 8: Sản phẩm bán > 50 đơn vị
**Mục đích**: Tìm best-seller  
**Kỹ thuật**: JOIN order_items, GROUP BY product, HAVING SUM(quantity)

```sql
SELECT 
    p.product_name,
    SUM(oi.quantity) AS "Tổng bán"
FROM products p
INNER JOIN order_items oi ON p.product_id = oi.product_id
GROUP BY p.product_id, p.product_name
HAVING SUM(oi.quantity) > 50;
```

---

## PHẦN 3: SUBQUERIES (Truy vấn con)

### Các loại Subquery

1. **Scalar Subquery**: Trả về 1 giá trị duy nhất
2. **Row Subquery**: Trả về 1 dòng nhiều cột
3. **Table Subquery**: Trả về nhiều dòng nhiều cột

### Vị trí sử dụng Subquery

- **SELECT**: Tính toán giá trị động
- **FROM**: Dùng như bảng tạm
- **WHERE**: Lọc dữ liệu
- **HAVING**: Lọc nhóm

---

### Câu 9: Khách hàng chi tiêu cao nhất
**Mục đích**: Tìm VIP customer  
**Kỹ thuật**: Subquery trong HAVING

```sql
SELECT c.customer_name, SUM(o.total_amount) AS total
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id
HAVING SUM(o.total_amount) = (
    SELECT MAX(total_spent)
    FROM (
        SELECT SUM(total_amount) AS total_spent
        FROM orders
        GROUP BY customer_id
    ) AS customer_totals
);
```

**Giải thích**:
1. Subquery trong cùng: Tính tổng chi tiêu mỗi khách hàng
2. Subquery giữa: Tìm MAX trong các tổng đó
3. Query chính: Lấy khách hàng có tổng = MAX

**Cách 2: Dùng CTE (dễ đọc hơn)**:
```sql
WITH customer_spending AS (
    SELECT customer_id, SUM(total_amount) AS total
    FROM orders
    GROUP BY customer_id
)
SELECT * FROM customer_spending
WHERE total = (SELECT MAX(total) FROM customer_spending);
```

---

### Câu 10: Sản phẩm chưa bán
**Mục đích**: Tìm hàng tồn kho chưa có doanh thu  
**Kỹ thuật**: `NOT IN`, `NOT EXISTS`, hoặc `LEFT JOIN`

**Cách 1: NOT IN**
```sql
SELECT * FROM products
WHERE product_id NOT IN (
    SELECT DISTINCT product_id FROM order_items
);
```

**Cách 2: NOT EXISTS (hiệu quả hơn với dữ liệu lớn)**
```sql
SELECT * FROM products p
WHERE NOT EXISTS (
    SELECT 1 FROM order_items oi
    WHERE oi.product_id = p.product_id
);
```

**Cách 3: LEFT JOIN**
```sql
SELECT p.* FROM products p
LEFT JOIN order_items oi ON p.product_id = oi.product_id
WHERE oi.product_id IS NULL;
```

**So sánh**:
- `NOT IN`: Đơn giản nhưng chậm, có thể lỗi với NULL
- `NOT EXISTS`: Nhanh nhất, recommend cho dữ liệu lớn
- `LEFT JOIN`: Dễ hiểu, dùng tốt khi cần thêm thông tin từ bảng phụ

---

### Câu 11: Đơn hàng đầu tiên tháng này
**Mục đích**: Tìm first order của kỳ  
**Kỹ thuật**: Subquery với `MIN(order_date)`

```sql
SELECT * FROM orders
WHERE order_date = (
    SELECT MIN(order_date) FROM orders
    WHERE EXTRACT(YEAR FROM order_date) = 2025
      AND EXTRACT(MONTH FROM order_date) = 1
);
```

**Window Function approach (advanced)**:
```sql
SELECT * FROM (
    SELECT *, 
           ROW_NUMBER() OVER (ORDER BY order_date) AS rn
    FROM orders
    WHERE EXTRACT(YEAR FROM order_date) = 2025
      AND EXTRACT(MONTH FROM order_date) = 1
) ranked
WHERE rn = 1;
```

---

### Câu 12: Sản phẩm giá > TB danh mục
**Mục đích**: Tìm sản phẩm cao cấp  
**Kỹ thuật**: Correlated Subquery (truy vấn con tương quan)

```sql
SELECT p.product_name, p.price, p.category
FROM products p
WHERE p.price > (
    SELECT AVG(price)
    FROM products p2
    WHERE p2.category = p.category  -- Correlated!
);
```

**Giải thích**:
- Subquery chạy **MỖI DÒNG** của query chính
- `p2.category = p.category`: Liên kết với query ngoài
- Hiệu suất: Chậm hơn JOIN, nhưng đôi khi dễ hiểu hơn

**Cách tối ưu hơn: JOIN với subquery**
```sql
SELECT p.product_name, p.price, avg_price
FROM products p
JOIN (
    SELECT category, AVG(price) AS avg_price
    FROM products
    GROUP BY category
) cat_avg ON p.category = cat_avg.category
WHERE p.price > cat_avg.avg_price;
```

---

## PHẦN 4: JOINs

### So sánh các loại JOIN

| Loại JOIN | Lấy dữ liệu | Khi nào dùng |
|-----------|-------------|--------------|
| **INNER JOIN** | Chỉ lấy khớp cả 2 bên | Muốn bỏ qua dữ liệu không liên kết |
| **LEFT JOIN** | Tất cả bên trái + khớp bên phải | Muốn giữ tất cả records bên trái |
| **RIGHT JOIN** | Tất cả bên phải + khớp bên trái | Ít dùng, có thể đổi thành LEFT |
| **FULL OUTER** | Tất cả cả 2 bên | Rất ít dùng, phát hiện dữ liệu bất thường |
| **CROSS JOIN** | Cartesian product (A x B) | Tạo ma trận, tổ hợp |

### Ví dụ trực quan

**Dữ liệu**:
```
Customers: A, B, C
Orders: A (2 orders), B (1 order)
```

**INNER JOIN**: Chỉ A, B (C không có order)  
**LEFT JOIN**: A, B, C (C có NULL ở cột order)  
**RIGHT JOIN**: A, B (nếu có order không có customer thì hiện)  
**FULL OUTER**: A, B, C + các order mồ côi (nếu có)

---

### Câu 13: Thông tin đơn hàng + khách hàng (INNER JOIN)
**Mục đích**: Kết hợp 2 bảng  
**Kỹ thuật**: INNER JOIN đơn giản

```sql
SELECT 
    o.order_id,
    c.customer_name,
    c.email,
    o.total_amount
FROM orders o
INNER JOIN customers c ON o.customer_id = c.customer_id;
```

**Lưu ý**: Chỉ lấy đơn hàng có `customer_id` tồn tại trong bảng customers.

---

### Câu 14: Tất cả khách hàng + số đơn (LEFT JOIN)
**Mục đích**: Hiển thị cả khách chưa mua  
**Kỹ thuật**: LEFT JOIN + COALESCE

```sql
SELECT 
    c.customer_name,
    COUNT(o.order_id) AS order_count,
    COALESCE(SUM(o.total_amount), 0) AS total_spent
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name;
```

**Giải thích**:
- `LEFT JOIN`: Giữ tất cả khách hàng
- `COUNT(o.order_id)`: Tự động = 0 nếu không có order
- `COALESCE(SUM(...), 0)`: Thay NULL thành 0

---

### Câu 15: Tất cả sản phẩm + SL bán (LEFT JOIN)
**Kỹ thuật**: Tương tự câu 14

---

### Câu 16: Danh mục + số SP (LEFT JOIN)
**Kỹ thuật**: LEFT JOIN categories với products

---

### JOIN nâng cao

**SELF JOIN**: Join bảng với chính nó
```sql
-- Tìm khách hàng cùng thành phố
SELECT c1.customer_name, c2.customer_name, c1.city
FROM customers c1
JOIN customers c2 ON c1.city = c2.city AND c1.customer_id < c2.customer_id;
```

**CROSS JOIN**: Tạo tổ hợp
```sql
-- Tất cả cặp (khách hàng, sản phẩm)
SELECT c.customer_name, p.product_name
FROM customers c
CROSS JOIN products p;
```

---

## PHẦN 5: UNION & INTERSECT

### Các toán tử tập hợp

| Toán tử | Ý nghĩa | Trùng lặp |
|---------|---------|-----------|
| **UNION** | Gộp A và B | Loại bỏ |
| **UNION ALL** | Gộp A và B | Giữ lại |
| **INTERSECT** | Phần giao (A ∩ B) | Loại bỏ |
| **EXCEPT** | Phần khác (A - B) | Loại bỏ |

### Quy tắc sử dụng

1. **Số cột phải bằng nhau**
2. **Kiểu dữ liệu phải tương thích**
3. **Tên cột lấy từ query đầu tiên**
4. **ORDER BY chỉ đặt ở cuối cùng**

---

### Câu 17: Gộp email customers + marketing
**Mục đích**: Tạo danh sách email tổng hợp  
**Kỹ thuật**: UNION vs UNION ALL

**UNION (loại trùng)**:
```sql
SELECT email FROM customers
UNION
SELECT email FROM email_marketing;
```

**UNION ALL (giữ trùng)**:
```sql
SELECT email, 'Customer' AS source FROM customers
UNION ALL
SELECT email, 'Marketing' AS source FROM email_marketing;
```

**Khi nào dùng UNION vs UNION ALL?**
- `UNION`: Khi muốn danh sách unique (không trùng)
- `UNION ALL`: Khi muốn giữ tất cả (nhanh hơn vì không cần loại trùng)

---

### Câu 18: Khách mua cả Electronics và Books
**Mục đích**: Tìm cross-category buyer  
**Kỹ thuật**: INTERSECT

```sql
SELECT customer_id FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
WHERE p.category = 'Electronics'

INTERSECT

SELECT customer_id FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
WHERE p.category = 'Books';
```

**Ứng dụng**: 
- Phân khúc khách hàng
- Gợi ý sản phẩm cross-sell
- Chiến lược bundle

---

### Câu 19: So sánh sản phẩm bán chạy 2 tháng
**Mục đích**: Phân tích xu hướng  
**Kỹ thuật**: UNION + INTERSECT + EXCEPT

**Sản phẩm bán cả 2 tháng (INTERSECT)**:
```sql
(SELECT product_id FROM ... WHERE month = 1)
INTERSECT
(SELECT product_id FROM ... WHERE month = 12)
```

**Sản phẩm mới nổi tháng này (EXCEPT)**:
```sql
(SELECT product_id FROM ... WHERE month = 1)
EXCEPT
(SELECT product_id FROM ... WHERE month = 12)
```

---

### Câu 20: Khách hàng có địa chỉ cả HN và HCM
**Mục đích**: Tìm khách đa khu vực  
**Kỹ thuật**: INTERSECT với customer_addresses

```sql
SELECT customer_id FROM customer_addresses WHERE city = 'Hà Nội'
INTERSECT
SELECT customer_id FROM customer_addresses WHERE city = 'TP.HCM';
```

---

## Best Practices - Thực hành tốt

### 1. Performance (Hiệu suất)

**✅ GOOD**:
```sql
-- Dùng JOIN thay vì subquery khi có thể
SELECT p.*, cat_avg.avg_price
FROM products p
JOIN (SELECT category, AVG(price) avg_price FROM products GROUP BY category) cat_avg
  ON p.category = cat_avg.category;
```

**❌ BAD**:
```sql
-- Correlated subquery chạy mỗi dòng (chậm)
SELECT p.*, (SELECT AVG(price) FROM products p2 WHERE p2.category = p.category)
FROM products p;
```

### 2. Readability (Dễ đọc)

**✅ GOOD**:
```sql
-- Dùng CTE (WITH) để chia nhỏ logic
WITH monthly_sales AS (
    SELECT product_id, SUM(quantity) AS total
    FROM order_items oi
    JOIN orders o ON oi.order_id = o.order_id
    WHERE EXTRACT(MONTH FROM o.order_date) = 1
    GROUP BY product_id
)
SELECT * FROM monthly_sales WHERE total > 10;
```

**❌ BAD**:
```sql
-- Query dài, khó debug
SELECT ... FROM (
    SELECT ... FROM (
        SELECT ... FROM ...
    ) subquery2
) subquery1
```

### 3. NULL Handling

**✅ GOOD**:
```sql
-- Dùng COALESCE để thay NULL
SELECT customer_name, COALESCE(SUM(total_amount), 0) AS total
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id;
```

**❌ BAD**:
```sql
-- Không xử lý NULL, kết quả sai
SELECT customer_name, SUM(total_amount)  -- NULL nếu không có order
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id;
```

### 4. Index (Chỉ mục)

**Tạo index cho**:
- Foreign keys (để JOIN nhanh)
- Cột thường xuất hiện trong WHERE
- Cột thường GROUP BY hoặc ORDER BY

```sql
CREATE INDEX idx_orders_customer_id ON orders(customer_id);
CREATE INDEX idx_orders_order_date ON orders(order_date);
CREATE INDEX idx_products_category ON products(category);
```

### 5. Comments (Chú thích)

**✅ GOOD**:
```sql
-- Tìm khách hàng VIP (chi tiêu > 50M)
-- Sử dụng: Báo cáo marketing hàng tháng
-- Tác giả: Your Name - 2025-01-19
SELECT 
    c.customer_name,
    SUM(o.total_amount) AS total_spent  -- Tổng chi tiêu
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id
HAVING SUM(o.total_amount) > 50000000;
```

---

## Troubleshooting - Xử lý lỗi thường gặp

### 1. Column "..." must appear in GROUP BY

**Lỗi**:
```sql
SELECT customer_id, customer_name, COUNT(*)
FROM customers
GROUP BY customer_id;  -- LỖI! Thiếu customer_name
```

**Sửa**:
```sql
SELECT customer_id, customer_name, COUNT(*)
FROM customers
GROUP BY customer_id, customer_name;  -- ĐÚNG!
```

**Quy tắc**: Tất cả cột trong SELECT (không phải aggregate) phải có trong GROUP BY.

---

### 2. Subquery must return only one column

**Lỗi**:
```sql
SELECT * FROM products
WHERE product_id IN (
    SELECT product_id, category FROM order_items  -- LỖI! 2 cột
);
```

**Sửa**:
```sql
SELECT * FROM products
WHERE product_id IN (
    SELECT product_id FROM order_items  -- ĐÚNG! 1 cột
);
```

---

### 3. Cannot use aggregate in WHERE

**Lỗi**:
```sql
SELECT city, COUNT(*)
FROM customers
WHERE COUNT(*) > 5  -- LỖI! Dùng HAVING
GROUP BY city;
```

**Sửa**:
```sql
SELECT city, COUNT(*)
FROM customers
GROUP BY city
HAVING COUNT(*) > 5;  -- ĐÚNG!
```

---

### 4. ORDER BY in UNION

**Lỗi**:
```sql
SELECT email FROM customers ORDER BY email  -- LỖI!
UNION
SELECT email FROM email_marketing ORDER BY email;  -- LỖI!
```

**Sửa**:
```sql
SELECT email FROM customers
UNION
SELECT email FROM email_marketing
ORDER BY email;  -- ĐÚNG! ORDER BY ở cuối
```

---

## Tài liệu tham khảo

- [PostgreSQL Official Documentation](https://www.postgresql.org/docs/)
- [SQL Performance Explained](https://sql-performance-explained.com/)
- [Use The Index, Luke!](https://use-the-index-luke.com/)

---

## Kết luận

Dự án này cung cấp nền tảng vững chắc về:
- ✅ Tổng hợp dữ liệu (Aggregation)
- ✅ Phân nhóm và lọc (Grouping & Filtering)
- ✅ Truy vấn con (Subqueries)
- ✅ Kết nối bảng (Joins)
- ✅ Tập hợp (Set Operations)

**Khuyến nghị**: 
1. Chạy từng query để hiểu kết quả
2. Thử modify data và xem query thay đổi
3. So sánh các cách tiếp cận khác nhau
4. Đo performance với EXPLAIN ANALYZE
5. Áp dụng vào dự án thực tế
