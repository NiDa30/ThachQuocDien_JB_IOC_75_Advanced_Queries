# 📚 PostgreSQL Advanced Queries Assignment
## Bài tập tổng hợp - Truy vấn Nâng cao

[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-316192?style=for-the-badge&logo=postgresql&logoColor=white)](https://www.postgresql.org/)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

> Dự án thực hành toàn diện về các truy vấn nâng cao trong PostgreSQL, bao gồm ALIAS, Aggregate Functions, GROUP BY, HAVING, Subqueries, JOINs, UNION và INTERSECT.

---

## 📋 Mục lục

- [Tổng quan](#-tổng-quan)
- [Cấu trúc Database](#-cấu-trúc-database)
- [Cấu trúc Project](#-cấu-trúc-project)
- [Cài đặt](#-cài-đặt)
- [Sử dụng](#-sử-dụng)
- [Nội dung bài tập](#-nội-dung-bài-tập)
- [Tài liệu](#-tài-liệu)
- [Đánh giá](#-đánh-giá)
- [Tác giả](#-tác-giả)

---

## 🎯 Tổng quan

Dự án này xây dựng một hệ thống quản lý bán hàng điện tử hoàn chỉnh với PostgreSQL, tập trung vào:

- ✅ **20 truy vấn nâng cao** giải quyết các bài toán thực tế
- ✅ **Nhiều cách tiếp cận** cho cùng một vấn đề
- ✅ **Comments chi tiết** bằng tiếng Việt
- ✅ **Dữ liệu mẫu realistic** sẵn sàng sử dụng
- ✅ **Best practices** về performance và readability

### Kỹ năng đạt được

```
📊 Data Aggregation      ⭐⭐⭐⭐⭐
🔗 Table Joins           ⭐⭐⭐⭐⭐
🎯 Subquery Mastery      ⭐⭐⭐⭐⭐
📈 Set Operations        ⭐⭐⭐⭐⭐
🚀 Query Optimization    ⭐⭐⭐⭐⭐
```

---

## 🗄️ Cấu trúc Database

### ERD (Entity Relationship Diagram)

```
┌─────────────┐         ┌──────────────┐         ┌─────────────┐
│  CUSTOMERS  │────────<│    ORDERS    │>────────│ ORDER_ITEMS │
└─────────────┘         └──────────────┘         └─────────────┘
      │                                                   │
      │                                                   │
      │                                                   ▼
      │                                           ┌─────────────┐
      │                                           │  PRODUCTS   │
      │                                           └─────────────┘
      │                                                   │
      │                                                   │
      ▼                                                   ▼
┌──────────────────┐                            ┌─────────────┐
│ CUSTOMER_ADDRESS │                            │ CATEGORIES  │
└──────────────────┘                            └─────────────┘
```

### Bảng dữ liệu

| Bảng | Mô tả | Số cột | Records mẫu |
|------|-------|--------|-------------|
| **customers** | Thông tin khách hàng | 5 | 15 |
| **products** | Danh mục sản phẩm | 5 | 25 |
| **orders** | Đơn hàng | 5 | 30 |
| **order_items** | Chi tiết đơn hàng | 5 | 50+ |
| **categories** | Danh mục sản phẩm | 3 | 5 |
| **email_marketing** | Email marketing | 2 | 8 |
| **customer_addresses** | Địa chỉ khách hàng | 4 | 7 |

### Schema Details

#### 1. customers
```sql
customer_id      SERIAL PRIMARY KEY
customer_name    VARCHAR(100) NOT NULL
email            VARCHAR(100) UNIQUE NOT NULL
city             VARCHAR(50)
join_date        DATE NOT NULL DEFAULT CURRENT_DATE
```

#### 2. products
```sql
product_id       SERIAL PRIMARY KEY
product_name     VARCHAR(200) NOT NULL
category         VARCHAR(50) NOT NULL
price            DECIMAL(10,2) NOT NULL CHECK (price >= 0)
stock_quantity   INTEGER NOT NULL DEFAULT 0
```

#### 3. orders
```sql
order_id         SERIAL PRIMARY KEY
customer_id      INTEGER NOT NULL REFERENCES customers(customer_id)
order_date       DATE NOT NULL DEFAULT CURRENT_DATE
total_amount     DECIMAL(10,2) NOT NULL
status           VARCHAR(20) NOT NULL DEFAULT 'pending'
```

#### 4. order_items
```sql
item_id          SERIAL PRIMARY KEY
order_id         INTEGER NOT NULL REFERENCES orders(order_id)
product_id       INTEGER NOT NULL REFERENCES products(product_id)
quantity         INTEGER NOT NULL CHECK (quantity > 0)
unit_price       DECIMAL(10,2) NOT NULL
```

---

## 📁 Cấu trúc Project

```
Advanced_Queries_Assignment/
│
├── 📂 sql/                           # Thư mục chứa SQL files
│   ├── sample_data.sql               # ⭐ Schema + dữ liệu mẫu (chạy đầu tiên)
│   ├── 01_alias_aggregate.sql        # Phần 1: ALIAS & Aggregate (4 câu)
│   ├── 02_group_by_having.sql        # Phần 2: GROUP BY & HAVING (4 câu)
│   ├── 03_subqueries.sql             # Phần 3: Subqueries (4 câu)
│   ├── 04_joins.sql                  # Phần 4: JOINs (4 câu)
│   └── 05_union_intersect.sql        # Phần 5: UNION & INTERSECT (4 câu)
│
├── 📂 docs/                          # Thư mục documentation
│   └── query_explanations.md         # 📖 Giải thích chi tiết từng câu
│
└── README.md                         # 📄 File này
```

---

## 🚀 Cài đặt

### Yêu cầu hệ thống

- ✅ PostgreSQL 12+ 
- ✅ pgAdmin 4 hoặc psql CLI
- ✅ Kiến thức SQL cơ bản

### Bước 1: Cài đặt PostgreSQL

#### Windows
```bash
# Download từ: https://www.postgresql.org/download/windows/
# Hoặc dùng chocolatey:
choco install postgresql
```

#### macOS
```bash
brew install postgresql@15
brew services start postgresql@15
```

#### Linux (Ubuntu/Debian)
```bash
sudo apt update
sudo apt install postgresql postgresql-contrib
sudo systemctl start postgresql
```

### Bước 2: Tạo Database

```bash
# Mở psql
psql -U postgres

# Tạo database
CREATE DATABASE ecommerce_db;

# Kết nối vào database
\c ecommerce_db
```

### Bước 3: Import dữ liệu

```bash
# Cách 1: Dùng psql
psql -U postgres -d ecommerce_db -f sql/sample_data.sql

# Cách 2: Dùng pgAdmin
# 1. Kết nối vào database
# 2. Tools > Query Tool
# 3. Open File > chọn sample_data.sql
# 4. Execute (F5)
```

### Bước 4: Kiểm tra

```sql
-- Kiểm tra các bảng đã tạo
\dt

-- Kiểm tra số lượng records
SELECT 'customers' AS table_name, COUNT(*) FROM customers
UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'orders', COUNT(*) FROM orders;
```

**Kết quả mong đợi**:
```
 table_name | count 
------------+-------
 customers  |    15
 products   |    25
 orders     |    30
```

---

## 💻 Sử dụng

### Chạy từng phần

```bash
# Phần 1: ALIAS & Aggregate Functions
psql -U postgres -d ecommerce_db -f sql/01_alias_aggregate.sql

# Phần 2: GROUP BY & HAVING
psql -U postgres -d ecommerce_db -f sql/02_group_by_having.sql

# Phần 3: Subqueries
psql -U postgres -d ecommerce_db -f sql/03_subqueries.sql

# Phần 4: JOINs
psql -U postgres -d ecommerce_db -f sql/04_joins.sql

# Phần 5: UNION & INTERSECT
psql -U postgres -d ecommerce_db -f sql/05_union_intersect.sql
```

### Chạy trong pgAdmin

1. **Open Query Tool**: `Tools > Query Tool` (hoặc `Alt + Shift + Q`)
2. **Open File**: `File > Open` > chọn file SQL
3. **Execute**: Nhấn `F5` hoặc nút ▶️
4. **View Results**: Xem kết quả ở tab `Data Output`

### Tips sử dụng

```sql
-- 💡 Chạy từng query riêng lẻ
-- Bôi đen query muốn chạy, nhấn F5

-- 💡 Xem execution plan
EXPLAIN ANALYZE
SELECT ...;

-- 💡 Xuất kết quả ra CSV
\copy (SELECT ...) TO 'output.csv' CSV HEADER;

-- 💡 Format output đẹp hơn
\x  -- Bật expanded display
\pset border 2  -- Table borders
```

---

## 📝 Nội dung bài tập

### Phần 1: ALIAS & Aggregate Functions (2 điểm)

| # | Câu hỏi | Kỹ thuật chính | Độ khó |
|---|---------|----------------|--------|
| 1 | Liệt kê sản phẩm với ALIAS tiếng Việt | `AS` | ⭐ |
| 2 | Đếm khách hàng theo thành phố | `COUNT`, `GROUP BY` | ⭐⭐ |
| 3 | Giá max/min/avg theo danh mục | `MAX`, `MIN`, `AVG` | ⭐⭐ |
| 4 | Đếm đơn hàng theo trạng thái | `COUNT`, subquery % | ⭐⭐⭐ |

**Kết quả mẫu (Câu 2)**:
```
┌─────────────┬──────────────────────┐
│ Thành phố   │ Số lượng khách hàng  │
├─────────────┼──────────────────────┤
│ Hà Nội      │                    6 │
│ TP.HCM      │                    5 │
│ Đà Nẵng     │                    2 │
│ Cần Thơ     │                    1 │
│ Hải Phòng   │                    1 │
└─────────────┴──────────────────────┘
```

---

### Phần 2: GROUP BY & HAVING (2 điểm)

| # | Câu hỏi | Kỹ thuật chính | Độ khó |
|---|---------|----------------|--------|
| 5 | Khách hàng có >= 3 đơn hàng | `HAVING COUNT(...)` | ⭐⭐ |
| 6 | Danh mục có tồn kho > 100 | `HAVING SUM(...)` | ⭐⭐ |
| 7 | Thành phố có >= 5 khách hàng | `GROUP BY`, `HAVING` | ⭐⭐ |
| 8 | Sản phẩm bán > 50 đơn vị | `JOIN`, `HAVING` | ⭐⭐⭐ |

**Khái niệm quan trọng**:
```sql
-- ❌ SAI: WHERE không dùng được với aggregate
WHERE COUNT(*) > 5

-- ✅ ĐÚNG: Dùng HAVING
HAVING COUNT(*) > 5
```

---

### Phần 3: Subqueries (2 điểm)

| # | Câu hỏi | Kỹ thuật chính | Độ khó |
|---|---------|----------------|--------|
| 9 | Khách hàng chi tiêu cao nhất | Scalar subquery, `MAX` | ⭐⭐⭐ |
| 10 | Sản phẩm chưa bán | `NOT IN`, `NOT EXISTS` | ⭐⭐⭐ |
| 11 | Đơn hàng đầu tiên tháng này | `MIN`, date functions | ⭐⭐⭐ |
| 12 | Sản phẩm giá > TB danh mục | Correlated subquery | ⭐⭐⭐⭐ |

**3 cách giải quyết (Câu 10)**:
```sql
-- Cách 1: NOT IN (đơn giản)
WHERE product_id NOT IN (SELECT product_id FROM order_items)

-- Cách 2: NOT EXISTS (nhanh nhất)
WHERE NOT EXISTS (SELECT 1 FROM order_items WHERE ...)

-- Cách 3: LEFT JOIN (trực quan)
LEFT JOIN order_items ... WHERE order_items.id IS NULL
```

---

### Phần 4: JOINs (2 điểm)

| # | Câu hỏi | Kỹ thuật chính | Độ khó |
|---|---------|----------------|--------|
| 13 | Đơn hàng + tên KH | `INNER JOIN` | ⭐⭐ |
| 14 | Tất cả KH + số đơn | `LEFT JOIN` | ⭐⭐⭐ |
| 15 | Tất cả SP + SL bán | `LEFT JOIN`, `COALESCE` | ⭐⭐⭐ |
| 16 | Danh mục + số SP | `LEFT JOIN` | ⭐⭐ |

**Ví dụ trực quan**:
```
┌──────────┐      INNER JOIN       ┌──────────┐
│    A     │◄─────────────────────►│    B     │
│  1,2,3   │   Chỉ lấy: 2,3       │  2,3,4   │
└──────────┘                        └──────────┘

┌──────────┐      LEFT JOIN        ┌──────────┐
│    A     │◄─────────────────────►│    B     │
│  1,2,3   │   Lấy: 1,2,3         │  2,3,4   │
└──────────┘   (1 có NULL ở B)     └──────────┘
```

---

### Phần 5: UNION & INTERSECT (2 điểm)

| # | Câu hỏi | Kỹ thuật chính | Độ khó |
|---|---------|----------------|--------|
| 17 | Gộp email từ 2 nguồn | `UNION`, `UNION ALL` | ⭐⭐ |
| 18 | KH mua cả Electronics & Books | `INTERSECT` | ⭐⭐⭐ |
| 19 | SP bán chạy 2 tháng | `UNION`, `INTERSECT`, `EXCEPT` | ⭐⭐⭐⭐ |
| 20 | KH có địa chỉ HN & HCM | `INTERSECT` | ⭐⭐⭐ |

**Diagram Set Operations**:
```
A = {1,2,3,4}    B = {3,4,5,6}

UNION:       {1,2,3,4,5,6}       ← Gộp (không trùng)
UNION ALL:   {1,2,3,4,3,4,5,6}   ← Gộp (giữ trùng)
INTERSECT:   {3,4}               ← Phần giao
EXCEPT:      {1,2}               ← A - B
```

---

## 📖 Tài liệu

### Trong dự án

- 📄 **[query_explanations.md](docs/query_explanations.md)**: Giải thích chi tiết từng câu, best practices, troubleshooting
- 💾 **[sample_data.sql](sql/sample_data.sql)**: Schema + dữ liệu mẫu với comments

### Tài liệu ngoài

- 🔗 [PostgreSQL Official Docs](https://www.postgresql.org/docs/)
- 🔗 [SQL Performance Explained](https://sql-performance-explained.com/)
- 🔗 [PostgreSQL Tutorial](https://www.postgresqltutorial.com/)
- 🔗 [Use The Index, Luke!](https://use-the-index-luke.com/)

### Video tutorials (recommended)

- 📺 [PostgreSQL Full Course - freeCodeCamp](https://www.youtube.com/watch?v=qw--VYLpxG4)
- 📺 [Advanced SQL - Mode Analytics](https://mode.com/sql-tutorial/intro-to-advanced-sql/)

---

## 📊 Đánh giá

### Tiêu chí chấm điểm (10 điểm)

| Tiêu chí | Mô tả | Điểm |
|----------|-------|------|
| **ALIAS & Aggregate** | Sử dụng đúng ALIAS và hàm tổng hợp | 2.0 |
| **GROUP BY & HAVING** | Phân nhóm và lọc nhóm chính xác | 2.0 |
| **Subqueries** | Truy vấn con đúng logic và hiệu quả | 2.0 |
| **JOINs** | Sử dụng đúng loại JOIN | 2.0 |
| **UNION/INTERSECT** | Gộp và so sánh tập kết quả | 2.0 |

### Rubric chi tiết

#### ⭐ Excellent (9-10 điểm)
- ✅ Tất cả queries chạy đúng
- ✅ Code clean, có comments
- ✅ Sử dụng nhiều cách tiếp cận
- ✅ Tối ưu performance
- ✅ Bonus queries sáng tạo

#### ⭐ Good (7-8 điểm)
- ✅ 90% queries chạy đúng
- ✅ Code khá clean
- ✅ Comments cơ bản
- ⚠️ Performance chưa tối ưu

#### ⭐ Average (5-6 điểm)
- ✅ 70-80% queries chạy
- ⚠️ Code chưa clean
- ⚠️ Comments thiếu
- ❌ Chưa tối ưu

#### ⭐ Below Average (<5 điểm)
- ❌ <70% queries chạy
- ❌ Code không clean
- ❌ Không có comments

---

## 🎓 Hướng dẫn nộp bài

### 1. Chuẩn bị

```bash
# Clone hoặc download project
git clone https://github.com/yourusername/Advanced_Queries_Assignment.git

# Hoặc tạo mới
mkdir Advanced_Queries_Assignment
cd Advanced_Queries_Assignment
```

### 2. Hoàn thành bài tập

- ✅ Chạy thử tất cả queries
- ✅ Kiểm tra kết quả
- ✅ Thêm comments
- ✅ Test với dữ liệu khác nhau

### 3. Kiểm tra chất lượng

```bash
# Kiểm tra syntax
psql -U postgres -d ecommerce_db --set=ON_ERROR_STOP=1 -f sql/01_alias_aggregate.sql

# Test performance
EXPLAIN ANALYZE <your_query>;
```

### 4. Nộp bài

```bash
# Tạo archive
zip -r ThachQuocDien_Advanced_Queries.zip Advanced_Queries_Assignment/

# Hoặc
tar -czf ThachQuocDien_Advanced_Queries.tar.gz Advanced_Queries_Assignment/
```

**Nội dung file nộp**:
- ✅ Tất cả SQL files
- ✅ Documentation
- ✅ README.md
- ⚠️ KHÔNG nộp .git/, .DS_Store, etc.

---

## 🛠️ Troubleshooting

### Lỗi "relation ... does not exist"

```bash
# Giải pháp: Chạy lại sample_data.sql
psql -U postgres -d ecommerce_db -f sql/sample_data.sql
```

### Lỗi "column must appear in GROUP BY"

```sql
-- ❌ SAI
SELECT customer_id, customer_name, COUNT(*)
FROM customers
GROUP BY customer_id;  -- Thiếu customer_name!

-- ✅ ĐÚNG
SELECT customer_id, customer_name, COUNT(*)
FROM customers
GROUP BY customer_id, customer_name;
```

### Query chạy quá chậm

```sql
-- Kiểm tra execution plan
EXPLAIN ANALYZE <your_query>;

-- Tạo indexes
CREATE INDEX idx_orders_customer_id ON orders(customer_id);
CREATE INDEX idx_products_category ON products(category);
```

### Kết quả NULL không mong muốn

```sql
-- Dùng COALESCE để thay NULL
SELECT 
    customer_name,
    COALESCE(SUM(total_amount), 0) AS total  -- 0 thay vì NULL
FROM customers
LEFT JOIN orders ON ...
GROUP BY customer_name;
```

---

## 🤝 Contributing

Contributions, issues và feature requests are welcome!

### Cách đóng góp

1. Fork the project
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

### Ideas for contribution

- 💡 Thêm test cases
- 💡 Tối ưu queries
- 💡 Thêm visualization (charts)
- 💡 Thêm stored procedures
- 💡 Tạo API backend

---

## 📬 Contact & Support

### Author
- **Name**: Thach Quoc Dien
- **Email**: [your.email@example.com](mailto:your.email@example.com)
- **GitHub**: [@ThachQuocDien](https://github.com/ThachQuocDien)

### Support
- 🐛 **Bug reports**: [GitHub Issues](https://github.com/yourusername/Advanced_Queries_Assignment/issues)
- 💬 **Discussions**: [GitHub Discussions](https://github.com/yourusername/Advanced_Queries_Assignment/discussions)
- 📧 **Email**: your.email@example.com

---

## 📜 License

This project is licensed under the **MIT License** - see the [LICENSE](LICENSE) file for details.

```
MIT License

Copyright (c) 2025 Thach Quoc Dien

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files...
```

---

## 🙏 Acknowledgments

- **PostgreSQL Team** - For the amazing database system
- **Rikkei Education** - For the assignment guidelines
- **Stack Overflow Community** - For countless helps
- **You** - For learning and improving! 🚀

---

## 🎯 Next Steps

Sau khi hoàn thành assignment này, bạn có thể:

1. **📚 Học thêm**:
   - Window Functions (ROW_NUMBER, RANK, etc.)
   - CTEs (Common Table Expressions)
   - Recursive Queries
   - Full-Text Search
   - JSON/JSONB operations

2. **🚀 Thực hành**:
   - Xây dựng dashboard với Metabase/Superset
   - Tạo REST API với Node.js/Express
   - Performance tuning với EXPLAIN
   - Replication & Backup strategies

3. **💼 Dự án thực tế**:
   - E-commerce platform
   - Analytics dashboard
   - Inventory management system
   - CRM system

---

## 📈 Project Stats

```
📦 Total SQL Files:     6
📝 Total Queries:       20 (main) + 30+ (bonus)
💾 Database Size:       ~2 MB (with sample data)
📚 Lines of Code:       ~2500
⏱️ Estimated Time:      8-12 hours
🎓 Difficulty Level:    Intermediate
```

---

<div align="center">

### ⭐ Star this repository if you found it helpful!

**Made with ❤️ and ☕ by ThachQuocDien**

[Back to top ⬆️](#-postgresql-advanced-queries-assignment)

</div>
