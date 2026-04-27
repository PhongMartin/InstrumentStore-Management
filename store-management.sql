create database InstrumentStore_Management;
use InstrumentStore_Management;

    /*==============
     |  TẠO BẢNG   |
     ==============*/
-- 1. BẢNG PHÂN LOẠI
CREATE TABLE Categories (
    CategoryID INT PRIMARY KEY IDENTITY(1,1),
    CategoryName NVARCHAR(100) NOT NULL
);

-- 2. BẢNG NHÀ CUNG CẤP
CREATE TABLE Suppliers (
    SupplierID INT PRIMARY KEY IDENTITY(1,1),
    SupplierName NVARCHAR(150) NOT NULL,
    Phone VARCHAR(20),
    Address NVARCHAR(MAX)
);

-- 3. BẢNG SẢN PHẨM 
CREATE TABLE Products (
    ProductID INT PRIMARY KEY IDENTITY(1,1),
    ProductName NVARCHAR(150) NOT NULL,
    CategoryID INT,
    SupplierID INT,
    Brand NVARCHAR(100),         -- Thương hiệu: Yamaha, Roland, Fender...
    Material NVARCHAR(100),      -- Chất liệu: Gỗ Hồng Mộc, Gỗ Thông, Kim loại...
    WarrantyMonths INT DEFAULT 12, -- Bảo hành (tháng)
    Description NVARCHAR(MAX),
    CreatedAt DATETIME DEFAULT GETDATE(),
    CONSTRAINT FK_Product_Category FOREIGN KEY (CategoryID) REFERENCES Categories(CategoryID),
    CONSTRAINT FK_Product_Supplier FOREIGN KEY (SupplierID) REFERENCES Suppliers(SupplierID)
);

-- 4. BẢNG THÔNG SỐ KỸ THUẬT RIÊNG (Dành cho đặc điểm riêng biệt)
-- Mỗi loại nhạc cụ có đặc điểm khác nhau nên ta dùng bảng này để lưu linh hoạt
CREATE TABLE ProductSpecifications (
    SpecID INT PRIMARY KEY IDENTITY(1,1),
    ProductID INT,
    SpecName NVARCHAR(100),  -- Ví dụ: "Số phím", "Số dây", "Kiểu dáng thùng"
    SpecValue NVARCHAR(255), -- Ví dụ: "88 phím", "6 dây", "Dreadnought"
    CONSTRAINT FK_Specs_Product FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
);

-- 5. BẢNG KHO HÀNG
CREATE TABLE Inventory (
    ProductID INT PRIMARY KEY,
    QuantityInStock INT NOT NULL DEFAULT 0,
    MinimumStock INT DEFAULT 2,
    LastUpdated DATETIME DEFAULT GETDATE(),
    CONSTRAINT FK_Inventory_Product FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
);

-- 6. BẢNG KHÁCH HÀNG 
CREATE TABLE Customers (
    CustomerID INT PRIMARY KEY IDENTITY(1,1),
    CustomerName NVARCHAR(150) NOT NULL,
    Phone VARCHAR(20),
    Email VARCHAR(100) UNIQUE
);
-- 7. BẢNG NHÂN VIÊN 
CREATE TABLE Employees (
    EmployeeID INT PRIMARY KEY IDENTITY(1,1),
    FullName NVARCHAR(150) NOT NULL,
    Position NVARCHAR(50),
    Salary DECIMAL(18, 2)
);

-- 7. BẢNG HÓA ĐƠN 
CREATE TABLE Orders (
    id INT PRIMARY KEY IDENTITY(1,1),
    customer_id INT NOT NULL,
    employee_id INT,
    order_date DATETIME DEFAULT GETDATE(),
    total_amount DECIMAL(10,2) DEFAULT 0,
    status NVARCHAR(20) DEFAULT 'pending',
    CONSTRAINT CHK_Status CHECK (status IN ('pending', 'completed', 'cancelled')),
    CONSTRAINT FK_Orders_Customers FOREIGN KEY (customer_id) REFERENCES customers(CustomerID),
    CONSTRAINT FK_Orders_Employees FOREIGN KEY (Employee_id) REFERENCES Employees(EmployeeID)
);

-- 8. BẢNG CHI TIẾT HÓA ĐƠN
CREATE TABLE OrderItems (
    OrderItemID INT PRIMARY KEY IDENTITY(1,1),
    OrderID INT FOREIGN KEY REFERENCES Orders(id) ON DELETE CASCADE,
    ProductID INT FOREIGN KEY REFERENCES Products(ProductID),
    Quantity INT NOT NULL,
    UnitPrice DECIMAL(18, 2) NOT NULL,
    TotalPrice AS (Quantity * UnitPrice) PERSISTED
);

-- 9. Bảng Nhật ký hệ thống (Audit_Log)
CREATE TABLE Audit_Log (
    LogID INT PRIMARY KEY IDENTITY(1,1),
    TableName NVARCHAR(50) NOT NULL,       -- Tên bảng bị tác động (ví dụ: 'Products')
    OperationType NVARCHAR(20) NOT NULL,   -- Loại thao tác: 'INSERT', 'UPDATE', 'DELETE'
    RecordID INT NOT NULL,                 -- ID của dòng dữ liệu bị thay đổi
    OldValues NVARCHAR(MAX),               -- Giá trị cũ (dạng JSON hoặc chuỗi văn bản)
    NewValues NVARCHAR(MAX),               -- Giá trị mới sau khi thay đổi
    ChangedBy NVARCHAR(100),               -- Tên nhân viên hoặc User thực hiện
    ChangedAt DATETIME DEFAULT GETDATE(),  -- Thời điểm thay đổi
    IPAddress VARCHAR(50)                  -- (Tùy chọn) Lưu IP máy thực hiện
);

-----------------------------------------------------------------------------------------
     /*==============
     |  INSERT BẢNG |
     ===============*/

-- 1. BẢNG PHÂN LOẠI 
INSERT INTO Categories (CategoryName) VALUES 
(N'Piano'), (N'Guitar'), (N'Drum'), (N'Violin'), (N'Saxophone'), 
(N'Keyboard'), (N'Ukulele'), (N'Harmonica'), (N'Flute'), (N'Cello'),
(N'Bass Guitar'), (N'Trumpet'), (N'Clarinet'), (N'Organ'), (N'Electric Guitar'),
(N'Acoustic Guitar'), (N'Digital Piano'), (N'Percussion'), (N'Microphone'), (N'Amplifier');

-- 2. BẢNG NHÀ CUNG CẤP 
INSERT INTO Suppliers (SupplierName, Phone, Address) VALUES 
(N'Yamaha Music Vietnam', '0281234567', N'Quận 1, TP.HCM'),
(N'Roland Corp', '0287654321', N'Quận 3, TP.HCM'),
(N'Fender Musical', '0901112223', N'California, USA'),
(N'Svietnam Music', '0988776655', N'Hoàn Kiếm, Hà Nội'),
(N'Viet Thanh Music', '0909998887', N'Bình Thạnh, TP.HCM'),
(N'Kawai Japan', '0123456789', N'Hamamatsu, Japan'),
(N'Casio Vietnam', '0284455667', N'Tân Bình, TP.HCM'),
(N'Gibson Brands', '0555444333', N'Nashville, USA'),
(N'Ibanez Hoshino', '0666777888', N'Nagoya, Japan'),
(N'Taylor Guitars', '0777888999', N'El Cajon, USA'),
(N'Steinway & Sons', '0888999000', N'New York, USA'),
(N'Pearl Drums', '0111222333', N'Chiba, Japan'),
(N'Zildjian', '0222333444', N'Norwell, USA'),
(N'Shure Inc', '0333444555', N'Niles, USA'),
(N'Boss Audio', '0444555666', N'Hamamatsu, Japan'),
(N'D''Addario', '0555666777', N'Farmingdale, USA'),
(N'Martin Guitar', '0666555444', N'Nazareth, USA'),
(N'Korg Inc', '0777666555', N'Tokyo, Japan'),
(N'Marshall Amps', '0888777666', N'Milton Keynes, UK'),
(N'Audio-Technica', '0999888777', N'Machida, Japan');

-- 3. BẢNG SẢN PHẨM 
INSERT INTO Products (ProductName, CategoryID, SupplierID, Brand, Material, WarrantyMonths, Description) VALUES 
(N'Yamaha U3H', 1, 1, 'Yamaha', N'Gỗ Thông', 60, N'Đàn Piano cơ upright nổi tiếng'),
(N'Roland RP-30', 17, 2, 'Roland', N'Nhựa/Gỗ', 12, N'Piano điện dành cho người mới'),
(N'Fender Stratocaster', 15, 3, 'Fender', N'Gỗ Alder', 24, N'Guitar điện huyền thoại'),
(N'Yamaha F310', 16, 1, 'Yamaha', N'Gỗ Spruce', 12, N'Guitar Acoustic giá rẻ'),
(N'Taylor 214ce', 16, 10, 'Taylor', N'Gỗ Rosewood', 36, N'Guitar cao cấp'),
(N'Kawai K300', 1, 6, 'Kawai', N'Gỗ Spruce', 60, N'Piano cơ cao cấp'),
(N'Casio CT-S100', 6, 7, 'Casio', N'Nhựa', 12, N'Organ mini tiện lợi'),
(N'Gibson Les Paul', 15, 8, 'Gibson', N'Gỗ Mahogany', 24, N'Guitar điện Rock classic'),
(N'Pearl Export', 3, 12, 'Pearl', N'Gỗ Poplar', 24, N'Bộ trống chuyên nghiệp'),
(N'Shure SM58', 19, 14, 'Shure', N'Kim loại', 12, N'Micro hát karaoke/biểu diễn'),
(N'Marshall DSL40', 20, 19, 'Marshall', N'Kim loại/Gỗ', 12, N'Amply cho guitar điện'),
(N'Ibanez RG421', 15, 9, 'Ibanez', N'Gỗ Meranti', 12, N'Guitar cho dân chơi Metal'),
(N'Violin Suzuki 220', 4, 4, 'Suzuki', N'Gỗ Phong', 12, N'Violin cho học sinh'),
(N'Korg PA700', 14, 18, 'Korg', N'Nhựa', 12, N'Đàn Organ đi show'),
(N'Martin D-28', 16, 17, 'Martin', N'Gỗ Spruce', 60, N'Huyền thoại Acoustic'),
(N'Trumpet Yamaha YTR-2330', 12, 1, 'Yamaha', N'Đồng', 12, N'Trumpet cho người mới'),
(N'Ukulele Kala KA-15S', 7, 5, 'Kala', N'Gỗ Mahogany', 12, N'Soprano Ukulele'),
(N'Boss Katana 50', 20, 15, 'Boss', N'Nhựa/Gỗ', 12, N'Amply kỹ thuật số'),
(N'Steinway Model B', 1, 11, 'Steinway', N'Gỗ Maple', 120, N'Grand Piano đẳng cấp thế giới'),
(N'Clarinet Buffet Crampon', 13, 5, 'Buffet', N'Gỗ Mun', 12, N'Kèn Clarinet chuyên nghiệp');

-- 4. NHẬP DỮ LIỆU CHO BẢNG ProductSpecifications 
INSERT INTO ProductSpecifications (ProductID, SpecName, SpecValue) VALUES 
(1, N'Loại gỗ', N'Gỗ thông Spruce Nhật Bản'),
(2, N'Kết nối', N'Bluetooth/USB'),
(3, N'Kiểu Pickup', N'Single-coil'),
(4, N'Số dây', N'6 dây'),
(5, N'Dáng đàn', N'Grand Auditorium'),
(6, N'Bộ máy', N'Millennium III'),
(7, N'Số âm sắc', N'122 âm'),
(8, N'Màu sắc', N'Sunburst'),
(9, N'Chất liệu mặt trống', N'Remo Clear'),
(10, N'Tần số đáp ứng', N'50Hz - 15kHz'),
(11, N'Công suất', N'40 Watts'),
(12, N'Cần đàn', N'Gỗ Maple'),
(13, N'Kích cỡ', N'4/4'),
(14, N'Màn hình', N'Cảm ứng màu'),
(15, N'Mặt đàn', N'Gỗ Spruce nguyên khối'),
(16, N'Loại van', N'Piston Monel'),
(17, N'Phụ kiện', N'Túi đựng chính hãng'),
(18, N'Hiệu ứng', N'60 loại Effect'),
(19, N'Trọng lượng', N'480 kg'),
(20, N'Hệ thống phím', N'Boehm system');

-- 5. BẢNG KHO HÀNG 
INSERT INTO Inventory (ProductID, QuantityInStock, MinimumStock)
VALUES
(1, 50, 5, '2026-04-26 16:53:11.453'),
(2, 25, 7, '2026-04-26 16:53:11.453'),
(3, 44, 8, '2026-04-26 16:53:11.453'),
(4, 23, 6, '2026-04-26 16:53:11.453'),
(5, 44, 3, '2026-04-26 16:53:11.453'),
(6, 54, 2, '2026-04-26 16:53:11.453'),
(7, 88, 10, '2026-04-26 16:53:11.453'),
(8, 12, 5, '2026-04-26 16:53:11.453'),
(9, 33, 6, '2026-04-26 16:53:11.453'),
(10, 12, 8, '2026-04-26 16:53:11.453'),
(11, 45, 7, '2026-04-26 16:53:11.453'),
(12, 32, 6, '2026-04-26 16:53:11.453'),
(13, 11, 9, '2026-04-26 16:53:11.453'),
(14, 52, 3, '2026-04-26 16:53:11.453'),
(15, 24, 1, '2026-04-26 16:53:11.453'),
(16, 32, 10, '2026-04-26 16:53:11.453'),
(17, 11, 3, '2026-04-26 16:53:11.453'),
(18, 11, 5, '2026-04-26 16:53:11.453'),
(19, 12, 4, '2026-04-26 16:53:11.453'),
(20, 10, 8, '2026-04-26 16:53:11.453');

-- 6. BẢNG KHÁCH HÀNG 
INSERT INTO Customers (CustomerName, Phone, Email) VALUES 
(N'Nguyễn Văn A', '0912345678', 'a@gmail.com'), (N'Trần Thị B', '0923456789', 'b@gmail.com'),
(N'Lê Văn C', '0934567890', 'c@gmail.com'), (N'Phạm Thị D', '0945678901', 'd@gmail.com'),
(N'Hoàng Văn E', '0956789012', 'e@gmail.com'), (N'Đỗ Thị F', '0967890123', 'f@gmail.com'),
(N'Bùi Văn G', '0978901234', 'g@gmail.com'), (N'Võ Thị H', '0989012345', 'h@gmail.com'),
(N'Đặng Văn I', '0990123456', 'i@gmail.com'), (N'Ngô Thị K', '0901234567', 'k@gmail.com'),
(N'Trương Văn L', '0911223344', 'l@gmail.com'), (N'Phan Thị M', '0922334455', 'm@gmail.com'),
(N'Lý Văn N', '0933445566', 'n@gmail.com'), (N'Dương Thị O', '0944556677', 'o@gmail.com'),
(N'Hồ Văn P', '0955667788', 'p@gmail.com'), (N'Mai Thị Q', '0966778899', 'q@gmail.com'),
(N'Trịnh Văn R', '0977889900', 'r@gmail.com'), (N'Cao Thị S', '0988990011', 's@gmail.com'),
(N'Hà Văn T', '0999001122', 't@gmail.com'), (N'Lương Thị U', '0900112233', 'u@gmail.com');

-- 7. BẢNG NHÂN VIÊN (20 bản ghi)
INSERT INTO Employees (FullName, Position, Salary) VALUES 
(N'Quản Lý A', N'Manager', 20000000), (N'Bán Hàng B', N'Sales', 8000000),
(N'Kỹ Thuật C', N'Technician', 10000000), (N'Kế Toán D', N'Accountant', 12000000),
(N'Bảo Vệ E', N'Security', 6000000), (N'Bán Hàng F', N'Sales', 8500000),
(N'Bán Hàng G', N'Sales', 8200000), (N'Kỹ Thuật H', N'Technician', 10500000),
(N'Marketing I', N'Marketing', 13000000), (N'Quản Kho K', N'Warehouse', 9000000),
(N'Bán Hàng L', N'Sales', 8000000), (N'Bán Hàng M', N'Sales', 8100000),
(N'Kỹ Thuật N', N'Technician', 10000000), (N'Tư Vấn O', N'Consultant', 9000000),
(N'Bán Hàng P', N'Sales', 8300000), (N'Bán Hàng Q', N'Sales', 8400000),
(N'Lao Công R', N'Cleaner', 5000000), (N'Giao Hàng S', N'Shipper', 7000000),
(N'Kỹ Thuật T', N'Technician', 11000000), (N'Phó Quản Lý U', N'Vice Manager', 15000000);

-- 7. BẢNG HÓA ĐƠN 
INSERT INTO Orders (customer_id, employee_id, total_amount, status) VALUES 
(1, 2, 50000000, 'pending'), (2, 2, 2500000, 'pending'),
(3, 6, 12000000, 'pending'), (4, 7, 3000000, 'pending'),
(5, 11, 45000000, 'completed'), (6, 2, 80000000, 'completed'),
(7, 6, 1500000, 'cancelled'), (8, 7, 20000000, 'completed'),
(9, 12, 5000000, 'pending'), (10, 15, 10000000, 'completed'),
(11, 2, 7000000, 'completed'), (12, 6, 18000000, 'pending'),
(13, 7, 4000000, 'completed'), (14, 11, 22000000, 'completed'),
(15, 15, 65000000, 'completed'), (16, 2, 1200000, 'pending'),
(17, 6, 900000, 'completed'), (18, 7, 3500000, 'pending'),
(19, 12, 500000000, 'completed'), (20, 15, 15000000, 'pending');

-- 8. BẢNG CHI TIẾT HÓA ĐƠN 
INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice) VALUES 
(20, 1, 1, 50000000), (26, 4, 1, 2500000), (33, 14, 1, 12000000),
(20, 18, 1, 3000000), (25, 5, 1, 45000000), (34, 6, 1, 80000000),
(21, 10, 1, 1500000), (28, 11, 2, 10000000), (39, 12, 1, 5000000),
(22, 13, 2, 5000000), (29, 17, 5, 1400000), (32, 16, 1, 18000000),
(23, 7, 2, 2000000), (24, 9, 1, 22000000), (35, 15, 1, 65000000),
(24, 19, 1, 1200000), (23, 10, 1, 900000), (38, 18, 1, 3500000),
(25, 19, 1, 500000000), (22, 20, 1, 15000000), (30, 6, 1, 82000000),
(21, 2, 2, 1500000),   (24, 5, 1, 45000000), (23, 10, 3, 1500000), 
(24, 1, 1, 50000000),  (25, 7, 2, 2000000),  (36, 12, 1, 5000000),
(27, 3, 1, 25000000),  (28, 15, 1, 65000000), (39, 18, 2, 3500000),
(30, 4, 1, 2500000),  (22, 20, 1, 15000000), (31, 6, 1, 80000000),
(39, 8, 1, 35000000), (21, 14, 1, 12000000), (33, 19, 1, 500000000),
(34, 11, 2, 10000000), (22, 13, 1, 5000000), (32, 17, 4, 1400000),
(33, 9, 1, 22000000),  (21, 2, 1, 1200000),  (21, 5, 1, 45000000),
(22, 1, 1, 50000000),  (23, 18, 1, 3500000), (24, 7, 3, 2000000),
(25, 6, 1, 80000000),  (26, 10, 2, 1500000), (27, 11, 1, 10000000),
(28, 12, 1, 5000000),  (29, 13, 2, 5000000), (30, 17, 5, 1400000),
(31, 16, 1, 18000000), (32, 7, 2, 2000000),  (33, 9, 1, 22000000),
(34, 15, 1, 65000000), (35, 19, 1, 1200000),  (36, 10, 1, 900000),
(37, 18, 1, 3500000),  (38, 19, 1, 500000000), (39, 20, 1, 15000000),
(20, 1, 1, 55000000),  (31, 4, 2, 2600000),   (32, 8, 1, 36000000),
(23, 11, 1, 11000000),  (34, 15, 1, 68000000), (35, 18, 3, 3400000),
(26, 3, 1, 27000000),   (27, 20, 1, 15500000), (28, 14, 1, 12500000),
(29, 7, 5, 2100000);
---------------------------------------------------------------------------------------------------
    /*======================
     |  CÁC CÂU TRUY VẤN   |
     ======================*/

    -- Truy vấn đơn giản: 5 câu
    -- Câu 1: Liệt kê danh sách tất cả các sản phẩm thuộc thương hiệu 'Yamaha' có thời gian
    -- bảo hành từ 24 tháng trở lên để hỗ trợ nhân viên tư vấn cho khách hàng.(PHONG)
select *
from Products
where Brand = 'Yamaha' and WarrantyMonths >= 24

    -- Truy vấn với Aggregate Functions: 7 câu
    -- Câu 1: Tính giá tiền trung bình của tất cả các sản phẩm hiện có trong cửa hàng để phục vụ báo cáo phân khúc giá.(PHONG)
SELECT AVG(UnitPrice) AS AverageProductPrice
FROM OrderItems;
    -- Câu 2: Thống kê tổng số lượng hàng còn tồn kho theo từng danh mục sản phẩm (Category).(PHONG)
SELECT 
    C.CategoryName, 
    SUM(I.QuantityInStock) AS TotalInventory,
    COUNT(P.ProductID) AS NumberOfProducts
FROM Categories C
JOIN Products P ON C.CategoryID = P.CategoryID
JOIN Inventory I ON P.ProductID = I.ProductID
GROUP BY C.CategoryName;
    -- Câu 3: Tìm xem mỗi nhân viên đã xử lý bao nhiêu đơn hàng và tổng doanh thu họ dự định mang về 
    -- là bao nhiêu, bao gồm cả những nhân viên chưa bán được đơn nào.(PHONG)
SELECT 
    E.FullName,
    E.Position,
    COUNT(O.id) AS SOLUONG,
    ISNULL(SUM(O.total_amount), 0) AS TONGDOANHTHU
FROM Employees AS E
LEFT JOIN Orders AS O ON E.EmployeeID = O.employee_id
GROUP BY E.FullName, E.Position
    
    -- Truy vấn với mệnh đề having: 5 câu 
    -- Câu 4: Tìm các danh mục sản phẩm (Category) có tổng doanh thu từ các đơn hàng đã "hoàn thành" 
    -- (status = 'completed') đạt trên 100.000.000 VNĐ, đồng thời trung bình giá trị 
    -- mỗi món hàng bán ra trong danh mục đó phải lớn hơn 5.000.000 VNĐ.(PHONG)
SELECT 
    C.CategoryName, 
    SUM(OI.TotalPrice) AS TONGDOANHTHU, 
    AVG(OI.UnitPrice) AS GIATRUNGBINH
FROM Categories C
JOIN Products P ON C.CategoryID = P.CategoryID
JOIN OrderItems OI ON P.ProductID = OI.ProductID
JOIN Orders O ON OI.OrderID = O.id
WHERE O.status = 'completed'
GROUP BY C.CategoryName
HAVING SUM(OI.TotalPrice) > 100000000 
   AND AVG(OI.UnitPrice) > 5000000;

   -- Truy vấn lớn nhất, nhỏ nhất: 4 câu
   -- Câu 3: Tìm thông tin chi tiết của nhân viên (Tên, Chức vụ) đã thực hiện đơn hàng 
   -- có giá trị lớn nhất trong hệ thống để vinh danh "Nhân viên xuất sắc của tháng".(PHONG)
SELECT 
    E.FullName AS N'Nhân viên xuất sắc',
    E.Position AS N'Chức vụ',
    O.id,
    FORMAT(O.total_amount, 'N0') + ' VND' AS N'Giá trị đơn hàng MAX'
FROM Employees E
JOIN Orders O ON E.EmployeeID = O.employee_id
WHERE O.total_amount = (SELECT MAX(total_amount) FROM Orders);

    -- Truy vấn Không/chưa có: (Not In và left/right join): 5 câu
    -- Câu 1:Tìm danh sách các khách hàng tiềm năng đã đăng ký thông tin trong hệ thống nhưng chưa thực hiện bất kỳ đơn hàng 
    -- nào trong năm 2026, hoặc tất cả các đơn hàng họ đặt đều đã bị hủy (cancelled). (PHONG)
SELECT C.*
FROM Customers AS C
LEFT JOIN Orders AS O ON C.CustomerID = O.customer_id 
    AND YEAR(O.order_date) = 2026 
WHERE O.id IS NULL 
   OR C.CustomerID NOT IN (
       SELECT customer_id 
       FROM Orders 
       WHERE status IN ('completed', 'pending') 
   );
   -- Truy vấn Hợp/Giao/Trừ: 3 câu 
   -- Câu 1: Tìm danh sách các mã sản phẩm (ProductID) vừa xuất hiện trong danh mục sản phẩm cao cấp (giá > 20 triệu) 
   -- Và phải có tên trong danh sách các sản phẩm đang có số lượng tồn kho dưới mức tối thiểu 
   -- (cần nhập hàng gấp), nhưng LOẠI TRỪ đi những sản phẩm thuộc thương hiệu 'Casio'. (PHONG)

SELECT ProductID 
FROM OrderItems 
WHERE UnitPrice > 20000000

INTERSECT 

SELECT ProductID 
FROM Inventory 
WHERE QuantityInStock < MinimumStock

EXCEPT 

SELECT ProductID 
FROM Products 
WHERE Brand = 'Casio'

    -- Truy vấn Update, Delete:  7 câu 
    -- Câu 1: Do chính sách mới, cửa hàng quyết định tăng thời hạn bảo hành thêm 12 tháng 
    -- cho tất cả các sản phẩm thuộc thương hiệu 'Steinway & Sons' để khẳng định chất lượng cao cấp. (PHONG)
UPDATE Products
SET WarrantyMonths = WarrantyMonths + 12
WHERE Brand = 'Steinway & Sons';
    -- Câu 2: Tự động cập nhật tổng giá trị đơn hàng 
    -- (total_amount) trong bảng Orders dựa trên tổng thành tiền thực tế từ bảng OrderItems.
UPDATE Orders
SET total_amount = (
    SELECT SUM(OI.TotalPrice)
    FROM OrderItems OI
    WHERE OI.OrderID = Orders.id
)
WHERE EXISTS (
    SELECT 1 
    FROM OrderItems OI 
    WHERE OI.OrderID = Orders.id
);
    -- Truy vấn sử dụng phép Chia: 4 câu 
    -- Câu 1: Tìm danh sách những khách hàng (Họ tên, Email) đã mua tất cả các sản phẩm thuộc 
    -- thương hiệu 'Yamaha' mà cửa hàng đang kinh doanh.
SELECT 
    C.CustomerName AS [Khách hàng VIP], 
    C.Email
FROM Customers C
WHERE NOT EXISTS (
    SELECT P.ProductID 
    FROM Products P 
    WHERE P.Brand = 'Yamaha'
    
    EXCEPT

    SELECT OI.ProductID 
    FROM OrderItems OI
    JOIN Orders O ON OI.OrderID = O.id
    WHERE O.customer_id = C.CustomerID
);
---------------------------------------------------------------------------------------------------
    /*========================
     |  CÁC THỦ TỤC LƯU TRỮ  |
     ========================*/
    -- Câu 1 : Tạo thủ tục sp_GetCustomerTotalSpending 
    -- để tính tổng số tiền một khách hàng đã mua tại cửa hàng. (PHONG)
CREATE PROC sp_GetCustomerTotalSpending
    @MaKH INT
AS 
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Customers WHERE @MaKH = CustomerID)
    BEGIN
        PRINT N'Thông báo: khách hàng không tồn tại'
        RETURN;
    END
    SELECT ISNULL(SUM(total_amount), 0) AS TotalSpending
    FROM Orders
    WHERE customer_id = @MaKH AND status = 'Completed'
END

EXEC sp_GetCustomerTotalSpending 5;

     /*===================
     |  CÁC THỦ TỤC HÀM  |
     ====================*/
     -- Câu 1: Tạo hàm fn_CalculateCustomerDiscount để trả về tỷ lệ phần trăm giảm giá cho một khách hàng dựa trên tổng chi tiêu tích lũy của họ trong hệ thống
    -- Logic nghiệp vụ:
    -- Chi tiêu > 500 triệu: Giảm 15% (Khách Kim Cương).
    -- Chi tiêu > 100 triệu: Giảm 10% (Khách Vàng).
    -- Chi tiêu > 50 triệu: Giảm 5% (Khách Bạc).
    -- Còn lại: 0%. 
CREATE FUNCTION fn_CalculateCustomerDiscount (@CusID INT)
RETURNS NVARCHAR(50)
AS BEGIN
    DECLARE @TotalSpending DECIMAL(18,2);
    DECLARE @DisCount NVARCHAR(50);
    SELECT  @TotalSpending = ISNULL(SUM(total_amount), 0)
    FROM Orders
    WHERE customer_id = @CusID AND status = 'Completed'

    SET @DisCount = 
        CASE
            WHEN @TotalSpending > 500000000 THEN N'15% (DIAMOND)'
            WHEN @TotalSpending > 100000000 THEN N'10% (GOLD)'
            WHEN @TotalSpending > 50000000 THEN N'5% (SILVER)'
            ELSE N'STANDARD'
        END;
    
    RETURN @DisCount;
END

SELECT 
    CustomerID, 
    CustomerName, 
    dbo.fn_CalculateCustomerDiscount(CustomerID) AS [Mức Ưu Đãi Hiện Tại]
FROM Customers;

    /*============
     |  TRIGGER  |
     ============*/
    -- Câu 1: Tạo một Trigger có tên trg_Sync_Inventory_By_Status trên bảng OrderItems.
    -- Nhiệm vụ: Ngay sau khi một chi tiết đơn hàng được thêm vào (INSERT/UPDATE), 
    -- Trigger sẽ tự động trừ số lượng sản phẩm tương ứng trong bảng Inventory. 
    -- Nếu số lượng tồn kho không đủ, Trigger sẽ ngăn chặn hành động thêm mới và báo lỗi.
IF EXISTS(SELECT 1 FROM sys.objects where name = 'trg_Sync_Inventory_By_Status') 
BEGIN
    DROP TRIGGER trg_Sync_Inventory_By_Status
END
GO
CREATE TRIGGER trg_Sync_Inventory_By_Status_Bulk
ON Orders
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    -- 1. TRƯỜNG HỢP: PENDING -> COMPLETED (TRỪ KHO THEO TỔNG)
    IF EXISTS (SELECT 1 FROM inserted i JOIN deleted d ON i.id = d.id 
               WHERE d.status = 'pending' AND i.status = 'completed')
    BEGIN
        -- Kiểm tra tồn kho dựa trên TỔNG số lượng của từng mặt hàng trong các đơn hàng vừa update
        IF EXISTS (
            SELECT 1
            FROM (
                SELECT oi.ProductID, SUM(oi.Quantity) AS TotalQty
                FROM OrderItems oi
                JOIN inserted i ON oi.OrderID = i.id
                JOIN deleted d ON i.id = d.id
                WHERE d.status = 'pending' AND i.status = 'completed'
                GROUP BY oi.ProductID
            ) AS AggregatedItems
            JOIN Inventory inv ON AggregatedItems.ProductID = inv.ProductID
            WHERE inv.QuantityInStock < AggregatedItems.TotalQty
        )
        BEGIN
            RAISERROR (N'Lỗi: Một hoặc nhiều mặt hàng không đủ tồn kho để hoàn tất!', 16, 1);
            ROLLBACK TRANSACTION;
            RETURN;
        END

        -- Cập nhật trừ kho hàng loạt theo tổng (SUM)
        UPDATE inv
        SET inv.QuantityInStock = inv.QuantityInStock - AggregatedItems.TotalQty,
            inv.LastUpdated = GETDATE()
        FROM Inventory inv
        JOIN (
            SELECT oi.ProductID, SUM(oi.Quantity) AS TotalQty
            FROM OrderItems oi
            JOIN inserted i ON oi.OrderID = i.id
            JOIN deleted d ON i.id = d.id
            WHERE d.status = 'pending' AND i.status = 'completed'
            GROUP BY oi.ProductID
        ) AS AggregatedItems ON inv.ProductID = AggregatedItems.ProductID;
    END

    -- 2. TRƯỜNG HỢP: COMPLETED -> CANCELLED (CỘNG LẠI KHO THEO TỔNG)
    IF EXISTS (SELECT 1 FROM inserted i JOIN deleted d ON i.id = d.id 
               WHERE d.status = 'completed' AND i.status = 'cancelled')
    BEGIN
        UPDATE inv
        SET inv.QuantityInStock = inv.QuantityInStock + AggregatedItems.TotalQty,
            inv.LastUpdated = GETDATE()
        FROM Inventory inv
        JOIN (
            SELECT oi.ProductID, SUM(oi.Quantity) AS TotalQty
            FROM OrderItems oi
            JOIN inserted i ON oi.OrderID = i.id
            JOIN deleted d ON i.id = d.id
            WHERE d.status = 'completed' AND i.status = 'cancelled'
            GROUP BY oi.ProductID
        ) AS AggregatedItems ON inv.ProductID = AggregatedItems.ProductID;
    END
END;
GO
select * from OrderItems
where OrderID = 23

update Orders
set status = 'completed'
where id = 23

select * from Inventory


    -- Câu 2: Sau khi cập nhật kho, nếu sản phẩm nào có QuantityInStock nhỏ hơn hoặc bằng MinimumStock, 
    -- hệ thống sẽ đưa ra lời nhắc để nhân viên biết và lên kế hoạch nhập hàng. (PHONG)
IF EXISTS (SELECT 1 FROM SYS.objects WHERE NAME = 'tr_Warning_Low_Stock')
BEGIN
    DROP TRIGGER tr_Warning_Low_Stock
END
GO
CREATE TRIGGER tr_Warning_Low_Stock ON Inventory
AFTER UPDATE
AS BEGIN
    DECLARE @ProductName NVARCHAR(150);
    DECLARE @CurrentStock int;
    DECLARE @MinimunStock int;

    IF EXISTS (
        SELECT 1
        FROM inserted AS I
        WHERE QuantityInStock <= MinimumStock
    )
    BEGIN
        PRINT '---------------------------------------------------------';
        PRINT N'⚠️  CẢNH BÁO TỒN KHO THẤP (LOW STOCK WARNING) ⚠️';

        SELECT 
            @ProductName = P.ProductName,
            @CurrentStock = i.QuantityInStock,
            @MinimunStock = i.MinimumStock
        FROM inserted AS i
        join Products AS P ON I.ProductID = P.ProductID
        WHERE I.QuantityInStock <= I.MinimumStock

        PRINT N'Sản phẩm: ' + @ProductName;
        PRINT N'Trạng thái: Hiện còn ' + CAST(@CurrentStock AS VARCHAR) + N' món (Mức tối thiểu: ' + CAST(@MinimunStock AS VARCHAR) + ')';
        PRINT N'👉 Vui lòng liên hệ nhà cung cấp để nhập thêm hàng!';
        PRINT '---------------------------------------------------------';
    END
END
UPDATE OrderItems
SET Quantity = 13
WHERE ProductID = 1

    -- Câu 3: Tự động cập nhật tổng tiền (total_amount) của bảng Orders mỗi khi có 
    -- bất kỳ sự thay đổi nào (Thêm/Sửa/Xóa) ở bảng chi tiết (OrderItems). (PHONG)
IF EXISTS (SELECT 1 FROM SYS.objects WHERE NAME = 'tr_Update_Order_Total_Amount')
BEGIN
    DROP TRIGGER tr_Update_Order_Total_Amount
END
GO
CREATE TRIGGER tr_Update_Order_Total_Amount
ON OrderItems
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    UPDATE Orders
    SET total_amount = ISNULL((
        SELECT SUM(Quantity * UnitPrice)
        FROM OrderItems
        WHERE OrderItems.OrderID = Orders.id
    ), 0)
    WHERE id IN (
        SELECT OrderID FROM inserted
        UNION
        SELECT OrderID FROM deleted
    );
END;
GO

    -- Câu 5: Từ bảng AuditLog tạo Trigger trên bảng Customers. Khi có bất kỳ ai cập nhật thông tin khách hàng, hệ thống sẽ tự động 
    -- lưu lại dữ liệu cũ và dữ liệu mới vào bảng nhật ký dưới dạng chuỗi (hoặc JSON). (PHONG)
IF EXISTS (SELECT 1 FROM SYS.objects WHERE NAME = 'tr_Customers_Audit_Update')
BEGIN
    DROP TRIGGER tr_Customers_Audit_Update
END
GO
CREATE TRIGGER tr_Customers_Audit_Update ON Customers
AFTER UPDATE 
AS BEGIN 
    INSERT INTO Audit_Log (TableName, OperationType, RecordID, OldValues, NewValues, ChangedBy)
    SELECT 
        'Customers', 
        'UPDATE', 
        i.CustomerID,
        (SELECT d.CustomerName, d.Email, d.Phone FOR JSON PATH, WITHOUT_ARRAY_WRAPPER), -- Dữ liệu CŨ
        (SELECT i.CustomerName, i.Email, i.Phone FOR JSON PATH, WITHOUT_ARRAY_WRAPPER), -- Dữ liệu MỚI
        SUSER_SNAME() -- Lấy tên người dùng hệ thống đang thực hiện lệnh
    FROM inserted i
    JOIN deleted d ON i.CustomerID = d.CustomerID;
END;

UPDATE Customers 
SET Phone = '0999888777' 
WHERE CustomerID = 1;

SELECT * FROM Audit_Log;

IF EXISTS (SELECT 1 FROM SYS.objects WHERE NAME = 'tr_Products_Audit_Update')
BEGIN
    DROP TRIGGER tr_Products_Audit_Update
END
GO
CREATE TRIGGER tr_Products_Audit_Update ON Products
AFTER UPDATE 
AS BEGIN 
    SET NOCOUNT ON;
    INSERT INTO Audit_Log (TableName, OperationType, RecordID, OldValues, NewValues, ChangedBy)
    SELECT 
        'Products', 
        'UPDATE', 
        i.ProductID,
        (SELECT d.ProductName, d.Brand  FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
        (SELECT i.ProductName, i.Brand FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
        SUSER_SNAME()
    FROM inserted i
    JOIN deleted d ON i.ProductID = d.ProductID
    -- Chỉ log khi có sự thay đổi thực sự ở các cột quan trọng
    WHERE i.ProductName <> d.ProductName 
END;

IF EXISTS (SELECT 1 FROM SYS.objects WHERE NAME = 'tr_Employees_Audit_Update')
BEGIN
    DROP TRIGGER tr_Employees_Audit_Update
END
GO
CREATE TRIGGER tr_Employees_Audit_Update ON Employees
AFTER UPDATE 
AS BEGIN 
    SET NOCOUNT ON;
    INSERT INTO Audit_Log (TableName, OperationType, RecordID, OldValues, NewValues, ChangedBy)
    SELECT 
        'Employees', 
        'UPDATE', 
        i.EmployeeID,
        (SELECT d.FullName, d.Position, d.Salary FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
        (SELECT i.FullName, i.Position, i.Salary FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
        SUSER_SNAME()
    FROM inserted i
    JOIN deleted d ON i.EmployeeID = d.EmployeeID;
END;

IF EXISTS (SELECT 1 FROM SYS.objects WHERE NAME = 'tr_Inventory_Audit_Update')
BEGIN
    DROP TRIGGER tr_Inventory_Audit_Update
END
GO

CREATE TRIGGER tr_Inventory_Audit_Update ON Inventory
AFTER UPDATE 
AS 
BEGIN 
    SET NOCOUNT ON;

    INSERT INTO Audit_Log (TableName, OperationType, RecordID, OldValues, NewValues, ChangedBy)
    SELECT 
        'Inventory', 
        'UPDATE', 
        i.ProductID,
        -- Lưu lại số lượng cũ và mức tồn tối thiểu cũ
        (SELECT d.QuantityInStock, d.MinimumStock FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
        -- Lưu lại số lượng mới và mức tồn tối thiểu mới
        (SELECT i.QuantityInStock, i.MinimumStock FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
        SUSER_SNAME()
    FROM inserted i
    JOIN deleted d ON i.ProductID = d.ProductID
    -- Chỉ ghi log khi có sự thay đổi thực sự về số lượng hoặc định mức
    WHERE i.QuantityInStock <> d.QuantityInStock 
       OR i.MinimumStock <> d.MinimumStock;
END;
GO

IF EXISTS (SELECT 1 FROM SYS.objects WHERE NAME = 'tr_Customers_Audit_Delete')
BEGIN
    DROP TRIGGER tr_Customers_Audit_Delete
END
GO
CREATE TRIGGER tr_Customers_Audit_Delete ON Customers
AFTER DELETE 
AS BEGIN 
    SET NOCOUNT ON;
    INSERT INTO Audit_Log (TableName, OperationType, RecordID, OldValues, NewValues, ChangedBy)
    SELECT 
        'Customers', 
        'DELETE', 
        d.CustomerID,
        (SELECT d.CustomerName, d.Email, d.Phone FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
        NULL, -- Không có dữ liệu mới do đã bị xóa
        SUSER_SNAME()
    FROM deleted d;
END;
------------------------------------------------------------------------------------------------
    /*========================
     |  PHÂN CẤP NGƯỜI DÙNG  |
     =======================*/
    -- Câu 1: Tạo Login cho Admin phân cấp toàn quyền sử dụng (PHONG)
CREATE LOGIN Admin_Store WITH PASSWORD = 'Admin123456'
USE InstrumentStore_Management;
CREATE USER Admin_User FOR LOGIN Admin_Store;
ALTER ROLE db_owner ADD MEMBER Admin_User;
    
    -- Câu 2: Tạo login cho quản lý kho (PHONG)
CREATE LOGIN Warehouse_Staff WITH PASSWORD = 'WarehousePassword@123';
USE InstrumentStore_Management;
CREATE USER Warehouse_User FOR LOGIN Warehouse_Staff;
GRANT SELECT, UPDATE ON Inventory TO Warehouse_User;
GRANT SELECT ON Products TO Warehouse_User;
GRANT SELECT ON Categories TO Warehouse_User;
DENY SELECT ON Customers TO Warehouse_User;
DENY SELECT ON Orders TO Warehouse_User;
DENY SELECT ON Employees TO Warehouse_User;
REVOKE SELECT ON Suppliers FROM Warehouse_User;








SELECT USER_NAME() AS [User_Hien_Tai], SUSER_SNAME() AS [Login_He_Thong];

EXECUTE AS USER = 'Admin_User';
update Inventory
set QuantityInStock = 114
where ProductID = 12
select * from Audit_Log
REVERT;
go

select * from Audit_Log
