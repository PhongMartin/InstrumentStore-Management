create database InstrumentStore_Management;
use InstrumentStore_Management;

/*==============================================================
 |  THIẾT LẬP TOÀN BỘ CƠ SỞ DỮ LIỆU CỬA HÀNG NHẠC CỤ           |
 ==============================================================*/
-- 1. BẢNG PHÂN LOẠI
CREATE TABLE Brands (
    BrandID INT PRIMARY KEY IDENTITY(1,1),
    BrandName NVARCHAR(150) NOT NULL,
    Country NVARCHAR(100),
    Description NVARCHAR(MAX),
    Status NVARCHAR(20) DEFAULT 'Active' CHECK (Status IN ('Active', 'Inactive', 'Archived'))
);

-- 2. Bảng Loại nhạc cụ (InstrumentTypes)
CREATE TABLE InstrumentTypes (
    TypeID INT PRIMARY KEY IDENTITY(1,1),
    TypeName NVARCHAR(100) NOT NULL,
    Description NVARCHAR(MAX),
    Status NVARCHAR(20) DEFAULT 'Active' CHECK (Status IN ('Active', 'Inactive', 'Archived'))
);

-- 3. Bảng Danh mục (Categories)
CREATE TABLE Categories (
    CategoryID INT PRIMARY KEY IDENTITY(1,1),
    CategoryName NVARCHAR(100) NOT NULL,
    Description NVARCHAR(MAX),
    Status NVARCHAR(20) DEFAULT 'Active' CHECK (Status IN ('Active', 'Inactive', 'Archived'))
);

-- 4. Bảng Nhà cung cấp (Suppliers)
CREATE TABLE Suppliers (
    SupplierID INT PRIMARY KEY IDENTITY(1,1),
    SupplierName NVARCHAR(150) NOT NULL,
    ContactPerson NVARCHAR(100),
    Email VARCHAR(100),
    Phone VARCHAR(20),
    Address NVARCHAR(MAX),
    TaxCode VARCHAR(50),
    Status NVARCHAR(20) DEFAULT 'Active' CHECK (Status IN ('Active', 'Inactive', 'Suspended'))
);

-- 5. Bảng Nhân viên (Employees)
CREATE TABLE Employees (
    EmployeeID INT PRIMARY KEY IDENTITY(1,1),
    FullName NVARCHAR(150) NOT NULL,
    Position NVARCHAR(50),
    Salary DECIMAL(18, 2),
    Phone VARCHAR(20),
    Email VARCHAR(100),
    Address NVARCHAR(MAX),
    HireDate DATE,
    Username VARCHAR(50) UNIQUE,
    Password VARCHAR(255),
    Status NVARCHAR(20) DEFAULT 'Active' CHECK (Status IN (N'Active', N'Resigned', N'On Leave', N'Probation', N'Inactive'))
);

-- 6. Bảng Kho hàng (Warehouses)
CREATE TABLE Warehouses (
    WarehouseID INT PRIMARY KEY IDENTITY(1,1),
    WarehouseName NVARCHAR(150) NOT NULL,
    Address NVARCHAR(MAX),
    ManagerID INT,
    Status NVARCHAR(20) DEFAULT 'Active' CHECK (Status IN ('Active', 'Closed', 'Maintenance')),
    CONSTRAINT FK_Warehouse_Employee FOREIGN KEY (ManagerID) REFERENCES Employees(EmployeeID)
);

-- 7. Bảng Sản phẩm (Products)
CREATE TABLE Products (
    ProductID INT PRIMARY KEY IDENTITY(1,1),
    SKU VARCHAR(50) UNIQUE,
    ProductName NVARCHAR(150) NOT NULL,
    Model NVARCHAR(100),
    CategoryID INT,
    SupplierID INT,
    BrandID INT,
    Origin NVARCHAR(100),
    Color NVARCHAR(50),
    PurchasePrice DECIMAL(18,2),
    SalePrice DECIMAL(18,2),
    ImageURL NVARCHAR(MAX),
    WarrantyMonths INT DEFAULT 12,
    Description NVARCHAR(MAX),
    Status NVARCHAR(20) DEFAULT 'Available' CHECK (Status IN ('Available', 'Out of Stock', 'Discontinued')),
    CreatedAt DATETIME DEFAULT GETDATE(),
    CONSTRAINT FK_Product_Category FOREIGN KEY (CategoryID) REFERENCES Categories(CategoryID),
    CONSTRAINT FK_Product_Supplier FOREIGN KEY (SupplierID) REFERENCES Suppliers(SupplierID),
    CONSTRAINT FK_Product_Brand FOREIGN KEY (BrandID) REFERENCES Brands(BrandID)
);

-- 8. Bảng Khách hàng (Customers)
CREATE TABLE Customers (
    CustomerID INT PRIMARY KEY IDENTITY(1,1),
    CustomerName NVARCHAR(150) NOT NULL,
    Gender NVARCHAR(10),
    DateOfBirth DATE,
    Phone VARCHAR(20),
    Email VARCHAR(100),
    Address NVARCHAR(MAX),
    CustomerType NVARCHAR(50), -- VIP, Thân thiết, Mới
    LoyaltyPoints INT DEFAULT 0,
    CreatedAt DATETIME DEFAULT GETDATE()
);

-- 9. Bảng Khuyến mãi (Promotions)
CREATE TABLE Promotions (
    PromotionID INT PRIMARY KEY IDENTITY(1,1),
    PromotionName NVARCHAR(255),
    DiscountType NVARCHAR(50),
    DiscountValue DECIMAL(18,2),
    StartDate DATETIME,
    EndDate DATETIME,
    Status NVARCHAR(20) DEFAULT 'pending' CHECK (Status IN ('pending', 'completed', 'cancelled'))
);

-- 10. Bảng Hóa đơn bán hàng (Orders)
CREATE TABLE Orders (
    OrderID INT PRIMARY KEY IDENTITY(1,1),
    CustomerID INT,
    EmployeeID INT,
    OrderDate DATETIME DEFAULT GETDATE(),
    PaymentMethod NVARCHAR(50), -- Cash, Card, Transfer
    TotalAmount DECIMAL(18,2) DEFAULT 0,
    DiscountAmount DECIMAL(18,2) DEFAULT 0,
    VAT DECIMAL(5,2) DEFAULT 10,
    Note NVARCHAR(MAX),
    Status NVARCHAR(20) DEFAULT 'pending' CHECK (Status IN ('pending', 'completed', 'cancelled')),
    CreatedAt DATETIME DEFAULT GETDATE(),
    CONSTRAINT FK_Orders_Customer FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID),
    CONSTRAINT FK_Orders_Employee FOREIGN KEY (EmployeeID) REFERENCES Employees(EmployeeID)
);

-- 11. Chi tiết hóa đơn (OrderItems)
CREATE TABLE OrderItems (
    OrderItemID INT PRIMARY KEY IDENTITY(1,1),
    OrderID INT,
    ProductID INT,
    Quantity INT NOT NULL,
    UnitPrice DECIMAL(18,2) NOT NULL,
    Discount DECIMAL(18,2) DEFAULT 0,
    WarrantyMonths INT,
    Note NVARCHAR(MAX),
    CONSTRAINT FK_OI_Order FOREIGN KEY (OrderID) REFERENCES Orders(OrderID),
    CONSTRAINT FK_OI_Product FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
);

-- 12. Đơn nhập hàng (PurchaseOrders)
CREATE TABLE PurchaseOrders (
    PurchaseOrderID INT PRIMARY KEY IDENTITY(1,1),
    SupplierID INT,
    EmployeeID INT,
    OrderDate DATETIME DEFAULT GETDATE(),
    TotalAmount DECIMAL(18,2),
    Status NVARCHAR(20) DEFAULT 'pending' CHECK (Status IN ('pending', 'completed', 'cancelled')),
    Note NVARCHAR(MAX),
    CONSTRAINT FK_PO_Supplier FOREIGN KEY (SupplierID) REFERENCES Suppliers(SupplierID),
    CONSTRAINT FK_PO_Employee FOREIGN KEY (EmployeeID) REFERENCES Employees(EmployeeID)
);

-- 13. Chi tiết đơn nhập hàng (PurchaseOrderItems)
CREATE TABLE PurchaseOrderItems (
    PurchaseOrderItemID INT PRIMARY KEY IDENTITY(1,1),
    PurchaseOrderID INT,
    ProductID INT,
    Quantity INT,
    UnitPrice DECIMAL(18,2),
    TotalPrice AS (Quantity * UnitPrice) PERSISTED,
    CONSTRAINT FK_POI_Order FOREIGN KEY (PurchaseOrderID) REFERENCES PurchaseOrders(PurchaseOrderID),
    CONSTRAINT FK_POI_Product FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
);

-- 14. Bảng Tồn kho chi tiết (InventoryDetails)
CREATE TABLE InventoryDetails (
    WarehouseID INT,
    ProductID INT,
    QuantityInStock INT DEFAULT 0,
    MinimumStock INT DEFAULT 2,
    Location NVARCHAR(100), -- Vị trí trong kho (Kệ A1, Tầng 2...)
    LastImportDate DATETIME,
    LastExportDate DATETIME,
    LastUpdated DATETIME DEFAULT GETDATE(),
    PRIMARY KEY (WarehouseID, ProductID),
    CONSTRAINT FK_ID_Warehouse FOREIGN KEY (WarehouseID) REFERENCES Warehouses(WarehouseID),
    CONSTRAINT FK_ID_Product FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
);

-- 15. Thẻ bảo hành (WarrantyCards)
CREATE TABLE WarrantyCards (
    WarrantyID INT PRIMARY KEY IDENTITY(1,1),
    OrderItemID INT,
    CustomerID INT,
    StartDate DATE,
    EndDate DATE,
    Status NVARCHAR(20) DEFAULT 'pending' CHECK (Status IN ('pending', 'completed', 'cancelled')),
    Note NVARCHAR(MAX),
    CONSTRAINT FK_WC_Item FOREIGN KEY (OrderItemID) REFERENCES OrderItems(OrderItemID),
    CONSTRAINT FK_WC_Customer FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
);

-- 16. Thông số kỹ thuật (ProductSpecifications)
CREATE TABLE ProductSpecifications (
    SpecID INT PRIMARY KEY IDENTITY(1,1),
    ProductID INT,
    SpecName NVARCHAR(100),
    SpecValue NVARCHAR(255),
    Unit NVARCHAR(50),
    DisplayOrder INT,
    Note NVARCHAR(MAX),
    CONSTRAINT FK_PS_Product FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
);

-- 17. Hình ảnh sản phẩm (ProductImages)
CREATE TABLE ProductImages (
    ImageID INT PRIMARY KEY IDENTITY(1,1),
    ProductID INT,
    ImageURL NVARCHAR(MAX),
    Caption NVARCHAR(255),
    DisplayOrder INT,
    CONSTRAINT FK_PI_Product FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
);

-- 18. Nhật ký hệ thống (Audit_Log)
CREATE TABLE Audit_Log (
    LogID INT PRIMARY KEY IDENTITY(1,1),
    ModuleName NVARCHAR(100),
    TableName NVARCHAR(50),
    OperationType NVARCHAR(20), -- INSERT, UPDATE, DELETE
    RecordID INT,
    OldValues NVARCHAR(MAX),
    NewValues NVARCHAR(MAX),
    ActionStatus NVARCHAR(20) CHECK (ActionStatus IN ('Success', 'Failed', 'Pending', 'Warning', 'Information')),
    ChangedBy NVARCHAR(100),
    ChangedAt DATETIME DEFAULT GETDATE(),
    Note NVARCHAR(MAX),
    IPAddress VARCHAR(50)
);

-----------------------------------------------------------------------------------------
     /*==============
     |  INSERT BẢNG |
     ===============*/

-- 1. Thêm Loại nhạc cụ 
INSERT INTO InstrumentTypes (TypeName, Description, Status) VALUES
(N'Piano Cơ', N'Acoustic Piano chuyên nghiệp', 'Active'), (N'Piano Điện', N'Digital Piano hiện đại', 'Active'),
(N'Guitar Acoustic', N'Guitar thùng', 'Active'), (N'Guitar Điện', N'Guitar sử dụng pickup', 'Active'),
(N'Trống Bộ', N'Dàn trống Jazz', 'Active'), (N'Trống Điện', N'Electronic Drums', 'Active'),
(N'Violin', N'Đàn vĩ cầm', 'Active'), (N'Saxophone', N'Kèn Saxophone', 'Active'),
(N'Ukulele', N'Đàn Guitar nhỏ', 'Active'), (N'Organ', N'Keyboard phổ thông', 'Active'),
(N'Cello', N'Đàn trung vĩ cầm trong dàn nhạc giao hưởng', 'Active'),
(N'Double Bass', N'Đàn đại vĩ cầm âm thanh trầm cực thấp', 'Active'),
(N'Trumpet', N'Kèn đồng âm cao mạnh mẽ', 'Active'),
(N'Trombone', N'Kèn đồng có cần kéo điều chỉnh âm độ', 'Active'),
(N'Clarinet', N'Kèn gỗ đơn lưỡi gà', 'Active'),
(N'Flute', N'Sáo Tây (Sáo ngang kim loại)', 'Active'),
(N'Harmonica', N'Kèn khẩu cầm nhỏ gọn', 'Active'),
(N'Cajon', N'Trống hộp gỗ chơi bằng tay', 'Active'),
(N'Bongos/Congas', N'Bộ trống gõ tay phong cách Latin', 'Active'),
(N'Đàn Tranh', N'Nhạc cụ dân tộc Việt Nam 16-19 dây', 'Active'),
(N'Đàn Bầu', N'Nhạc cụ dân tộc độc huyền cầm', 'Active'),
(N'Harpsichord', N'Đàn phím cổ tiền thân của Piano', 'Archived'),
(N'Mandolin', N'Nhạc cụ dây chi họ Guitar cổ điển', 'Inactive'),
(N'Accordion', N'Đàn phong cầm sử dụng hộp gió', 'Inactive'),
(N'Lute', N'Đàn luýt cổ điển thời kỳ Phục hưng', 'Archived');

-- 2. Them bang thuong hieu
INSERT INTO Brands (BrandName, Country, Description, Status) VALUES
('Yamaha', 'Japan', N'Thương hiệu nhạc cụ đa năng số 1 thế giới', 'Active'),
('Roland', 'Japan', N'Dẫn đầu công nghệ Piano điện và Trống điện', 'Active'),
('Fender', 'USA', N'Biểu tượng Guitar điện và Amply toàn cầu', 'Active'),
('Gibson', 'USA', N'Nổi tiếng với dòng Les Paul và Guitar cao cấp', 'Active'),
('Taylor', 'USA', N'Thương hiệu Guitar Acoustic hiện đại bậc nhất', 'Active'),
('Martin', 'USA', N'Hãng Guitar Acoustic lâu đời nhất thế giới', 'Active'),
('Kawai', 'Japan', N'Chuyên Piano cơ và Piano điện cao cấp', 'Active'),
('Casio', 'Japan', N'Nhạc cụ điện tử phổ thông cho người mới', 'Active'),
('Ibanez', 'Japan', N'Thương hiệu Guitar cho rock và metal', 'Active'),
('Korg', 'Japan', N'Chuyên Synthesizer và đàn Organ biểu diễn', 'Active'),
('Pearl', 'Japan', N'Hãng sản xuất bộ trống Jazz chuyên nghiệp', 'Active'),
('Marshall', 'UK', N'Huyền thoại Amply và loa cho Guitar điện', 'Active'),
('Boss', 'Japan', N'Phơ đàn (Pedal) và hiệu ứng âm thanh', 'Active'),
('Cordoba', 'Spain', N'Đàn Guitar Classic phong cách Tây Ban Nha', 'Active'),
('Stradivarius', 'Italy', N'Dòng Violin cổ điển quý hiếm', 'Archived'),
('Selmer', 'France', N'Kèn Saxophone đẳng cấp quốc tế', 'Active'), 
('Tama', 'Japan', N'Phân khúc trống Jazz cao cấp', 'Inactive'),
('Zildjian', 'USA', N'Nhà sản xuất lá Cymbal hàng đầu', 'Active'),
('Steinway & Sons', 'Germany', N'Đỉnh cao của Piano cổ điển', 'Inactive'),
('Suzuki', 'Japan', N'Nhạc cụ giáo dục: Harmonica, Violin', 'Archived'); 

-- 3. Thêm bảng loại sản phẩm 
INSERT INTO Categories (CategoryName, Description, Status) VALUES
(N'Piano Acoustic', N'Các dòng Piano cơ: Upright và Grand', 'Active'),
(N'Piano Digital', N'Piano điện tử cho học tập và biểu diễn', 'Active'),
(N'Guitar Acoustic', N'Đàn Guitar thùng dây sắt và dây nilon', 'Active'),
(N'Guitar Electric', N'Đàn Guitar điện và phụ kiện đi kèm', 'Active'),
(N'Trống Jazz', N'Bộ trống cơ tiêu chuẩn cho phòng tập', 'Active'),
(N'Trống Điện Tử', N'Bộ trống điện nhỏ gọn, kết nối âm thanh', 'Active'),
(N'Đàn Organ', N'Bàn phím điện tử đa năng (Keyboard)', 'Active'),
(N'Kèn Saxophone', N'Các loại kèn đồng Alto, Tenor, Soprano', 'Active'),
(N'Đàn Violin', N'Vĩ cầm đủ các kích cỡ cho trẻ em và người lớn', 'Active'),
(N'Nhạc cụ Dân tộc', N'Đàn Bầu, Đàn Tranh, Sáo Trúc Việt Nam', 'Active'),
(N'Ampli & Loa', N'Thiết bị khuếch đại âm thanh nhạc cụ', 'Active'),
(N'Pedal & Effects', N'Cục phơ và bộ xử lý tín hiệu âm thanh', 'Active'),
(N'Dây Đàn', N'Phụ kiện dây thay thế cho Guitar, Bass, Violin', 'Active'),
(N'Phụ kiện Trống', N'Dùi trống, mặt trống, lá Cymbal lẻ', 'Active'),
(N'Thiết bị Thu âm', N'Soundcard, Micro thu âm chuyên nghiệp', 'Active'),
(N'Nhạc cụ Cũ (2nd)', N'Hàng đã qua sử dụng thanh lý giá rẻ', 'Inactive'), 
(N'Sách & Giáo trình', N'Tài liệu hướng dẫn tự học nhạc cụ', 'Active'),
(N'Đàn Ukulele', N'Dòng guitar nhỏ 4 dây vui nhộn', 'Active'),
(N'Dòng Limited', N'Các phiên bản giới hạn không còn sản xuất', 'Archived'), 
(N'Dịch vụ Bảo trì', N'Gói vệ sinh và lên dây đàn tại nhà', 'Inactive');


-- 4. Thêm bảng nhà cung cấp
INSERT INTO Suppliers (SupplierName, ContactPerson, Email, Phone, Address, TaxCode, Status) VALUES
(N'Yamaha Music Vietnam', N'Tanaka Masao', 'info@yamaha.com.vn', '02838123123', N'Tòa nhà Pax Sky, Quận 1, TP.HCM', '0312345678', 'Active'),
(N'Công ty Việt Thương Music', N'Nguyễn Hữu Minh', 'sales@vietthuong.vn', '18006715', N'386 CMT8, Quận 3, TP.HCM', '0304556677', 'Active'),
(N'Nhạc cụ Tiến Đạt', N'Thân Phương Thúy', 'contact@tiendat.vn', '0904123789', N'71 Đường Cầu Giấy, Hà Nội', '0105664422', 'Active'),
(N'Swee Lee Vietnam', N'Ms. Sarah Lim', 'support@sweelee.com.vn', '0283912345', N'Lầu 3, SC VivoCity, Quận 7, TP.HCM', '0315667788', 'Active'),
(N'Phan Ba Audio', N'Phan Bá Thắng', 'thang.pb@phanba.vn', '0908123456', N'12 Ngô Gia Tự, Long Biên, Hà Nội', '0101234567', 'Active'),
(N'Nhà phân phối Ba Đờn', N'Nguyễn Văn Đờn', 'badon@guitar.vn', '0918123789', N'100 Vườn Lài, Tân Phú, TP.HCM', '0309887766', 'Active'),
(N'Sol.G Acoustic', N'Lê Minh Tuấn', 'tuan.le@solg.vn', '0242213110', N'337 Nguyễn Khang, Cầu Giấy, Hà Nội', '0107788990', 'Active'),
(N'Hào Nam Music', N'Trần Hào Nam', 'haonam@nhaccu.com', '0933445566', N'12 Hào Nam, Đống Đa, Hà Nội', '0102233445', 'Inactive'), -- 30% group
(N'Âm Nhạc ACE', N'Lý Minh Tùng', 'tung.ly@ace.vn', '0283930212', N'107 Đinh Tiên Hoàng, Quận 1, TP.HCM', '0308877554', 'Active'),
(N'Goodwill Instruments', N'David Chen', 'export@goodwill.tw', '+8862212345', N'Taipei Industrial Park, Taiwan', '886554433', 'Active'),
(N'Gold Music', N'Phạm Trung Kiên', 'kien.gold@goldmusic.vn', '0918557799', N'223 Tân Kỳ Tân Quý, Tân Phú, TP.HCM', '0314433221', 'Active'),
(N'Phong Vân Music', N'Trương Phong Vân', 'phongvan@nhaccu.vn', '0981223456', N'235 Ngô Gia Tự, Long Biên, Hà Nội', '0106655443', 'Active'),
(N'Nhạc cụ Minh Phụng', N'Nguyễn Minh Phụng', 'info@minhphung.com', '0919765432', N'347 CMT8, Quận 10, TP.HCM', '0307766554', 'Suspended'), -- 30% group
(N'Hoàng Huy Music', N'Vũ Hoàng Huy', 'huy.vh@hoanghuy.vn', '0243822123', N'54 Hàng Giấy, Hoàn Kiếm, Hà Nội', '0104433220', 'Active'),
(N'Nhạc cụ Đô Rê Mi', N'Đỗ Hoài Nam', 'doremi@gmail.com', '0902887766', N'12 Phan Chu Trinh, Đà Nẵng', '0401122334', 'Active'),
(N'Music Talents', N'Lê Thùy Linh', 'linh.le@musictalent.vn', '0944556633', N'483 Nguyễn Khang, Hà Nội', '0103322114', 'Inactive'), -- 30% group
(N'Nhạc cụ Vũ Uyên', N'Vũ Ngọc Uyên', 'vuuyen@guitar.com', '0913778899', N'66/1 Trần Quang Khải, Quận 1, TP.HCM', '0302211556', 'Active'),
(N'Bình Minh Music', N'Trần Bình Minh', 'minh.bm@binhminh.vn', '0283512345', N'12 Bạch Đằng, Bình Thạnh, TP.HCM', '0305544112', 'Suspended'), -- 30% group
(N'Export Pro Audio', N'Kenji Sato', 'sato@exportpro.jp', '+8133556677', N'Shibuya, Tokyo, Japan', 'JP556677', 'Inactive'), -- 30% group
(N'Nhạc cụ Kim Ngọc', N'Kim Thị Ngọc', 'ngoc.kim@kimngoc.vn', '0905112233', N'15 Lê Lợi, TP. Huế', '3301122445', 'Inactive'); -- 30% group

-- 5. BẢNG SẢN PHẨM 
DELETE FROM Products;
DBCC CHECKIDENT ('Products', RESEED, 0);
INSERT INTO Products (
    SKU, ProductName, Model, CategoryID, SupplierID, BrandID, 
    Origin, Color, PurchasePrice, SalePrice, ImageURL, 
    WarrantyMonths, Description, Status, CreatedAt
) VALUES
-- PIANO (CategoryID: 1-2)
('P-YA-U1J', N'Piano Yamaha Upright', 'U1J-PE', 1, 1, 1, 'Japan', 'Polished Ebony', 85000000, 115000000, 'img/u1j.jpg', 60, N'Đàn Upright tiêu chuẩn cho giáo dục', 'Available', '2025-10-10 08:30:00'),
('P-KA-K300', N'Piano Kawai Upright', 'K-300', 1, 2, 7, 'Japan', 'Black', 92000000, 128000000, 'img/k300.jpg', 60, N'Bàn phím Millennium III độc quyền', 'Available', '2025-11-05 14:20:00'),
('P-RO-RP701', N'Piano Điện Roland', 'RP-701', 2, 1, 2, 'Malaysia', 'Rosewood', 22000000, 31500000, 'img/rp701.jpg', 24, N'Âm thanh SuperNATURAL chân thực', 'Available', '2026-01-15 09:00:00'),
('P-CA-AP470', N'Piano Điện Casio', 'AP-470', 2, 11, 8, 'China', 'Black', 18000000, 24500000, 'img/ap470.jpg', 24, N'Nguồn âm AiR, phím mô phỏng gỗ mun', 'Available', '2026-01-20 10:45:00'),
('P-YA-CLP725', N'Piano Yamaha Clavinova', 'CLP-725', 2, 1, 1, 'Indonesia', 'White', 28000000, 38000000, 'img/clp725.jpg', 24, N'Dòng Clavinova cao cấp', 'Available', '2026-02-01 15:30:00'),

-- GUITAR (CategoryID: 3-4)
('G-TA-114E', N'Guitar Taylor Acoustic', '114e Wal', 3, 2, 5, 'Mexico', 'Natural', 18500000, 24500000, 'img/114e.jpg', 12, N'Dáng Grand Auditorium, mặt Walnut', 'Available', '2025-12-12 11:00:00'),
('G-MA-LXM', N'Guitar Martin Little', 'LXM-Mini', 3, 4, 6, 'Mexico', 'Natural', 950000, 13500000, 'img/lxm.jpg', 12, N'Size nhỏ phù hợp du lịch', 'Available', '2025-12-15 13:15:00'),
('G-FE-STR-PL', N'Fender Stratocaster Player', 'Player-Series', 4, 4, 3, 'Mexico', 'Tidepool', 14500000, 21500000, 'img/strat-player.jpg', 12, N'Âm thanh Fender cổ điển', 'Available', '2026-03-10 09:45:00'),
('G-IB-RG421', N'Guitar Ibanez Electric', 'RG421-BBS', 4, 2, 9, 'Indonesia', 'Black Sunburst', 7500000, 10800000, 'img/rg421.jpg', 12, N'Cần đàn mỏng phù hợp chơi tốc độ', 'Available', '2026-03-20 16:00:00'),
('G-CO-C1', N'Guitar Cordoba Protege', 'C1-M', 3, 2, 14, 'China', 'Natural', 3200000, 4800000, 'img/c1m.jpg', 12, N'Guitar Classic cho người bắt đầu', 'Available', '2026-04-05 08:00:00'),

-- TRỐNG & PHỤ KIỆN (CategoryID: 5-6-11)
('D-TA-SG52', N'Bộ Trống Tama Stagestar', 'SG52KH6', 5, 12, 17, 'China', 'Blue Silver', 11500000, 16500000, 'img/sg52.jpg', 12, N'Bộ trống 5 món kèm ghế và dùi', 'Available', '2025-09-20 10:00:00'),
('D-RO-TD07', N'Trống Điện Roland V-Drums', 'TD-07KV', 6, 1, 2, 'Malaysia', 'Black', 22000000, 31000000, 'img/td07.jpg', 12, N'Trống điện nhỏ gọn, kết nối Bluetooth', 'Available', '2026-02-14 11:20:00'),
('A-MA-CODE25', N'Ampli Marshall', 'CODE-25', 11, 4, 12, 'Vietnam', 'Black', 3800000, 5600000, 'img/code25.jpg', 12, N'Mô phỏng 100 preset âm thanh', 'Available', '2026-03-01 14:00:00'),
('A-FE-CHAMP40', N'Ampli Fender Champion', 'CHAMP-40', 11, 4, 3, 'China', 'Black/Silver', 5200000, 7800000, 'img/champ40.jpg', 12, N'Ampli 40W, 2 kênh linh hoạt', 'Available', '2026-03-15 09:30:00'),
('S-YA-YAS480', N'Saxophone Alto Yamaha', 'YAS-480', 8, 1, 1, 'Indonesia', 'Gold', 35000000, 48000000, 'img/yas480.jpg', 12, N'Saxophone cấp độ trung cấp', 'Available', '2025-10-25 15:00:00'),
('V-HO-AS060', N'Violin Hofner', 'AS-060-V', 9, 7, 16, 'Germany', 'Brown', 6200000, 9500000, 'img/as060.jpg', 12, N'Vĩ cầm gỗ thịt chọn lọc', 'Available', '2025-11-20 08:30:00'),
('K-KA-MINI', N'Midi Controller Akai', 'MPK-MINI-3', 7, 5, 20, 'China', 'White', 2200000, 3500000, 'img/mpk.jpg', 12, N'Thiết bị sản xuất nhạc cầm tay', 'Available', '2026-04-10 13:00:00'),
('G-YA-FS800', N'Guitar Yamaha Acoustic', 'FS-800', 3, 1, 1, 'China', 'Sand Burst', 4100000, 5800000, 'img/fs800.jpg', 12, N'Mặt gỗ nguyên tấm (Solid)', 'Available', '2026-04-15 10:20:00'),
('P-YA-P125', N'Piano Điện Yamaha Portable', 'P-125-WH', 2, 1, 1, 'China', 'White', 13500000, 18200000, 'img/p125.jpg', 24, N'Piano điện nhỏ gọn bán chạy nhất', 'Available', '2026-01-10 09:00:00'),
('P-KA-ES110', N'Piano Điện Kawai Portable', 'ES-110', 2, 2, 7, 'Indonesia', 'Black', 14000000, 19500000, 'img/es110.jpg', 24, N'Công nghệ Harmonic Imaging', 'Available', '2025-12-01 08:00:00'),
('G-FE-TELE-AM', N'Guitar Fender Professional', 'Am-Pro-II-Tele', 4, 4, 3, 'USA', 'Butterscotch', 32000000, 45500000, 'img/tele-pro.jpg', 12, N'Sản xuất tại Mỹ cao cấp', 'Available', '2025-05-10 14:00:00'),
('D-YA-DTX6', N'Trống Điện Yamaha', 'DTX6K-X', 6, 1, 1, 'Indonesia', 'Black', 18000000, 26500000, 'img/dtx6.jpg', 12, N'Mô đun DTX-PRO mạnh mẽ', 'Available', '2026-01-05 11:00:00'),
('S-YA-YFL212', N'Sáo Flute Yamaha', 'YFL-212', 8, 1, 1, 'Indonesia', 'Silver', 8500000, 12500000, 'img/yfl212.jpg', 12, N'Thiết kế lỗ đóng dễ chơi', 'Available', '2025-11-15 16:30:00'),
('A-BO-KATANA', N'Ampli Boss Katana', 'KTN-50-2', 11, 1, 13, 'Malaysia', 'Black', 5500000, 8200000, 'img/katana50.jpg', 12, N'Ampli đa năng tích hợp hiệu ứng', 'Available', '2026-03-25 15:45:00'),
('M-SH-MV7', N'Micro Podcast Shure', 'MV7-K', 15, 5, 15, 'China', 'Black', 5500000, 7900000, 'img/mv7.jpg', 12, N'Micro thu âm chất lượng phòng thu', 'Available', '2026-02-20 10:15:00'),
('G-MA-D28', N'Guitar Martin Standard', 'D-28', 3, 4, 6, 'USA', 'Natural', 65000000, 85000000, 'img/d28.jpg', 12, N'Huyền thoại Guitar Dreadnought', 'Available', '2025-04-01 09:00:00'),
('P-RO-FANTOM', N'Keyboard Workstation Roland', 'FANTOM-8', 7, 1, 2, 'Japan', 'Black', 78000000, 99000000, 'img/fantom8.jpg', 24, N'Siêu máy trạm cho sản xuất nhạc', 'Available', '2025-08-12 11:30:00'),
('G-IB-RG550', N'Guitar Ibanez Genesis', 'RG550-PN', 4, 2, 9, 'Japan', 'Purple', 19000000, 27000000, 'img/rg550.jpg', 12, N'Made in Japan - Shredding', 'Available', '2026-01-25 14:20:00'),
('U-KA-MAHOG', N'Ukulele Kala Mahogany', 'KA-15S', 18, 4, 19, 'China', 'Brown', 1100000, 1850000, 'img/ka15s.jpg', 06, N'Dòng Satin Mahogany phổ biến', 'Available', '2026-04-20 08:30:00'),
('P-YA-E373-OLD', N'Organ Yamaha (Cũ)', 'PSR-E373-U', 7, 1, 1, 'China', 'Black', 3200000, 4500000, 'img/old_e373.jpg', 03, N'Hàng trưng bày thanh lý', 'Discontinued', '2024-05-10 10:00:00'),
('G-FE-CD60-OS', N'Fender Acoustic (Hết hàng)', 'CD-60S-NAT', 3, 4, 3, 'Indonesia', 'Natural', 3500000, 5200000, 'img/cd60.jpg', 12, N'Đang chờ nhập lô mới', 'Out of Stock', '2024-12-20 15:00:00'),
('G-GI-LP-ST-OS', N'Gibson Les Paul Standard', 'LP-STD-60S', 4, 4, 4, 'USA', 'Iced Tea', 45000000, 62000000, 'img/lp_std.jpg', 12, N'Tạm thời hết hàng', 'Out of Stock', '2025-01-15 09:00:00'),
('A-VO-AC30', N'Ampli Vox Custom', 'AC30C2', 11, 3, 14, 'Vietnam', 'Black/Tan', 21000000, 29500000, 'img/ac30.jpg', 12, N'Âm thanh British lừng danh', 'Available', '2026-03-05 13:00:00'),
('S-YA-YSS475', N'Saxophone Soprano Yamaha', 'YSS-475', 8, 1, 1, 'Japan', 'Gold', 42000000, 58000000, 'img/yss475.jpg', 12, N'Dòng Soprano chuyên nghiệp', 'Available', '2025-12-10 10:30:00'),
('B-YA-BB434', N'Bass Yamaha 4 Dây', 'BB434-TB', 4, 1, 1, 'Indonesia', 'Teal Blue', 11000000, 15800000, 'img/bb434.jpg', 12, N'Dòng Broad Bass cổ điển', 'Available', '2026-01-20 16:15:00'),
('P-NO-PIANO5', N'Nord Piano 5', 'NP5-73', 2, 3, 13, 'Sweden', 'Red', 65000000, 88000000, 'img/nord5.jpg', 24, N'Sự lựa chọn của nghệ sĩ thế giới', 'Available', '2025-09-15 14:20:00'),
('D-ME-CAJON', N'Trống Cajon Meinl', 'HCAJ1NT', 5, 12, 18, 'Thailand', 'Natural', 2100000, 3200000, 'img/hcaj.jpg', 06, N'Mặt gỗ cao su, âm thanh chắc', 'Available', '2026-02-10 11:00:00'),
('V-YA-SV250', N'Violin Điện Yamaha', 'SV-250', 9, 1, 1, 'Japan', 'Brown', 28000000, 39000000, 'img/sv250.jpg', 24, N'Violin điện âm thanh trung thực', 'Available', '2025-10-05 09:30:00'),
('G-TA-GS-MINI', N'Guitar Taylor Mini', 'GS-Mini-Rosewood', 3, 2, 5, 'Mexico', 'Natural', 12500000, 17800000, 'img/gsmini.jpg', 12, N'Guitar nhỏ, âm thanh lớn', 'Available', '2026-01-25 15:00:00'),
('P-KA-GL10-PE', N'Grand Piano Kawai', 'GL-10-PE', 1, 2, 7, 'Japan', 'Polished Ebony', 210000000, 285000000, 'img/gl10.jpg', 60, N'Grand Piano cho không gian vừa', 'Available', '2025-05-15 08:30:00'),
('S-YA-YTS280', N'Saxophone Tenor Yamaha', 'YTS-280', 8, 1, 1, 'Indonesia', 'Gold', 28000000, 39500000, 'img/yts280.jpg', 12, N'Tenor tiêu chuẩn cho người học', 'Available', '2026-04-01 10:00:00'),
('E-TC-DITTO', N'Looper Pedal TC', 'Ditto-Looper', 12, 3, 13, 'China', 'Grey', 1800000, 2800000, 'img/ditto.jpg', 12, N'Pedal thu vòng lặp cực đơn giản', 'Available', '2026-03-12 14:45:00'),
('M-AU-AT2035', N'Micro Audio Technica', 'AT-2035', 15, 5, 10, 'Taiwan', 'Black', 3200000, 4900000, 'img/at2035.jpg', 12, N'Micro condenser màng lớn', 'Available', '2026-02-28 09:15:00'),
('G-AL-C70', N'Guitar Yamaha Classic', 'C70', 3, 1, 1, 'Indonesia', 'Natural', 2500000, 3600000, 'img/c70.jpg', 12, N'Nâng cấp từ dòng C40', 'Available', '2026-04-18 13:30:00'),
('A-MA-DSL40', N'Ampli Marshall Tube', 'DSL40CR', 11, 4, 12, 'Vietnam', 'Black', 15000000, 22500000, 'img/dsl40.jpg', 12, N'Ampli bóng đèn chất âm ấm', 'Available', '2025-11-30 11:00:00'),
('P-YA-PSR-E473', N'Organ Yamaha Portable', 'PSR-E473', 7, 1, 1, 'China', 'Black', 6500000, 9200000, 'img/e473.jpg', 12, N'Organ thông dụng cho học tập', 'Available', '2026-04-25 15:20:00'),
('G-IB-JEMJR', N'Guitar Steve Vai Signature', 'JEMJR-WH', 4, 2, 9, 'Indonesia', 'White', 9500000, 14200000, 'img/jemjr.jpg', 12, N'Mô phỏng dòng JEM của Steve Vai', 'Available', '2026-01-30 08:45:00'),
('D-RO-SPD30', N'Trống Pad Roland', 'SPD-30-BK', 6, 1, 2, 'China', 'Black', 15000000, 21500000, 'img/spd30.jpg', 12, N'Octapad thế hệ mới', 'Available', '2025-12-05 16:00:00'),
('V-HO-AS160', N'Violin Hofner Student', 'AS-160-V', 9, 7, 16, 'Germany', 'Brown', 9500000, 14800000, 'img/as160.jpg', 12, N'Dành cho học sinh chuyên nghiệp', 'Available', '2025-09-25 09:00:00'),
('P-YA-MONTAGE', N'Synthesizer Yamaha', 'MONTAGE-8', 7, 1, 1, 'Japan', 'Black', 85000000, 115000000, 'img/montage8.jpg', 24, N'Sức mạnh xử lý âm thanh đỉnh cao', 'Available', '2025-06-20 10:45:00');

-- 6. Bảng nhân viên
INSERT INTO dbo.Employees (
    FullName, Position, Salary, Phone, Email, 
    Address, HireDate, Username, Password, Status
) VALUES
(N'Nguyễn Thành Nam', N'Giám đốc', 45000000.00, '0901111111', 'nam.nt@shop.vn', N'123 Lê Lợi, Quận 1, TP.HCM', '2020-01-15', 'admin_nam', 'Pass123!', N'Active'),
(N'Lê Thị Thu Thủy', N'Kế toán trưởng', 25000000.00, '0902222222', 'thuy.ltt@shop.vn', N'45 Nguyễn Huệ, Quận 1, TP.HCM', '2020-05-20', 'thuy_ke_toan', 'Thuy2024@', N'Active'),
(N'Trần Hoàng Quân', N'Trưởng phòng KD', 20000000.00, '0903333333', 'quan.th@shop.vn', N'789 CMT8, Tân Bình, TP.HCM', '2021-03-10', 'quan_sale', 'Quan789!', N'Active'),
(N'Phạm Minh Đức', N'Quản lý Kho tổng', 18000000.00, '0904444444', 'duc.pm@shop.vn', N'12 Song Hành, Quận 12, TP.HCM', '2021-06-12', 'duc_kho', 'DucKho123', N'Active'),
(N'Vũ Cát Tường', N'Nhân viên Bán hàng', 12000000.00, '0905555555', 'tuong.vc@shop.vn', N'56 Phan Xích Long, Phú Nhuận, TP.HCM', '2022-02-01', 'tuong_sale', 'Tuong999', N'Active'),
(N'Đặng Thu Thảo', N'Quản lý Kho HN', 18000000.00, '0906666666', 'thao.dt@shop.vn', N'102 Quang Trung, Hà Đông, Hà Nội', '2021-11-15', 'thao_hn', 'ThaoHanoi1', N'Active'),
(N'Nguyễn Công Phượng', N'Kỹ thuật viên', 15000000.00, '0907777777', 'phuong.nc@shop.vn', N'23 Lạch Tray, Ngô Quyền, Hải Phòng', '2022-04-20', 'phuong_tech', 'PhuongTech!', N'Active'),
(N'Bùi Tiến Dũng', N'Nhân viên Kho', 10000000.00, '0908888888', 'dung.bt@shop.vn', N'88 Võ Văn Ngân, Thủ Đức, TP.HCM', '2022-08-10', 'dung_kho_hcm', 'DungKho88', N'Active'),
(N'Hoàng Đức Chiến', N'Giao hàng', 9000000.00, '0909999999', 'chien.hd@shop.vn', N'15 Trần Hưng Đạo, Hoàn Kiếm, Hà Nội', '2023-01-05', 'chien_ship', 'Chien123', N'Active'),
(N'Lý Hải', N'Quản lý Showroom', 18000000.00, '0901231231', 'hai.l@shop.vn', N'300 Nguyễn Đình Chiểu, Quận 3, TP.HCM', '2021-09-30', 'hai_showroom', 'HaiShow123', N'Active'),
(N'Ngô Kiến Huy', N'Kỹ thuật viên', 15000000.00, '0902342342', 'huy.nk@shop.vn', N'456 Lê Văn Sỹ, Tân Bình, TP.HCM', '2022-12-12', 'huy_tech', 'HuyPiano!', N'Active'),
(N'Hồ Quang Hiếu', N'Nhân viên Kho', 10000000.00, '0903453453', 'hieu.hq@shop.vn', N'TP. Buôn Ma Thuột, Đắk Lắk', '2023-03-20', 'hieu_daklak', 'Hieu666', N'Active'),
(N'Sơn Tùng', N'Marketing', 20000000.00, '0904564564', 'tung.s@shop.vn', N'Thái Bình City, Thái Bình', '2022-05-05', 'tung_mtp', 'SkyNeverDie', N'Active'),
(N'Phan Mạnh Quỳnh', N'Nhạc sĩ tư vấn', 22000000.00, '0905675675', 'quynh.pm@shop.vn', N'Diễn Châu, Nghệ An', '2022-07-07', 'quynh_vợ_người_ta', 'Quynh1990', N'Active'),
(N'Đỗ Hùng Dũng', N'Quản lý Kho ĐN', 18000000.00, '0906786786', 'dung.dh@shop.vn', N'Gia Lâm, Hà Nội', '2021-12-01', 'dung_danang', 'DungDN2024', N'Active'),
(N'Quế Ngọc Hải', N'Bảo vệ', 8000000.00, '0907897897', 'hai.qn@shop.vn', N'TP. Vinh, Nghệ An', '2023-05-15', 'hai_security', 'HaiSLNA', N'Active'),
(N'Nguyễn Tiến Linh', N'Giao hàng', 9000000.00, '0908908908', 'linh.nt@shop.vn', N'Thuận An, Bình Dương', '2023-06-10', 'linh_ship', 'LinhBinhDuong', N'Active'),
(N'Phạm Tuấn Hải', N'Nhân viên Kho', 10000000.00, '0909019019', 'hai.pt@shop.vn', N'Phủ Lý, Hà Nam', '2023-08-20', 'hai_kho_ha_nam', 'HaiHaNam!', N'Active'),
(N'Trấn Thành', N'Bán hàng (Cũ)', 12000000.00, '0911222333', 'thanh.t@shop.vn', N'Quận 5, TP.HCM', '2020-02-10', 'thanh_cry', 'Thanh123', N'Resigned'),
(N'Trường Giang', N'Kỹ thuật (Cũ)', 14000000.00, '0912333444', 'giang.t@shop.vn', N'Nhơn Trạch, Đồng Nai', '2020-03-15', 'giang_muoi', 'Giang999', N'Resigned'),
(N'Lê Dương Bảo Lâm', N'Bán hàng (Cũ)', 11000000.00, '0913444555', 'lam.ldb@shop.vn', N'Long Thành, Đồng Nai', '2021-04-20', 'lam_dong_nai', 'Lam2024', N'Resigned'),
(N'H’Hen Niê', N'Tạp vụ (Cũ)', 7000000.00, '0914555666', 'hen.h@shop.vn', N'Cư M''gar, Đắk Lắk', '2021-01-10', 'hen_nie', 'HenNiE!', N'Resigned'),
(N'Nguyễn Thúc Thùy Tiên', N'Lễ tân', 10000000.00, '0915666777', 'tien.ntt@shop.vn', N'Quận 1, TP.HCM', '2022-10-10', 'tien_miss', 'Tien2021', N'On Leave'),
(N'Đoàn Văn Hậu', N'Thực tập sinh', 4000000.00, '0916777888', 'hau.dv@shop.vn', N'Hưng Hà, Thái Bình', '2026-01-01', 'hau_doan', 'HauThaiBinh', N'Probation'),
(N'Nguyễn Quang Hải', N'Thực tập sinh', 4000000.00, '0917888999', 'hai.nq@shop.vn', N'Đông Anh, Hà Nội', '2026-02-15', 'hai_con', 'HaiHanoi123', N'Probation');

-- 7. Thêm bảng nhà kho 
INSERT INTO Warehouses (WarehouseName, Address, ManagerID, Status) VALUES
(N'Kho Tổng Miền Nam', N'Số 12 Song Hành, Quận 12, TP.HCM', 4, N'Active'),
(N'Kho Miền Bắc (Hà Nội)', N'102 Quang Trung, Hà Đông, Hà Nội', 6, N'Active'),
(N'Kho Miền Trung (Đà Nẵng)', N'45 Chu Văn An, Hải Châu, Đà Nẵng', 15, N'Active'),
(N'Kho Showroom Quận 1', N'123 Lê Lợi, Quận 1, TP.HCM', 10, N'Active'),
(N'Kho Trung Chuyển Bình Dương', N'KCN Sóng Thần, Dĩ An, Bình Dương', 17, N'Active'),
(N'Kho Nhạc Cụ Cổ Điển', N'300 Nguyễn Đình Chiểu, Quận 3, TP.HCM', 10, N'Maintenance'), -- Đang bảo trì
(N'Kho Phụ Kiện & Âm Thanh', N'88 Võ Văn Ngân, Thủ Đức, TP.HCM', 8, N'Active'),
(N'Kho Hàng Đang Về (Port)', N'Cảng Cát Lái, Quận 2, TP.HCM', 4, N'Active'),
(N'Kho Bảo Hành & Kỹ Thuật', N'456 Lê Văn Sỹ, Tân Bình, TP.HCM', 11, N'Active'),
(N'Kho Thanh Lý (Hải Phòng)', N'23 Lạch Tray, Ngô Quyền, Hải Phòng', 7, N'Closed'), -- Đã đóng cửa
(N'Kho Nhạc Cụ Hiện Đại (Cần Thơ)', N'90 Cách Mạng Tháng 8, Ninh Kiều, Cần Thơ', 12, N'Active'),
(N'Kho Dự Phòng Tây Nguyên', N'15 Lê Duẩn, TP. Buôn Ma Thuột, Đắk Lắk', 12, N'Active'),
(N'Kho Linh Kiện Piano', N'22 Hòa Bình, Quận Ninh Kiều, Cần Thơ', 11, N'Active'),
(N'Kho Giao Hàng Nhanh HN', N'15 Trần Hưng Đạo, Hoàn Kiếm, Hà Nội', 9, N'Active'),
(N'Kho Nhạc Cụ Dây (Huế)', N'12 Hùng Vương, TP. Huế', 15, N'Maintenance'), -- Đang bảo trì
(N'Kho Thiết Bị Studio', N'56 Phan Xích Long, Phú Nhuận, TP.HCM', 5, N'Active'),
(N'Kho Lưu Trữ Hồ Sơ', N'45 Nguyễn Huệ, Quận 1, TP.HCM', 2, N'Active'),
(N'Kho Hàng Khuyến Mãi', N'789 CMT8, Tân Bình, TP.HCM', 3, N'Active'),
(N'Kho Biên Hòa', N'20 Võ Thị Sáu, Biên Hòa, Đồng Nai', 18, N'Closed'), -- Đã đóng cửa
(N'Kho Ký Gửi Khách Hàng', N'112 Nguyễn Văn Cừ, Quận 5, TP.HCM', 19, N'Active');

-- 8. Bảng khách hàng
INSERT INTO dbo.Customers (
    CustomerName, Gender, DateOfBirth, Phone, Email, 
    Address, CustomerType, LoyaltyPoints, CreatedAt
) VALUES
-- Khách hàng đăng ký rải rác trong năm 2025
(N'Lê Minh Triết', N'Nam', '1990-05-12', '0912111222', 'triet.le@gmail.com', N'120 Trần Hưng Đạo, Q.1, TP.HCM', N'Gold', 500, '2025-01-15 08:30:00'),
(N'Phạm Thanh Thảo', N'Nữ', '1995-08-20', '0988333444', 'thaopham@yahoo.com', N'45 Hai Bà Trưng, Hoàn Kiếm, HN', N'Silver', 200, '2025-02-10 14:20:00'),
(N'Nguyễn Hoàng Nam', N'Nam', '1988-03-15', '0905555666', 'namhoang@outlook.com', N'88 Lê Lợi, Hải Châu, Đà Nẵng', N'Regular', 50, '2025-03-05 09:15:00'),
(N'Trần Thu Hà', N'Nữ', '2000-11-30', '0934777888', 'hatran88@gmail.com', N'12 Phan Bội Châu, Cần Thơ', N'Platinum', 1200, '2025-03-20 16:45:00'),
(N'Vũ Anh Tuấn', N'Nam', '1992-01-10', '0919999000', 'tuanvu.guitar@gmail.com', N'Mỹ Long, Long Xuyên, An Giang', N'Regular', 100, '2025-04-12 10:00:00'),
(N'Đặng Minh Khôi', N'Nam', '1985-07-25', '0901222333', 'khoidm@hotmail.com', N'77 Quang Trung, Gò Vấp, TP.HCM', N'Silver', 350, '2025-05-18 11:30:00'),
(N'Bùi Thị Tuyết', N'Nữ', '1997-04-05', '0911444555', 'tuyetbui@gmail.com', N'34 Lạch Tray, Ngô Quyền, Hải Phòng', N'Regular', 20, '2025-06-01 07:45:00'),
(N'Lý Gia Bảo', N'Nam', '1993-09-12', '0982666777', 'baoly_music@gmail.com', N'Thủ Dầu Một, Bình Dương', N'Gold', 600, '2025-06-25 13:20:00'),
(N'Hoàng Ngọc Anh', N'Nữ', '1991-12-20', '0903888999', 'anhngoc@gmail.com', N'15 Hùng Vương, TP. Huế', N'Regular', 80, '2025-07-04 15:10:00'),
(N'Trương Vĩnh Ký', N'Nam', '1980-02-14', '0912000111', 'ky.truong@fpt.edu.vn', N'Quận 9, TP.HCM', N'Regular', 150, '2025-07-20 09:00:00'),
(N'Ngô Thanh Vân', N'Nữ', '1979-02-26', '0909222333', 'vanngo.studio@gmail.com', N'28 Thảo Điền, Quận 2, TP.HCM', N'Platinum', 2500, '2025-08-12 14:00:00'),
(N'Phan Mạnh Trường', N'Nam', '1990-12-01', '0938444555', 'truongphan@gmail.com', N'TP. Vinh, Nghệ An', N'Silver', 420, '2025-08-29 10:30:00'),
(N'Đỗ Kim Liên', N'Nữ', '1984-06-18', '0902666777', 'liendo@gmail.com', N'Bãi Cháy, Hạ Long, Quảng Ninh', N'Regular', 90, '2025-09-05 11:00:00'),
(N'Võ Hoàng Yến', N'Nữ', '1988-10-29', '0915888999', 'yenvo_model@gmail.com', N'Quận 7, TP.HCM', N'Gold', 750, '2025-09-22 16:20:00'),
(N'Lâm Vĩnh Hải', N'Nam', '1989-01-11', '0981000222', 'hailam_dance@gmail.com', N'Quận 10, TP.HCM', N'Regular', 110, '2025-10-10 08:50:00'),
(N'Quách Ngọc Ngoan', N'Nam', '1986-07-30', '0904111222', 'ngoanquach@gmail.com', N'Đầm Dơi, Cà Mau', N'Regular', 0, '2025-10-25 13:40:00'),
(N'Dương Triệu Vũ', N'Nam', '1983-01-01', '0916333444', 'vuduong@gmail.com', N'Phú Nhuận, TP.HCM', N'Silver', 300, '2025-11-02 10:15:00'),
(N'Nguyễn Phi Hùng', N'Nam', '1977-06-21', '0907555666', 'hungnguyen@gmail.com', N'Củ Chi, TP.HCM', N'Regular', 140, '2025-11-15 15:55:00'),
(N'Mai Thu Huyền', N'Nữ', '1979-03-08', '0918777888', 'huyenmai@gmail.com', N'Tây Hồ, Hà Nội', N'Gold', 880, '2025-12-01 09:20:00'),
(N'Lương Mạnh Hải', N'Nam', '1981-10-28', '0909999111', 'hailuong@gmail.com', N'Quận 3, TP.HCM', N'Regular', 210, '2025-12-12 11:40:00'),
(N'Tăng Thanh Hà', N'Nữ', '1986-10-24', '0912111333', 'tangha@gmail.com', N'Thảo Điền, Quận 2, TP.HCM', N'Platinum', 3000, '2025-12-20 14:10:00'),
(N'Hồ Ngọc Hà', N'Nữ', '1984-11-25', '0903444555', 'hongocha@gmail.com', N'Quận 7, TP.HCM', N'Gold', 950, '2025-12-28 16:30:00'),
(N'Sơn Tùng', N'Nam', '1994-07-05', '0915666777', 'mtp.contact@gmail.com', N'Thái Bình', N'Platinum', 5000, '2025-12-30 08:00:00'),
(N'Đen Vâu', N'Nam', '1989-05-13', '0908888000', 'denvau@gmail.com', N'Hạ Long, Quảng Ninh', N'Regular', 450, GETDATE()),
(N'Suboi', N'Nữ', '1990-01-10', '0914222444', 'suboi.rap@gmail.com', N'Quận 4, TP.HCM', N'Silver', 320, GETDATE());

-- 9. Bảng khuyến mãi
INSERT INTO Promotions (PromotionName, DiscountType, DiscountValue, StartDate, EndDate, Status) VALUES
(N'Sale Tết 5%', 'Percent', 5, '2026-01-01', '2026-01-31', 'completed'),
(N'Sale Tết 10%', 'Percent', 10, '2026-01-01', '2026-02-01', 'completed'),
(N'Giảm Guitar 1tr', 'Fixed', 1000000, '2026-02-01', '2026-03-01', 'completed'),
(N'Giảm Piano 5tr', 'Fixed', 5000000, '2026-02-10', '2026-04-01', 'completed'),
(N'Flash Sale 15%', 'Percent', 15, '2026-03-01', '2026-03-05', 'completed'),
(N'Sale Sinh viên', 'Percent', 7, '2026-03-10', '2026-04-10', 'completed'),
(N'Sale Xuân', 'Percent', 8, '2026-03-01', '2026-04-01', 'completed'),
(N'Giảm Amply', 'Fixed', 800000, '2026-04-01', '2026-05-01', 'completed'),
(N'Sale 30/4', 'Percent', 12, '2026-04-25', '2026-05-02', 'completed'),
(N'Khuyến mãi hè', 'Percent', 10, '2026-06-01', '2026-08-01', 'pending'),
(N'Back to School', 'Percent', 5, '2026-08-01', '2026-09-01', 'pending'),
(N'Sale Guitar Pro', 'Percent', 20, '2026-07-01', '2026-07-10', 'pending'),
(N'Sale Violin', 'Fixed', 500000, '2026-05-01', '2026-06-01', 'completed'),
(N'Sale Studio', 'Percent', 10, '2026-06-01', '2026-07-01', 'pending'),
(N'Sale Organ', 'Percent', 7, '2026-04-01', '2026-05-01', 'completed'),
(N'Sale Nhạc cụ dân tộc', 'Percent', 6, '2026-05-01', '2026-06-01', 'completed'),
(N'Sale VIP', 'Percent', 15, '2026-01-01', '2026-12-31', 'completed'),
(N'Sale Black Friday', 'Percent', 25, '2026-11-20', '2026-11-30', 'pending'),
(N'Sale Noel', 'Percent', 20, '2026-12-01', '2026-12-25', 'pending'),
(N'Sale Cuối năm', 'Percent', 18, '2026-12-20', '2026-12-31', 'pending');

-- 10. Bảng hóa đơn
INSERT INTO Orders (
    CustomerID, EmployeeID, OrderDate, PaymentMethod, 
    TotalAmount, DiscountAmount, VAT, Note, Status, CreatedAt
) VALUES
(1,5,'2026-01-05','Cash',20000000,1000000,10,N'Mua piano Yamaha','completed','2026-01-05'),
(2,3,'2026-01-18','Card',15000000,500000,10,N'Mua guitar Taylor','completed','2026-01-18'),
(3,5,'2026-02-03','Transfer',8000000,0,10,N'Mua ampli Marshall','completed','2026-02-03'),
(4,3,'2026-02-20','Cash',30000000,2000000,10,N'Mua bộ trống','cancelled','2026-02-20'),
(5,5,'2026-03-02','Card',12000000,0,10,N'Mua violin','completed','2026-03-02'),
(6,3,'2026-03-25','Cash',9000000,200000,10,N'Mua micro','completed','2026-03-25'),
(7,5,'2026-04-07','Transfer',5000000,0,10,N'Mua pedal','completed','2026-04-07'),
(8,3,'2025-04-22','Card',11000000,500000,10,N'Mua organ','completed','2025-04-22'),
(9,5,'2025-05-10','Cash',7000000,0,10,N'Mua phụ kiện','completed','2025-05-10'),
(10,3,'2025-05-28','Transfer',22000000,1000000,10,N'Mua piano điện','completed','2025-05-28'),
(11,5,'2025-06-04','Cash',18000000,0,10,N'Mua guitar acoustic','completed','2025-06-04'),
(12,3,'2025-06-19','Card',16000000,500000,10,N'Mua ampli Fender','completed','2025-06-19'),
(13,5,'2025-07-06','Transfer',14000000,0,10,N'Mua ukulele','completed','2025-07-06'),
(14,3,'2025-07-21','Cash',10000000,200000,10,N'Mua dây đàn','completed','2025-07-21'),
(15,5,'2025-08-03','Card',19000000,0,10,N'Mua violin điện','completed','2025-08-03'),
(16,3,'2025-08-27','Cash',21000000,1000000,10,N'Mua trống điện','pending','2025-08-27'),
(17,5,'2025-09-08','Transfer',13000000,0,10,N'Mua saxophone','completed','2025-09-08'),
(18,3,'2025-09-23','Card',9000000,300000,10,N'Mua micro','completed','2025-09-23'),
(19,5,'2025-10-05','Cash',25000000,1500000,10,N'Mua keyboard','completed','2025-10-05'),
(20,3,'2025-10-29','Transfer',17000000,0,10,N'Mua amp','completed','2025-10-29'),
(6,5,'2025-11-02','Cash',18000000,500000,10,N'Mua guitar điện','completed','2025-11-02'),
(7,3,'2025-11-08','Card',9500000,0,10,N'Mua ukulele','completed','2025-11-08'),
(8,5,'2025-11-15','Transfer',27000000,2000000,10,N'Mua piano điện','completed','2025-11-15'),
(9,3,'2025-11-22','Cash',12000000,0,10,N'Mua ampli','pending','2025-11-22'),
(10,5,'2026-01-30','Card',30000000,3000000,10,N'Mua trống jazz','completed','2026-01-30'),
(11,3,'2025-12-03','Transfer',14000000,0,10,N'Mua violin','completed','2025-12-03'),
(12,5,'2025-12-10','Cash',22000000,1000000,10,N'Mua saxophone','completed','2025-12-10'),
(13,3,'2025-12-18','Card',8000000,0,10,N'Mua micro thu âm','completed','2025-12-18'),
(14,5,'2025-12-24','Cash',26000000,1500000,10,N'Mua keyboard','completed','2025-12-24'),
(15,3,'2025-12-31','Transfer',35000000,5000000,10,N'Mua combo studio','completed','2025-12-31');

-- 11. Bảng chi tiết hóa đơn
INSERT INTO OrderItems (
    OrderID, ProductID, Quantity, UnitPrice, Discount, WarrantyMonths, Note
) VALUES
(1,1,1,115000000,5000000,60,N'Piano Yamaha'),
(1,6,1,24500000,1000000,12,N'Guitar Taylor'),
(2,7,1,13500000,500000,12,N'Guitar mini'),
(2,8,1,21500000,0,12,N'Guitar điện'),
(3,13,1,5600000,0,12,N'Ampli'),
(3,14,1,7800000,0,12,N'Ampli Fender'),
(4,11,1,16500000,2000000,12,N'Trống jazz'),
(4,12,1,31000000,0,12,N'Trống điện'),
(5,16,1,9500000,0,12,N'Violin'),
(5,17,1,3500000,0,12,N'Midi'),
(6,18,1,5800000,0,12,N'Guitar Yamaha'),
(6,19,1,18200000,0,24,N'Piano điện'),
(7,20,1,19500000,0,24,N'Kawai piano'),
(7,21,1,45500000,2000000,12,N'Fender Pro'),
(8,22,1,26500000,0,12,N'Trống Yamaha'),
(8,23,1,12500000,0,12,N'Flute'),
(9,24,1,8200000,0,12,N'Ampli Boss'),
(9,25,1,7900000,0,12,N'Micro'),
(10,26,1,85000000,5000000,60,N'Piano lớn'),
(10,27,1,99000000,0,24,N'Workstation'),
(11,28,1,27000000,0,12,N'Ibanez'),
(11,29,1,1850000,0,6,N'Ukulele'),
(12,30,1,4500000,0,3,N'Organ cũ'),
(12,31,1,62000000,0,12,N'Gibson'),
(13,32,1,29500000,0,12,N'Ampli Vox'),
(13,33,1,58000000,0,12,N'Sax'),
(14,34,1,15800000,0,12,N'Bass'),
(14,35,1,88000000,0,24,N'Nord'),
(15,36,1,3200000,0,6,N'Cajon'),
(15,37,1,39000000,0,24,N'Violin điện'),
(16,38,1,17800000,0,12,N'Guitar mini'),
(16,39,1,285000000,10000000,60,N'Grand Piano'),
(17,40,1,39500000,0,12,N'Sax Tenor'),
(17,41,1,2800000,0,12,N'Pedal'),
(18,42,1,4900000,0,12,N'Micro AT'),
(18,43,1,3600000,0,12,N'Guitar C70'),
(19,44,1,22500000,0,12,N'Ampli Marshall'),
(19,45,1,9200000,0,12,N'Organ'),
(20,46,1,14200000,0,12,N'Ibanez JEM'),
(20,47,1,21500000,0,12,N'Pad Roland'),
(21,5,1,38000000,0,24,N'Clavinova'),
(22,9,1,10800000,0,12,N'Ibanez'),
(23,3,1,31500000,0,24,N'Roland'),
(24,10,1,4800000,0,12,N'Cordoba'),
(25,11,1,16500000,0,12,N'Trống Tama'),
(26,16,1,9500000,0,12,N'Violin'),
(27,15,1,48000000,0,12,N'Sax Yamaha'),
(28,25,1,7900000,0,12,N'Micro'),
(29,27,1,99000000,0,24,N'Fantom'),
(30,39,1,285000000,15000000,60,N'Grand Piano VIP');

-- 12. Bảng nhập hàng
INSERT INTO PurchaseOrders (
    SupplierID, EmployeeID, OrderDate, TotalAmount, Status, Note
) VALUES
(1,4,'2025-01-10',400000000,'completed',N'Nhập Piano đầu năm'),
(2,4,'2025-02-15',180000000,'completed',N'Nhập Guitar'),
(3,4,'2025-03-20',150000000,'completed',N'Nhập Ampli'),
(4,4,'2025-04-25',200000000,'completed',N'Nhập trống'),
(5,4,'2025-05-05',220000000,'completed',N'Nhập Micro'),
(6,4,'2025-06-18',170000000,'completed',N'Nhập Guitar Classic'),
(7,4,'2025-07-22',260000000,'completed',N'Nhập Guitar Acoustic'),
(8,4,'2025-08-30',90000000,'completed',N'Nhập phụ kiện'),
(9,4,'2025-09-12',300000000,'completed',N'Nhập Piano điện'),
(10,4,'2025-10-20',210000000,'completed',N'Nhập hàng Taiwan'),
(11,4,'2025-11-25',160000000,'completed',N'Nhập thiết bị âm thanh'),
(12,4,'2025-12-28',190000000,'completed',N'Nhập cuối năm'),
(13,4,'2026-01-08',140000000,'completed',N'Nhập đầu năm'),
(14,4,'2026-02-14',130000000,'completed',N'Nhập bổ sung'),
(15,4,'2026-03-05',280000000,'completed',N'Nhập hàng lớn'),
(16,4,'2026-03-28',120000000,'completed',N'Nhập phụ kiện'),
(17,4,'2026-04-05',260000000,'completed',N'Nhập trống cao cấp'),
(18,4,'2026-04-10',110000000,'completed',N'Nhập guitar giá rẻ'),
(19,4,'2026-04-20',350000000,'pending',N'Đơn lớn đang về'),
(20,4,'2026-04-28',180000000,'pending',N'Chờ xác nhận');

-- 13. Bảng chi tiết nhập hàng
INSERT INTO PurchaseOrderItems (
    PurchaseOrderID, ProductID, Quantity, UnitPrice
) VALUES
(1,1,5,85000000),
(1,2,3,92000000),
(2,6,10,18500000),
(2,7,8,9500000),
(3,13,15,3800000),
(3,14,10,5200000),
(4,11,6,11500000),
(4,12,5,22000000),
(5,25,12,5500000),
(5,42,10,3200000),
(6,10,20,3200000),
(6,43,15,2500000),
(7,6,12,18500000),
(7,18,10,4100000),
(8,29,25,1100000),
(8,41,20,1800000),
(9,3,8,22000000),
(9,4,10,18000000),
(10,17,15,2200000),
(10,19,10,13500000),
(11,26,6,65000000),
(11,35,5,65000000),
(12,16,12,6200000),
(12,37,10,28000000),
(13,36,20,2100000),
(13,41,15,1800000),
(14,9,10,7500000),
(14,8,8,14500000),
(15,27,4,78000000),
(15,39,2,210000000),
(16,21,5,32000000),
(16,28,6,19000000),
(17,11,7,11500000),
(17,36,15,2100000),
(18,18,20,4100000),
(18,10,15,3200000),
(19,1,3,85000000),
(19,39,2,210000000),
(20,5,6,28000000),
(20,22,5,18000000),
(1,18,10,4100000),
(2,41,15,1800000),
(3,29,20,1100000),
(4,36,12,2100000),
(5,21,5,32000000),
(6,35,3,65000000),
(7,26,4,65000000),
(8,10,10,3200000),
(9,16,8,6200000),
(10,43,12,2500000);

-- 14. Bảng chi tiet ton kho
INSERT INTO InventoryDetails (
    WarehouseID, ProductID, QuantityInStock, MinimumStock,
    Location, LastImportDate, LastExportDate, LastUpdated
) VALUES
(1,1,10,2,N'A1','2026-03-01','2026-04-10',GETDATE()),
(1,2,8,2,N'A2','2026-02-15','2026-04-12',GETDATE()),
(1,3,15,3,N'A3','2026-03-10','2026-04-18',GETDATE()),
(1,6,25,5,N'A4','2026-04-01','2026-04-20',GETDATE()),
(1,10,30,5,N'A5','2026-03-25','2026-04-25',GETDATE()),
(2,7,20,4,N'B1','2026-02-20','2026-04-15',GETDATE()),
(2,8,12,3,N'B2','2026-03-05','2026-04-17',GETDATE()),
(2,9,10,3,N'B3','2026-03-12','2026-04-22',GETDATE()),
(2,11,18,4,N'B4','2026-01-28','2026-04-19',GETDATE()),
(2,12,14,3,N'B5','2026-02-10','2026-04-21',GETDATE()),
(3,13,35,5,N'C1','2026-03-18','2026-04-26',GETDATE()),
(3,14,28,5,N'C2','2026-03-22','2026-04-24',GETDATE()),
(3,15,10,2,N'C3','2026-01-15','2026-04-10',GETDATE()),
(3,16,22,4,N'C4','2026-02-05','2026-04-18',GETDATE()),
(3,17,40,6,N'C5','2026-03-30','2026-04-28',GETDATE()),
(4,18,50,10,N'D1','2026-04-01','2026-04-29',GETDATE()),
(4,19,18,4,N'D2','2026-02-14','2026-04-20',GETDATE()),
(4,20,12,3,N'D3','2026-01-20','2026-04-11',GETDATE()),
(4,21,9,2,N'D4','2026-02-25','2026-04-19',GETDATE()),
(4,22,16,3,N'D5','2026-03-15','2026-04-23',GETDATE()),
(5,23,6,2,N'E1','2026-01-10','2026-04-05',GETDATE()),
(5,24,7,2,N'E2','2026-02-11','2026-04-06',GETDATE()),
(5,25,30,5,N'E3','2026-03-20','2026-04-20',GETDATE()),
(5,26,4,2,N'E4','2026-01-30','2026-04-01',GETDATE()), -- sắp hết
(5,27,5,2,N'E5','2026-02-28','2026-04-08',GETDATE()),
(6,28,8,2,N'F1','2026-03-02','2026-04-10',GETDATE()),
(6,29,45,8,N'F2','2026-03-25','2026-04-27',GETDATE()),
(6,30,20,4,N'F3','2026-02-05','2026-04-14',GETDATE()),
(6,31,18,3,N'F4','2026-01-18','2026-04-12',GETDATE()),
(6,32,25,5,N'F5','2026-02-22','2026-04-18',GETDATE()),
(7,33,12,3,N'G1','2026-02-14','2026-04-20',GETDATE()),
(7,34,10,3,N'G2','2026-01-28','2026-04-11',GETDATE()),
(7,35,6,2,N'G3','2026-01-15','2026-04-05',GETDATE()),
(7,36,50,10,N'G4','2026-03-28','2026-04-30',GETDATE()),
(7,37,9,2,N'G5','2026-02-10','2026-04-09',GETDATE()),
(8,38,14,3,N'H1','2026-02-20','2026-04-18',GETDATE()),
(8,39,3,1,N'H2','2026-01-10','2026-04-02',GETDATE()), -- cực hiếm
(8,40,11,2,N'H3','2026-02-25','2026-04-15',GETDATE()),
(8,41,60,10,N'H4','2026-03-30','2026-04-29',GETDATE()),
(8,42,35,6,N'H5','2026-03-18','2026-04-26',GETDATE()),
(9,43,28,5,N'I1','2026-02-15','2026-04-22',GETDATE()),
(9,44,15,3,N'I2','2026-01-22','2026-04-10',GETDATE()),
(9,45,9,2,N'I3','2026-01-28','2026-04-12',GETDATE()),
(9,46,18,3,N'I4','2026-02-10','2026-04-17',GETDATE()),
(9,47,20,4,N'I5','2026-03-05','2026-04-20',GETDATE()),
(10,1,5,2,N'J1','2026-02-01','2026-04-05',GETDATE()),
(10,6,12,3,N'J2','2026-02-15','2026-04-10',GETDATE()),
(10,10,18,4,N'J3','2026-03-01','2026-04-18',GETDATE()),
(10,18,25,5,N'J4','2026-03-20','2026-04-28',GETDATE()),
(10,29,40,8,N'J5','2026-03-30','2026-04-30',GETDATE());

-- 14. Bảng gioi han the bao hanh
INSERT INTO WarrantyCards (
    OrderItemID, CustomerID, StartDate, EndDate, Status, Note
) VALUES
(1,1,'2025-01-10','2030-01-10','completed',
N'Piano Yamaha Upright - BH 60 tháng | Áp dụng lỗi kỹ thuật | Không áp dụng rơi vỡ, ẩm mốc'),
(2,1,'2025-01-10','2026-01-10','completed',
N'Ampli Marshall - BH 12 tháng | Lỗi nhà sản xuất | Không áp dụng cháy nổ do điện'),
(3,2,'2025-02-15','2026-02-15','completed',
N'Guitar Taylor - BH 12 tháng | Cong cần, lỗi gỗ | Không áp dụng va đập'),
(4,2,'2025-02-15','2026-02-15','completed',
N'Pedal Effect - BH 12 tháng | Lỗi mạch | Không bảo hành do nước'),
(5,3,'2025-03-20','2026-03-20','completed',
N'Guitar Yamaha FS800 - BH 12 tháng | Nứt gỗ tự nhiên | Không áp dụng tác động mạnh'),
(6,3,'2025-03-20','2026-03-20','completed',
N'Ampli Fender - BH 12 tháng | Lỗi linh kiện | Không áp dụng cháy nguồn'),
(7,4,'2025-04-25','2027-04-25','completed',
N'Piano Roland RP701 - BH 24 tháng | Lỗi phím, âm thanh | Không áp dụng nước'),
(8,4,'2025-04-25','2026-04-25','completed',
N'Ampli Fender Champion - BH 12 tháng | Lỗi kỹ thuật | Không áp dụng nguồn sai'),
(9,5,'2025-05-05','2026-05-05','completed',
N'Trống Tama - BH 12 tháng | Lỗi khung, pedal | Không bảo hành hao mòn'),
(10,5,'2025-05-05','2026-05-05','completed',
N'Ukulele Kala - BH 6 tháng | Lỗi dây, gỗ | Không áp dụng đứt dây do dùng'),
(11,6,'2025-06-18','2026-06-18','completed',
N'Guitar Fender Pro - BH 12 tháng | Pickup lỗi | Không áp dụng va đập'),
(12,6,'2025-06-18','2026-06-18','completed',
N'Pedal Looper - BH 12 tháng | Lỗi tín hiệu | Không áp dụng nước'),
(13,7,'2025-07-22','2026-07-22','completed',
N'Guitar Acoustic - BH 12 tháng | Lỗi gỗ | Không áp dụng nứt do môi trường'),
(14,7,'2025-07-22','2026-07-22','completed',
N'Guitar Yamaha - BH 12 tháng | Lỗi nhà SX'),
(15,8,'2025-08-30','2026-08-30','completed',
N'Piano Kawai - BH 12 tháng | Lỗi phím'),
(16,8,'2025-08-30','2026-08-30','completed',
N'Violin Hofner - BH 12 tháng | Lỗi gỗ'),
(17,9,'2026-01-08','2027-01-08','completed',
N'Keyboard Roland - BH 12 tháng | Lỗi main'),
(18,9,'2026-01-08','2027-01-08','completed',
N'Guitar Yamaha - BH 12 tháng'),
(19,10,'2026-02-14','2027-02-14','completed',
N'Ampli Boss Katana - BH 12 tháng | Lỗi âm thanh'),
(20,10,'2026-02-14','2027-02-14','completed',
N'Micro Shure MV7 - BH 12 tháng | Lỗi thu âm'),
(21,11,'2026-03-05','2027-03-05','completed',
N'Piano Yamaha P125 - BH 24 tháng'),
(22,11,'2026-03-05','2027-03-05','completed',
N'Pedal TC Electronic - BH 12 tháng'),
(23,12,'2026-03-28','2027-03-28','completed',
N'Guitar Ibanez - BH 12 tháng'),
(24,12,'2026-03-28','2027-03-28','completed',
N'Saxophone Yamaha - BH 12 tháng'),
(25,13,'2026-04-05','2027-04-05','pending',
N'Đơn mới - Chờ kích hoạt bảo hành'),
(26,13,'2026-04-05','2027-04-05','pending',
N'Chưa xác nhận khách'),
(27,14,'2026-04-10','2027-04-10','pending',
N'Chưa gửi phiếu bảo hành'),
(28,14,'2026-04-10','2027-04-10','pending',
N'Đang xử lý hệ thống'),
(29,15,'2026-04-20','2027-04-20','pending',
N'Mới bán - chưa kích hoạt'),
(30,15,'2026-04-20','2027-04-20','pending',
N'Chờ xác nhận từ khách hàng');



-- 15. bảng ảnh sp
INSERT INTO ProductImages (ProductID, ImageURL, Caption, DisplayOrder) VALUES

(1,'img/piano/u1j_main.jpg',N'Yamaha U1J - Góc chính',1),
(1,'img/piano/u1j_side.jpg',N'Yamaha U1J - Góc nghiêng',2),
(1,'img/piano/u1j_keyboard.jpg',N'Bàn phím Yamaha U1J',3),
(2,'img/piano/k300_main.jpg',N'Kawai K300 - Tổng thể',1),
(2,'img/piano/k300_action.jpg',N'Cơ chế phím Kawai',2),
(3,'img/piano/rp701_main.jpg',N'Roland RP701',1),
(3,'img/piano/rp701_panel.jpg',N'Bảng điều khiển',2),
(4,'img/piano/ap470_main.jpg',N'Casio AP470',1),
(4,'img/piano/ap470_keys.jpg',N'Bàn phím',2),
(5,'img/piano/clp725_main.jpg',N'Yamaha CLP725',1),
(5,'img/piano/clp725_white.jpg',N'Phiên bản trắng',2),
(6,'img/guitar/114e_main.jpg',N'Taylor 114e',1),
(6,'img/guitar/114e_body.jpg',N'Thân đàn',2),
(7,'img/guitar/lxm_main.jpg',N'Martin LXM Mini',1),
(8,'img/guitar/strat_main.jpg',N'Fender Stratocaster',1),
(8,'img/guitar/strat_head.jpg',N'Headstock Fender',2),
(9,'img/guitar/rg421_main.jpg',N'Ibanez RG421',1),
(10,'img/guitar/c1m_main.jpg',N'Cordoba C1M',1),
(11,'img/drum/sg52_main.jpg',N'Trống Tama SG52',1),
(11,'img/drum/sg52_full.jpg',N'Full set',2),
(12,'img/drum/td07_main.jpg',N'Roland TD-07KV',1),
(13,'img/amp/code25_main.jpg',N'Marshall CODE25',1),

-- PRODUCT 14
(14,'img/amp/champ40_main.jpg',N'Fender Champion 40',1),

-- PRODUCT 15
(15,'img/sax/yas480_main.jpg',N'Yamaha YAS-480',1),

-- PRODUCT 16
(16,'img/violin/as060_main.jpg',N'Violin Hofner AS060',1),

-- PRODUCT 17
(17,'img/midi/mpkmini_main.jpg',N'Akai MPK Mini',1),

-- PRODUCT 18
(18,'img/guitar/fs800_main.jpg',N'Yamaha FS800',1),

-- PRODUCT 19
(19,'img/piano/p125_main.jpg',N'Yamaha P125',1),

-- PRODUCT 20
(20,'img/piano/es110_main.jpg',N'Kawai ES110',1),

-- PRODUCT 21
(21,'img/guitar/tele_main.jpg',N'Fender Telecaster',1),

-- PRODUCT 22
(22,'img/drum/dtx6_main.jpg',N'Yamaha DTX6',1),

-- PRODUCT 23
(23,'img/flute/yfl212_main.jpg',N'Flute Yamaha YFL212',1),

-- PRODUCT 24
(24,'img/amp/katana_main.jpg',N'Boss Katana',1),

-- PRODUCT 25
(25,'img/mic/mv7_main.jpg',N'Shure MV7',1),

-- PRODUCT 26
(26,'img/guitar/d28_main.jpg',N'Martin D28',1),

-- PRODUCT 27
(27,'img/keyboard/fantom_main.jpg',N'Roland Fantom',1),

-- PRODUCT 28
(28,'img/guitar/rg550_main.jpg',N'Ibanez RG550',1),

-- PRODUCT 29
(29,'img/ukulele/ka15_main.jpg',N'Kala Ukulele',1),

-- PRODUCT 30
(30,'img/organ/e373_old.jpg',N'Organ Yamaha cũ',1),

-- PRODUCT 31
(31,'img/guitar/cd60_main.jpg',N'Fender CD60',1),

-- PRODUCT 32
(32,'img/guitar/lespaul_main.jpg',N'Gibson Les Paul',1),

-- PRODUCT 33
(33,'img/amp/ac30_main.jpg',N'Vox AC30',1),

-- PRODUCT 34
(34,'img/sax/yss475_main.jpg',N'Sax Soprano',1),

-- PRODUCT 35
(35,'img/bass/bb434_main.jpg',N'Bass Yamaha',1),

-- PRODUCT 36
(36,'img/piano/nord5_main.jpg',N'Nord Piano 5',1),

-- PRODUCT 37
(37,'img/cajon/meinl_main.jpg',N'Cajon Meinl',1),

-- PRODUCT 38
(38,'img/violin/sv250_main.jpg',N'Violin điện Yamaha',1),

-- PRODUCT 39
(39,'img/guitar/gsmini_main.jpg',N'Taylor GS Mini',1),

-- PRODUCT 40
(40,'img/piano/gl10_main.jpg',N'Kawai Grand GL10',1),

-- PRODUCT 41
(41,'img/sax/yts280_main.jpg',N'Sax Tenor',1),

-- PRODUCT 42
(42,'img/pedal/ditto_main.jpg',N'TC Ditto Looper',1),

-- PRODUCT 43
(43,'img/mic/at2035_main.jpg',N'AT2035 Micro',1),

-- PRODUCT 44
(44,'img/guitar/c70_main.jpg',N'Yamaha C70',1),

-- PRODUCT 45
(45,'img/amp/dsl40_main.jpg',N'Marshall DSL40',1),

-- PRODUCT 46
(46,'img/organ/e473_main.jpg',N'Yamaha E473',1),

-- PRODUCT 47
(47,'img/guitar/jemjr_main.jpg',N'Ibanez JEMJR',1),

-- PRODUCT 48
(48,'img/drum/spd30_main.jpg',N'Roland SPD30',1),

-- PRODUCT 49
(49,'img/violin/as160_main.jpg',N'Hofner AS160',1),

-- PRODUCT 50
(50,'img/synth/montage_main.jpg',N'Yamaha Montage',1);

INSERT INTO ProductSpecifications 
(ProductID, SpecName, SpecValue, Unit, DisplayOrder, Note) VALUES

-- PIANO
(1,N'Số phím','88',NULL,1,N'Tiêu chuẩn piano'),
(1,N'Loại đàn','Upright',NULL,2,NULL),
(1,N'Chất liệu','Gỗ Spruce',NULL,3,NULL),

(2,N'Số phím','88',NULL,1,NULL),
(2,N'Cơ chế phím','Millennium III',NULL,2,NULL),

(3,N'Âm thanh','SuperNATURAL',NULL,1,NULL),
(3,N'Kết nối','Bluetooth',NULL,2,NULL),

(4,N'Nguồn âm','AiR',NULL,1,NULL),
(4,N'Số tiếng','256',NULL,2,NULL),

(5,N'Loại','Clavinova',NULL,1,NULL),
(5,N'Polyphony','192',NULL,2,NULL),

-- GUITAR
(6,N'Dáng đàn','Grand Auditorium',NULL,1,NULL),
(6,N'Mặt top','Walnut',NULL,2,NULL),

(7,N'Kích thước','Mini',NULL,1,NULL),
(7,N'Chất liệu','HPL',NULL,2,NULL),

(8,N'Pickup','Single Coil',NULL,1,NULL),
(8,N'Số phím','22',NULL,2,NULL),

(9,N'Body','Mahogany',NULL,1,NULL),
(9,N'Pickup','Humbucker',NULL,2,NULL),

(10,N'Loại dây','Nylon',NULL,1,NULL),

-- DRUM
(11,N'Số trống','5',NULL,1,NULL),
(11,N'Chất liệu','Poplar',NULL,2,NULL),

(12,N'Pads','Mesh',NULL,1,NULL),
(12,N'Kết nối','Bluetooth',NULL,2,NULL),

-- AMPLI
(13,N'Công suất','25','W',1,NULL),
(13,N'Preset','100',NULL,2,NULL),

(14,N'Công suất','40','W',1,NULL),

-- SAX
(15,N'Loại','Alto',NULL,1,NULL),
(15,N'Chất liệu','Brass',NULL,2,NULL),

-- VIOLIN
(16,N'Kích thước','4/4',NULL,1,NULL),

-- MIDI
(17,N'Phím','25',NULL,1,NULL),

-- GUITAR
(18,N'Mặt top','Solid Spruce',NULL,1,NULL),

-- PIANO
(19,N'Trọng lượng','11.8','kg',1,NULL),

(20,N'Polyphony','192',NULL,1,NULL),

-- TELE
(21,N'Pickup','Single Coil',NULL,1,NULL),

-- DRUM
(22,N'Module','DTX-PRO',NULL,1,NULL),

-- FLUTE
(23,N'Chất liệu','Silver plated',NULL,1,NULL),

-- AMP
(24,N'Công suất','50','W',1,NULL),

-- MIC
(25,N'Kết nối','USB/XLR',NULL,1,NULL),

-- GUITAR
(26,N'Dáng','Dreadnought',NULL,1,NULL),

-- KEYBOARD
(27,N'Phím','88',NULL,1,NULL),

-- GUITAR
(28,N'Made in','Japan',NULL,1,NULL),

-- UKULELE
(29,N'Loại','Soprano',NULL,1,NULL),

-- ORGAN
(30,N'Trạng thái','Cũ',NULL,1,NULL),

-- GUITAR
(31,N'Top','Solid',NULL,1,NULL),

(32,N'Dòng','Les Paul',NULL,1,NULL),

-- AMP
(33,N'Công suất','30','W',1,NULL),

-- SAX
(34,N'Loại','Soprano',NULL,1,NULL),

-- BASS
(35,N'Số dây','4',NULL,1,NULL),

-- PIANO
(36,N'Xuất xứ','Sweden',NULL,1,NULL),

-- CAJON
(37,N'Chất liệu','Gỗ cao su',NULL,1,NULL),

-- VIOLIN
(38,N'Loại','Electric',NULL,1,NULL),

-- GUITAR
(39,N'Kích thước','Mini',NULL,1,NULL),

-- GRAND
(40,N'Loại','Grand Piano',NULL,1,NULL),

-- SAX
(41,N'Loại','Tenor',NULL,1,NULL),

-- PEDAL
(42,N'Chức năng','Looper',NULL,1,NULL),

-- MIC
(43,N'Loại','Condenser',NULL,1,NULL),

-- GUITAR
(44,N'Loại','Classic',NULL,1,NULL),

-- AMP
(45,N'Loại','Tube',NULL,1,NULL),

-- ORGAN
(46,N'Số tiếng','820',NULL,1,NULL),

-- GUITAR
(47,N'Signature','Steve Vai',NULL,1,NULL),

-- DRUM
(48,N'Pad','8 zones',NULL,1,NULL),

-- VIOLIN
(49,N'Đối tượng','Student',NULL,1,NULL),

-- SYNTH
(50,N'Engine','AWM2 + FM-X',NULL,1,NULL);
---------------------------------------------------------------------------------------------------
    /*======================
     |  CÁC CÂU TRUY VẤN   |
     ======================*/

    -- Truy vấn đơn giản: 5 câu 
    -- Câu 1: Liệt kê danh sách tất cả các sản phẩm thuộc thương hiệu 'Yamaha' có thời gian
    -- bảo hành từ 24 tháng trở lên để hỗ trợ nhân viên tư vấn cho khách hàng.(PHONG)
select P.*
from Products as P join Brands as B on  P.BrandID = B.BrandID
where P.WarrantyMonths >= 24 and B.BrandName = 'Yamaha'
    
    -- Câu 2: Liệt kê các sản phẩm đang kinh doanh và tính số tiền lãi dự kiến trên mỗi đơn vị. (Phương)
    -- Công thức: SalePrice (Giá bán) - PurchasePrice (Giá nhập)
SELECT 
    ProductName, 
    Model, 
    PurchasePrice, 
    SalePrice, 
    (SalePrice - PurchasePrice) AS ProfitMargin, -- Cột tính toán mới
    Status
FROM Products
WHERE Status = 'Available';

    -- Câu 3: Liệt kê Top 3 nhân viên có thâm niên làm việc lâu nhất vẫn đang 
    -- công tác tại hệ thống để xem xét khen thưởng. (Phương)
SELECT TOP 3 
    FullName, 
    Position, 
    HireDate, 
    DATEDIFF(DAY, HireDate, GETDATE()) AS DaysWorking,
    Status
FROM Employees
WHERE Status = 'Active' 
ORDER BY HireDate ASC; 
    
    -- Câu 4: Thống kê số lượng nhạc cụ hiện có theo từng loại (Category) 
    -- để quản lý kho dễ dàng theo dõi cơ cấu hàng hóa. (Huy)
SELECT 
    C.CategoryName, 
    COUNT(P.ProductID) AS TotalProducts,
    SUM(ID.QuantityInStock) AS TotalStockQuantity
FROM Categories AS C
JOIN Products AS P ON C.CategoryID = P.CategoryID
JOIN InventoryDetails AS ID ON P.ProductID = ID.ProductID
GROUP BY C.CategoryName
ORDER BY TotalStockQuantity DESC;

    -- Câu 5: Tìm kiếm các khách hàng thân thiết có họ 
    -- 'Nguyễn' và đã tích lũy được trên 100 điểm thưởng để gửi mã giảm giá tri ân. (Huy)
SELECT 
    CustomerName, 
    Phone, 
    Email, 
    LoyaltyPoints,
    CustomerType
FROM Customers
WHERE CustomerName LIKE N'Nguyễn%' 
  AND LoyaltyPoints > 100
  AND CustomerType = 'Loyal';

    -- Truy vấn với Aggregate Functions: 7 câu 
    -- Câu 1: Tính giá tiền trung bình của tất cả các sản phẩm hiện có trong cửa hàng để phục vụ báo cáo phân khúc giá.(PHONG)
SELECT AVG(SalePrice) AS AveragePrice
FROM Products;

    -- Câu 2: Tính tổng giá trị hàng tồn kho theo từng kho (Phương)
SELECT 
    w.WarehouseName AS [Tên Kho], 
    SUM(id.QuantityInStock * p.PurchasePrice) AS [Tổng Giá Trị Tồn]
FROM Warehouses w
JOIN InventoryDetails id ON w.WarehouseID = id.WarehouseID
JOIN Products p ON id.ProductID = p.ProductID
GROUP BY w.WarehouseName;
    
    -- Câu 3: Tìm xem mỗi nhân viên đã xử lý bao nhiêu đơn hàng và tổng doanh thu họ dự định mang về 
    -- là bao nhiêu, bao gồm cả những nhân viên chưa bán được đơn nào.(PHONG)
SELECT 
    E.FullName,
    E.Position,
    COUNT(O.OrderID) AS SOLUONG,
    ISNULL(SUM(O.TotalAmount), 0) AS TONGDOANHTHU
FROM Employees AS E
LEFT JOIN Orders AS O ON E.EmployeeID = O.EmployeeID
GROUP BY E.FullName, E.Position
    
    -- Câu 4: Thống kê số lượng sản phẩm theo từng thương hiệu (Phương)
SELECT 
    b.BrandName AS [Thương Hiệu], 
    COUNT(p.ProductID) AS [Số Lượng Sản Phẩm]
FROM Brands b
LEFT JOIN Products p ON b.BrandID = p.BrandID
GROUP BY b.BrandName;

    -- Câu 5: Tìm giá bán cao nhất và thấp nhất trong mỗi danh mục (Phương)
SELECT 
    c.CategoryName AS [Danh Mục], 
    MIN(p.SalePrice) AS [Giá Thấp Nhất], 
    MAX(p.SalePrice) AS [Giá Cao Nhất]
FROM Categories c
JOIN Products p ON c.CategoryID = p.CategoryID
GROUP BY c.CategoryName;

    -- Câu 6: Thống kê tổng lợi nhuận tiềm năng từ hàng tồn kho 
    -- theo từng danh mục sản phẩm để đánh giá hiệu quả vốn đầu tư. (Huy)
SELECT 
    C.CategoryName,
    SUM(ID.QuantityInStock) AS TotalStock,
    SUM((P.SalePrice - P.PurchasePrice) * ID.QuantityInStock) AS PotentialProfit
FROM Categories AS C
JOIN Products AS P ON C.CategoryID = P.CategoryID
JOIN InventoryDetails AS ID ON P.ProductID = ID.ProductID
GROUP BY C.CategoryName
ORDER BY PotentialProfit DESC;
    
    -- Câu 7: Thống kê mức lương trung bình và tổng số nhân viên cho từng vị trí công việc trong cửa hàng.(Huy)
SELECT Position, AVG(Salary) AS AverageSalary, COUNT(EmployeeID) AS TotalStaff
FROM Employees
GROUP BY Position;

    -- Truy vấn với mệnh đề having: 5 câu 
    -- Câu 1: Tìm các danh mục có tổng doanh thu thực tế trên 50 triệu(Phương)
SELECT 
    c.CategoryName AS [Danh Mục], 
    SUM(oi.Quantity * oi.UnitPrice - oi.Discount) AS [Doanh Thu Thực Tế]
FROM Categories c
JOIN Products p ON c.CategoryID = p.CategoryID
JOIN OrderItems oi ON p.ProductID = oi.ProductID
JOIN Orders o ON oi.OrderID = o.OrderID
WHERE o.Status = 'completed' 
GROUP BY c.CategoryName
HAVING SUM(oi.Quantity * oi.UnitPrice - oi.Discount) > 50000000;

     -- Câu 2: Tìm nhà cung cấp trên 5 loại sản phẩm khác nhau (Phương)
SELECT 
    s.SupplierName AS [Nhà Cung Cấp], 
    COUNT(p.ProductID) AS [Số Loại Sản Phẩm]
FROM Suppliers s
JOIN Products p ON s.SupplierID = p.SupplierID
GROUP BY s.SupplierName
HAVING COUNT(p.ProductID) > 5;

    -- Câu 3: Tìm các danh mục sản phẩm (Category) có tổng doanh thu từ các đơn hàng đã "hoàn thành" 
    -- (status = 'completed') đạt trên 100.000.000 VNĐ, đồng thời trung bình giá trị 
    -- mỗi món hàng bán ra trong danh mục đó phải lớn hơn 5.000.000 VNĐ.(PHONG)
SELECT 
    C.CategoryName, 
    SUM(OI.Quantity*OI.UnitPrice) AS TONGDOANHTHU, 
    AVG(OI.UnitPrice) AS GIATRUNGBINH
FROM Categories C
JOIN Products P ON C.CategoryID = P.CategoryID
JOIN OrderItems OI ON P.ProductID = OI.ProductID
JOIN Orders O ON OI.OrderID = O.OrderID
WHERE O.status = 'completed'
GROUP BY C.CategoryName
HAVING SUM(OI.Quantity*OI.UnitPrice) > 100000000 
   AND AVG(OI.UnitPrice) > 5000000;

    -- Câu 4: Tìm các thương hiệu (Brands) đang cung cấp từ 3 sản phẩm trở lên cho cửa hàng.(Huy)
SELECT b.BrandName, COUNT(p.ProductID) AS ProductCount
FROM Brands b
JOIN Products p ON b.BrandID = p.BrandID
GROUP BY b.BrandName
HAVING COUNT(p.ProductID) >= 3;

   -- Câu 5: Danh sách những khách hàng đã chi tiêu tổng cộng trên 50,000,000 VNĐ 
   -- tại cửa hàng để đưa vào danh sách chăm sóc đặc biệt.
SELECT c.CustomerName, SUM(o.TotalAmount) AS GrandTotal
FROM Customers c
JOIN Orders o ON c.CustomerID = o.CustomerID
GROUP BY c.CustomerID, c.CustomerName
HAVING SUM(o.TotalAmount) > 50000000;

   -- Truy vấn lớn nhất, nhỏ nhất: 4 câu 
   -- Câu 1: Sản phẩm có giá bán cao nhất
SELECT ProductID, ProductName, SalePrice
FROM Products
WHERE SalePrice = (
    SELECT MAX(SalePrice)
    FROM Products
);
   -- Câu 2: Tìm sản phẩm có tỷ lệ lợi nhuận thấp nhất để xem xét điều chỉnh giá hoặc ngừng kinh doanh.(Huy)
SELECT 
    ProductID, 
    ProductName, 
    (SalePrice - PurchasePrice) AS UnitProfit
FROM Products
WHERE (SalePrice - PurchasePrice) = (
    SELECT MIN(SalePrice - PurchasePrice) 
    FROM Products
);

   -- Câu 3: Tìm thông tin chi tiết của nhân viên (Tên, Chức vụ) đã thực hiện đơn hàng 
   -- có giá trị lớn nhất trong hệ thống để vinh danh "Nhân viên xuất sắc của tháng".(PHONG)
SELECT 
    E.FullName AS N'Nhân viên xuất sắc',
    E.Position AS N'Chức vụ',
    O.OrderID,
    FORMAT(O.TotalAmount, 'N0') + ' VND' AS N'Giá trị đơn hàng MAX'
FROM Employees E
JOIN Orders O ON E.EmployeeID = O.EmployeeID
WHERE O.TotalAmount = (SELECT MAX(TotalAmount) FROM Orders);
    
    -- Câu 4: Xác định kho hàng hiện đang quản lý số lượng nhạc 
    -- cụ nhiều nhất trong toàn hệ thống. (Huy)
SELECT 
    W.WarehouseName, 
    W.Address,
    SUM(ID.QuantityInStock) AS TotalQuantity
FROM Warehouses W
JOIN InventoryDetails ID ON W.WarehouseID = ID.WarehouseID
GROUP BY W.WarehouseName, W.Address
HAVING SUM(ID.QuantityInStock) = (
    SELECT MAX(TotalQty)
    FROM (SELECT SUM(QuantityInStock) AS TotalQty 
          FROM InventoryDetails 
          GROUP BY WarehouseID) AS SubQuery
);
    -- Truy vấn Không/chưa có: (Not In và left/right join): 5 câu
    -- Câu 1:TTìm các nhà cung cấp (Suppliers) chưa từng cung cấp bất kỳ sản phẩm nào
    -- có giá nhập (PurchasePrice) trên 50.000.000 VNĐ.(PHONG)
SELECT s.SupplierID, s.SupplierName
FROM Suppliers s
WHERE NOT EXISTS (
    SELECT 1 
    FROM Products p 
    WHERE p.SupplierID = s.SupplierID 
    AND p.PurchasePrice > 50000000
);
    -- Câu 2: Khách hàng chưa từng đặt hàng
SELECT CustomerID, CustomerName
FROM Customers
WHERE CustomerID NOT IN (
    SELECT CustomerID
    FROM Orders
);
    -- Câu 3: Tìm danh sách các sản phẩm thuộc danh mục 'Piano' 
    -- nhưng chưa từng được khách hàng nào đặt mua trong năm 2026.
SELECT ProductID, ProductName
FROM Products
WHERE CategoryID = (SELECT CategoryID FROM Categories WHERE CategoryName = 'Piano')
AND ProductID NOT IN (
    SELECT DISTINCT OI.ProductID
    FROM OrderItems OI
    JOIN Orders O ON OI.OrderID = O.OrderID
    WHERE YEAR(O.OrderDate) = 2026
);
    -- Câu 4: Xác định các nhân viên kinh doanh chưa thực hiện 
    -- được đơn hàng nào có giá trị trên 10 triệu đồng
SELECT EmployeeID, FullName 
FROM Employees 
WHERE Position LIKE N'%Bán hàng%'

EXCEPT

SELECT DISTINCT E.EmployeeID, E.FullName
FROM Employees E
JOIN Orders O ON E.EmployeeID = O.EmployeeID
WHERE O.TotalAmount > 10000000;
    
    -- Câu 5: Xác định các kho hàng hiện đang hoàn toàn không lưu 
    -- trữ bất kỳ sản phẩm nào của thương hiệu 'Yamaha' để điều phối lại danh mục hàng hóa. (Huy)
SELECT 
    W.WarehouseID, 
    W.WarehouseName, 
    W.Address
FROM Warehouses W
WHERE NOT EXISTS (
    SELECT 1 
    FROM InventoryDetails ID
    JOIN Products P ON ID.ProductID = P.ProductID
    JOIN Brands B ON P.BrandID = B.BrandID
    WHERE ID.WarehouseID = W.WarehouseID 
      AND B.BrandName = 'Yamaha'
);

   -- Truy vấn Hợp/Giao/Trừ: 3 câu 
   -- Câu 1: Thu thập tất cả các số điện thoại liên lạc từ khách hàng, 
   -- nhân viên và nhà cung cấp để tạo danh bạ hệ thống.(HUY)
SELECT Phone, 'Khach Hang' AS ContactType FROM Customers
UNION
SELECT Phone, 'Nhan Vien' FROM Employees
UNION
SELECT Phone, 'Nha Cung Cap' FROM Suppliers;

    -- Câu 2: Tìm những thương hiệu (Brands) có trong danh sách nhưng hiện tại
    -- không có bất kỳ sản phẩm nào thuộc thương hiệu đó đang được bày bán.(HUY)
SELECT BrandName FROM Brands
EXCEPT
SELECT b.BrandName FROM Brands b JOIN Products p ON b.BrandID = p.BrandID;

   -- Câu 3: Tìm danh sách các ProductID vừa xuất hiện trong các hóa đơn bán hàng (OrderItems) vừa xuất hiện
   -- trong các đơn nhập hàng (PurchaseOrderItems) trong cùng tháng 04/2026.. (PHONG)
SELECT ProductID 
FROM OrderItems AS oi
JOIN Orders o ON oi.OrderID = o.OrderID
WHERE MONTH(o.OrderDate) = 4 AND YEAR(o.OrderDate) = 2026

INTERSECT

SELECT ProductID 
FROM PurchaseOrderItems AS poi
JOIN PurchaseOrders po ON poi.PurchaseOrderID = po.PurchaseOrderID
WHERE MONTH(po.OrderDate) = 4 AND YEAR(po.OrderDate) = 2026;

    -- Truy vấn Update, Delete:  7 câu 
    -- Câu 1: Tăng điểm tích lũy (LoyaltyPoints) cho khách hàng thêm 5% dựa trên số điểm hiện có, 
    -- nhưng chỉ áp dụng cho những khách hàng hạng 'Golden' đã có giao dịch trong năm 2026. (PHONG)
UPDATE Customers
SET LoyaltyPoints = LoyaltyPoints*1.05
WHERE CustomerType = 'Gold'
and CustomerID in (
    SELECT DISTINCT CustomerID 
    FROM Orders 
    WHERE YEAR(OrderDate) = 2026
)

    -- Câu 2: Cập nhật giá bán (SalePrice) của các sản phẩm thuộc thương hiệu 'Yamaha' giảm 10% nếu sản phẩm đó đã tồn 
    -- kho quá 6 tháng (dựa vào LastImportDate) mà chưa bán được món nào. (PHONG)
UPDATE p
SET p.SalePrice = p.SalePrice * 0.9
FROM Products p
JOIN InventoryDetails id ON p.ProductID = id.ProductID
WHERE p.BrandID = (SELECT BrandID FROM Brands WHERE BrandName = 'Yamaha')
AND DATEDIFF(MONTH, id.LastImportDate, GETDATE()) >= 6
AND p.ProductID NOT IN (SELECT DISTINCT ProductID FROM OrderItems);

    -- Câu 3: Điều chỉnh giá theo thị trường (Phương)
UPDATE Products
SET SalePrice = SalePrice * 1.1
WHERE BrandID = (SELECT BrandID FROM Brands WHERE BrandName = 'Fender');
    
    -- Câu 4: Thăng chức cho nhân viên (Phương)
UPDATE Employees
SET Position = N'Chuyên viên Bán hàng',
    Salary = Salary + 2000000
WHERE Position = N'Nhân viên Bán hàng'
  AND DATEDIFF(YEAR, HireDate, GETDATE()) >= 2;

    -- Câu 5: Đồng bộ trạng thái sản phẩm theo kho (Phương)
UPDATE p
SET p.Status = 'Out of Stock'
FROM Products p
JOIN (
    SELECT ProductID, SUM(QuantityInStock) as TotalInv
    FROM InventoryDetails
    GROUP BY ProductID
) inv ON p.ProductID = inv.ProductID
WHERE inv.TotalInv = 0 AND p.Status <> 'Out of Stock';

    -- Câu 6: Tự động nâng hạng khách hàng từ 'Silver' lên 'Gold' 
    -- cho những khách hàng có tổng giá trị mua hàng tích lũy trên 100 triệu đồng. (Huy)
UPDATE Customers
SET CustomerType = 'Gold',
    LoyaltyPoints = LoyaltyPoints + 500 -- Thưởng thêm điểm khi lên hạng
WHERE CustomerType = 'Silver' 
  AND CustomerID IN (
    SELECT CustomerID 
    FROM Orders 
    GROUP BY CustomerID 
    HAVING SUM(TotalAmount) > 100000000
);

    -- Câu 7: Xóa các bản ghi nhật ký hệ thống (Audit_Log) đã cũ hơn 1 năm để giảm tải cho cơ sở dữ liệu.
DELETE FROM Audit_Log 
WHERE ChangedAt < DATEADD(year, -1, GETDATE());

    -- Truy vấn sử dụng phép Chia: 4 câu 
    -- Câu 1: Tìm nhà cung cấp (Suppliers) đã cung cấp tất cả các sản phẩm thuộc thương hiệu 'Yamaha'
    -- mà cửa hàng đang có trong danh mục.(PHONG)
SELECT s.SupplierID, s.SupplierName
FROM Suppliers s
WHERE NOT EXISTS (
    SELECT p.ProductID 
    FROM Products p
    WHERE p.BrandID = (SELECT BrandID FROM Brands WHERE BrandName = 'Yamaha')
    AND NOT EXISTS (
        SELECT 1 
        FROM Products p2 
        WHERE p2.SupplierID = s.SupplierID 
        AND p2.ProductID = p.ProductID
    )
);

    -- Câu 2: Tìm những khách hàng (Customers) đã từng mua hàng tại tất cả các chi nhánh kho (Warehouses).
SELECT c.CustomerID, c.CustomerName
FROM Customers c
JOIN Orders o ON c.CustomerID = o.CustomerID
JOIN OrderItems oi ON o.OrderID = oi.OrderID
JOIN InventoryDetails inv ON oi.ProductID = inv.ProductID
GROUP BY c.CustomerID, c.CustomerName
HAVING COUNT(DISTINCT inv.WarehouseID) = (SELECT COUNT(*) FROM Warehouses);

    -- Câu 3: Tìm nhà cung cấp cung cấp tất cả sản phẩm trong danh mục 'Piano' (Phương)
SELECT s.SupplierID, s.SupplierName
FROM Suppliers s
WHERE NOT EXISTS (
    SELECT p.ProductID
    FROM Products p
    JOIN Categories cat ON p.CategoryID = cat.CategoryID
    WHERE cat.CategoryName = N'Piano'
    
    AND NOT EXISTS (
        SELECT 1
        FROM Products p2
        WHERE p2.SupplierID = s.SupplierID
        AND p2.ProductID = p.ProductID
    )
);

    -- Câu 4: Tìm các kho hàng (Warehouses) đang lưu trữ tất cả các sản phẩm 
    -- thuộc thương hiệu 'Roland' có trạng thái 'Active'. (Phương)
SELECT w.WarehouseID, w.WarehouseName
FROM Warehouses w
WHERE NOT EXISTS (
    SELECT p.ProductID 
    FROM Products p
    JOIN Brands b ON p.BrandID = b.BrandID
    WHERE b.BrandName = 'Roland' AND p.Status = 'Active' 
    AND NOT EXISTS (
        SELECT 1 
        FROM InventoryDetails inv 
        WHERE inv.WarehouseID = w.WarehouseID 
        AND inv.ProductID = p.ProductID
        AND inv.QuantityInStock > 0 
    )
);

---------------------------------------------------------------------------------------------------
    /*========================
     |  CÁC THỦ TỤC LƯU TRỮ  |
     ========================*/
    -- Câu 1: Tạo thủ tục sp_SelectAllEmployee để lấy toàn bộ danh sách nhân viên của công ty
CREATE PROC sp_SelectAllEmployee
AS BEGIN
    SELECT *
    FROM Employees
END
EXEC sp_SelectAllEmployee
    -- Câu 2: Tạo thủ tục sp_GetCustomerTotalSpending 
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
    SELECT ISNULL(SUM(TotalAmount), 0) AS TotalSpending
    FROM Orders
    WHERE CustomerID = @MaKH AND status = 'Completed'
END

EXEC sp_GetCustomerTotalSpending 5;
    -- Câu 3: Xây dựng thủ tục sp_ProcessOrderLoyalty
    -- Tính tổng điểm tích lũy được từ tất cả các món trong đơn hàng bằng cách gọi hàm fn_CalculateEarnedPoints.  
    -- Cập nhật cột LoyaltyPoints trong bảng Customers.  
    -- Tự động xét lại hạng khách hàng (CustomerType):
    -- Dưới 1.000 điểm: Regular.  
    -- Từ 1.000 - 5.000 điểm: Silver.  
    -- Từ 5.000 - 10.000 điểm: Gold.  
    -- Trên 10.000 điểm: Platinum.
CREATE PROCEDURE sp_ProcessOrderLoyalty
    @OrderID INT
AS
BEGIN
    DECLARE @CustomerID INT, @EarnedPoints INT;

    -- 1. Lấy thông tin khách hàng từ đơn hàng
    SELECT @CustomerID = CustomerID FROM Orders WHERE OrderID = @OrderID;

    -- 2. Tính điểm thưởng thông qua hàm
    SET @EarnedPoints = dbo.fn_CalculateEarnedPoints(@OrderID);

    -- 3. Cập nhật trạng thái đơn hàng
    UPDATE Orders SET Status = 'Completed' WHERE OrderID = @OrderID;

    -- 4. Cộng điểm tích lũy và tự động nâng hạng thành viên
    UPDATE Customers
    SET 
        LoyaltyPoints = LoyaltyPoints + @EarnedPoints,
        CustomerType = CASE 
            WHEN (LoyaltyPoints + @EarnedPoints) >= 10000 THEN 'Platinum'
            WHEN (LoyaltyPoints + @EarnedPoints) >= 5000 THEN 'Gold'
            WHEN (LoyaltyPoints + @EarnedPoints) >= 1000 THEN 'Silver'
            ELSE 'Regular'
        END
    WHERE CustomerID = @CustomerID;

    PRINT N'Xử lý đơn hàng thành công. Điểm thưởng: ' + CAST(@EarnedPoints AS NVARCHAR(10));
END;
EXEC sp_ProcessOrderLoyalty @OrderID = 3;
SELECT 
        CustomerName AS [Tên Khách Hàng],
        LoyaltyPoints AS [Tổng Điểm Hiện Tại],
        CustomerType AS [Hạng Thành Viên Mới]
FROM Customers
WHERE CustomerID = 1;

    -- Câu 4: Thủ tục sp_IdentifyTopPerformingStaff (Nhận diện nhân sự ưu tú dựa trên hiệu suất)
CREATE PROC sp_IdentifyTopPerformingStaff
AS
BEGIN
    DECLARE @HighRevenueThreshold DECIMAL(18,2) = 50000000; -- Doanh số > 50 triệu
    DECLARE @ExperienceMonths INT = 12; -- Thâm niên trên 1 năm

    PRINT N'--- DANH SÁCH NHÂN VIÊN ĐỦ ĐIỀU KIỆN KHEN THƯỞNG ---';

    SELECT 
        E.EmployeeID, 
        E.FullName, 
        E.Position, 
        E.HireDate,
        COUNT(O.OrderID) AS TotalOrders,
        SUM(O.TotalAmount) AS TotalRevenue
    FROM Employees E
    JOIN Orders O ON E.EmployeeID = O.EmployeeID
    WHERE E.Status = 'Active' 
      AND O.Status = 'Completed'
    GROUP BY E.EmployeeID, E.FullName, E.Position, E.HireDate
    HAVING SUM(O.TotalAmount) >= @HighRevenueThreshold
       OR (DATEDIFF(MONTH, E.HireDate, GETDATE()) >= @ExperienceMonths 
           AND COUNT(O.OrderID) >= 10)
    ORDER BY TotalRevenue DESC;
END;

EXEC sp_IdentifyTopPerformingStaff;

    -- Câu 5: Thủ tục sp_GetBrandTotalRevenue (Lấy tổng doanh thu theo thương hiệu)
CREATE PROC sp_GetBrandTotalRevenue
    @BrandName NVARCHAR(100),       -- Tham số đầu vào
    @TotalRevenue DECIMAL(18,2) OUTPUT -- Tham số ĐẦU RA (Giá trị trả về)
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Brands WHERE BrandName = @BrandName)
    BEGIN
        SET @TotalRevenue = 0;
        RETURN;
    END

    SELECT @TotalRevenue = ISNULL(SUM(OI.UnitPrice * OI.Quantity), 0)
    FROM OrderItems OI
    JOIN Orders O ON OI.OrderID = O.OrderID
    JOIN Products P ON OI.ProductID = P.ProductID
    JOIN Brands B ON P.BrandID = B.BrandID
    WHERE B.BrandName = @BrandName 
      AND O.Status = 'Completed';
END;
DECLARE @Result DECIMAL(18,2);

-- Gọi thủ tục và truyền biến Result để nhận giá trị OUTPUT
EXEC sp_GetBrandTotalRevenue @BrandName = 'Yamaha', @TotalRevenue = @Result OUTPUT;

-- Hiển thị kết quả
SELECT N'Tổng doanh thu thương hiệu Yamaha là:' AS [Thông báo], @Result AS [Doanh Thu];
    
    -- Câu 6: Thủ tục sp_SmartProductSearch (Tìm kiếm nhạc cụ đa năng)
CREATE PROC sp_SmartProductSearch
    @Keyword NVARCHAR(100) = NULL,   -- Tìm theo tên sản phẩm hoặc thương hiệu
    @MinPrice DECIMAL(18,2) = 0,    -- Lọc giá tối thiểu (Mặc định là 0)
    @MaxPrice DECIMAL(18,2) = NULL, -- Lọc giá tối đa
    @SortType INT = 1               -- 1: Giá tăng dần, 2: Giá giảm dần
AS
BEGIN
    -- Nếu không truyền MaxPrice, hệ thống tự hiểu là lấy giá cao nhất có thể
    IF @MaxPrice IS NULL SET @MaxPrice = 999999999;

    SELECT 
        P.ProductID, 
        P.ProductName, 
        B.BrandName, 
        C.CategoryName,
        P.SalePrice,
        P.Status
    FROM Products P
    JOIN Brands B ON P.BrandID = B.BrandID
    JOIN Categories C ON P.CategoryID = C.CategoryID
    WHERE 
        (@Keyword IS NULL OR P.ProductName LIKE '%' + @Keyword + '%' OR B.BrandName LIKE '%' + @Keyword + '%')
        AND (P.SalePrice BETWEEN @MinPrice AND @MaxPrice)
    ORDER BY 
        CASE WHEN @SortType = 1 THEN P.SalePrice END ASC,
        CASE WHEN @SortType = 2 THEN P.SalePrice END DESC;
END;

EXEC sp_SmartProductSearch @Keyword = 'Guitar';
EXEC sp_SmartProductSearch @MinPrice = 10000000, @MaxPrice = 50000000, @SortType = 2;
EXEC sp_SmartProductSearch;

    -- Câu 7: Thủ tục sp_ApplyHolidayDiscount (Áp dụng giảm giá dịp lễ cho danh mục sản phẩm)
CREATE PROC sp_ApplyHolidayDiscount
    @CategoryName NVARCHAR(100), 
    @DiscountPercent INT         
AS
BEGIN
    -- 1. Khai báo biến cục bộ để lưu mã danh mục
    DECLARE @TargetCategoryID INT;
    DECLARE @DecimalDiscount DECIMAL(4,2);

    -- 2. Gán giá trị cho biến: Tìm mã danh mục từ tên truyền vào
    SELECT @TargetCategoryID = CategoryID 
    FROM Categories 
    WHERE CategoryName = @CategoryName;

    -- Kiểm tra xem danh mục có tồn tại không
    IF @TargetCategoryID IS NULL
    BEGIN
        PRINT N'Lỗi: Danh mục không tồn tại!';
        RETURN;
    END

    -- 3. Chuyển đổi phần trăm sang số thập phân (Ví dụ: 10 -> 0.10)
    SET @DecimalDiscount = CAST(@DiscountPercent AS DECIMAL(4,2)) / 100;

    -- 4. Thực hiện cập nhật giá hàng loạt
    UPDATE Products
    SET SalePrice = SalePrice * (1 - @DecimalDiscount)
    WHERE CategoryID = @TargetCategoryID;

    -- Thông báo kết quả
    PRINT N'Đã giảm giá ' + CAST(@DiscountPercent AS NVARCHAR(5)) + N'% cho tất cả sản phẩm thuộc nhóm ' + @CategoryName;
END;

-- Cách gọi thực hiện (Ví dụ giảm giá 15% cho Piano):
EXEC sp_ApplyHolidayDiscount @CategoryName = 'Piano', @DiscountPercent = 15;


     /*===================
     |  CÁC THỦ TỤC HÀM  |
     ====================*/
     -- Câu 1: Cửa hàng muốn khuyến khích khách hàng mua các sản phẩm có thời gian bảo hành dài. (PHONG)
     -- Cứ mỗi tháng bảo hành của sản phẩm sẽ tương ứng với một hệ số nhân điểm thưởng.
     -- Xây dựng thủ tục hàm fn_CalculateEarnedPoints
     -- Tính toán số điểm khách hàng nhận được từ một đơn hàng theo công thức sau:
     -- Points = (TotalAmount*(100 + VAT)/100 - DiscountAmount) / 200.000  
     -- Hệ số thanh toán: Nếu PaymentMethod là 'Transfer' hoặc 'Card', nhân thêm hệ số 1.2 (thưởng thêm 20% điểm).
CREATE FUNCTION fn_CalculateEarnedPoints (@OrderID INT)
RETURNS INT
AS BEGIN
    DECLARE @ToTalPrice DECIMAL(18,2), @Method NVARCHAR(50), @Point INT
    -- TINH TOAN TOTALPRICE VA METHOD
    SELECT 
        @ToTalPrice = (TotalAmount*(100 + VAT)/100 - DiscountAmount),
        @Method = PaymentMethod
    FROM Orders
    WHERE OrderID = @OrderID
    -- TINH DIEM CO BAN
    SET @Point =  CAST(@ToTalPrice/ 200000 AS INT);
    -- TINH DIEM THEO DIEU KIEN
    IF @Method IN (N'Transfer', N'Card')
        SET @Point = @Point*1.2;

    RETURN ISNULL(@Point, 0);
END
SELECT dbo.fn_CalculateEarnedPoints(1) AS [Điểm Tích Lũy];

    -- Câu 2: Tạo một hàm nhận vào CustomerID. Hàm sẽ trả về một bảng gồm: Mã đơn hàng, 
    -- Ngày mua, Tên sản phẩm, Số lượng, Tổng tiền món đó và Ngày hết hạn bảo hành (lấy từ bảng WarrantyCards). (PHONG)
CREATE FUNCTION fn_GetCustomerPurchaseHistory (@CustomerID INT)
RETURNS TABLE
AS
RETURN 
(
    SELECT 
        o.OrderID,
        o.OrderDate,
        oi.ProductID,
        oi.Quantity,
        (oi.Quantity * oi.UnitPrice - oi.Discount) AS ItemTotal,
        w.EndDate AS WarrantyExpiration,
        w.Status AS WarrantyStatus
    FROM Orders o
    JOIN OrderItems oi ON o.OrderID = oi.OrderID
    LEFT JOIN WarrantyCards w ON oi.OrderItemID = w.OrderItemID
    WHERE o.CustomerID = @CustomerID
);

PRINT N'>> CHI TIẾT LỊCH SỬ MUA HÀNG VÀ BẢO HÀNH:';
SELECT 
    OrderID AS [Mã ĐH],
    OrderDate AS [Ngày Mua],
    ProductID AS [Mã SP],
    ItemTotal AS [Thành Tiền],
    WarrantyExpiration AS [Ngày Hết Hạn BH],
    WarrantyStatus AS [Trạng Thái BH]
FROM dbo.fn_GetCustomerPurchaseHistory(1);

    -- Câu 3: Xây dựng hàm fn_GetWarehouseStock cho việc "Báo cáo chi tiết hàng tồn kho theo nhân viên quản lý".
    -- Hàm này nhận vào WarehouseID và trả về danh sách các sản phẩm đang có trong kho đó cùng với trạng thái 
    -- tồn kho (Dựa trên QuantityInStock và MinimumStock). (PHONG)
CREATE FUNCTION fn_GetWarehouseStock (@WarehouseID INT)
RETURNS TABLE
AS
RETURN 
(
    SELECT 
        ProductID,
        QuantityInStock,
        MinimumStock,
        CASE 
            WHEN QuantityInStock <= MinimumStock THEN N'Cần nhập hàng'
            ELSE N'Bình thường'
        END AS StockStatus,
        LastImportDate
    FROM InventoryDetails
    WHERE WarehouseID = @WarehouseID
);
-- THUC THI
SELECT 
    S.SupplierName AS [Nhà Cung Cấp],
    S.ContactPerson AS [Người Liên Hệ],
    P.ProductName AS [Sản Phẩm],
    F.QuantityInStock AS [Số Lượng Tồn],
    F.StockStatus AS [Trạng Thái]
FROM Suppliers S
JOIN Products P ON S.SupplierID = P.SupplierID
JOIN dbo.fn_GetWarehouseStock(1) F ON P.ProductID = F.ProductID
ORDER BY S.SupplierName, F.QuantityInStock ASC;
   
   -- Câu 4: Hàm fn_GetStaffSeniority - Tính thâm niên làm việc của nhân viên
CREATE FUNCTION fn_GetStaffSeniority (@EmployeeID INT)
RETURNS NVARCHAR(100)
AS
BEGIN
    DECLARE @HireDate DATE, @Seniority NVARCHAR(100);
    SELECT @HireDate = HireDate FROM Employees WHERE EmployeeID = @EmployeeID;
    
    -- Tính số năm và số tháng làm việc
    DECLARE @Years INT = DATEDIFF(YEAR, @HireDate, GETDATE());
    DECLARE @Months INT = DATEDIFF(MONTH, @HireDate, GETDATE()) % 12;
    
    SET @Seniority = CAST(@Years AS NVARCHAR(10)) + N' năm ' + CAST(@Months AS NVARCHAR(10)) + N' tháng';
    RETURN ISNULL(@Seniority, N'Không xác định');
END;

-- THỰC THI
SELECT FullName, dbo.fn_GetStaffSeniority(EmployeeID) AS [Thâm Niên] 
FROM Employees WHERE Status = 'Active';

    -- Câu 5: Hàm fn_GetDiscountByBrand - Tính % giảm giá tự động theo thương hiệu
CREATE FUNCTION fn_GetDiscountByBrand (@ProductID INT)
RETURNS DECIMAL(4,2)
AS
BEGIN
    DECLARE @BrandID INT, @Discount DECIMAL(4,2);
    SELECT @BrandID = BrandID FROM Products WHERE ProductID = @ProductID;
    
    -- Quy tắc: Fender giảm 5%, Yamaha giảm 10%, các hãng khác không giảm
    SET @Discount = CASE 
        WHEN @BrandID = (SELECT BrandID FROM Brands WHERE BrandName = 'Yamaha') THEN 0.10
        WHEN @BrandID = (SELECT BrandID FROM Brands WHERE BrandName = 'Fender') THEN 0.05
        ELSE 0.00
    END;
    
    RETURN @Discount;
END;

-- THỰC THI
SELECT ProductName, SalePrice, 
       (SalePrice * dbo.fn_GetDiscountByBrand(ProductID)) AS [Số tiền giảm]
FROM Products;

    -- Câu 6: Báo cáo hiệu suất nhập hàng và biến động giá theo Nhà cung cấp
CREATE FUNCTION fn_GetSupplierPerformanceReport (@SupplierID INT)
RETURNS TABLE
AS
RETURN 
(
    SELECT 
        S.SupplierName,
        P.ProductName,
        COUNT(POI.PurchaseOrderItemID) AS TotalImportTimes,
        AVG(POI.UnitPrice) AS AvgImportPrice, -- Giá nhập trung bình
        SUM(POI.Quantity) AS TotalQtyImported,
        MAX(PO.OrderDate) AS LastImportDate,
        -- Đánh giá tốc độ giao hàng trung bình của nhà cung cấp này
        AVG(DATEDIFF(DAY, PO.OrderDate, GETDATE())) AS DaysSinceLastOrder
    FROM Suppliers S
    JOIN PurchaseOrders PO ON S.SupplierID = PO.SupplierID
    JOIN PurchaseOrderItems POI ON PO.PurchaseOrderID = POI.PurchaseOrderID
    JOIN Products P ON POI.ProductID = P.ProductID
    WHERE S.SupplierID = @SupplierID
    GROUP BY S.SupplierName, P.ProductName
);

-- THỰC THI: Truy vấn để xem "sức khỏe" nguồn hàng từ nhà cung cấp số 1
SELECT 
    SupplierName AS [Nhà Cung Cấp],
    ProductName AS [Tên Nhạc Cụ],
    TotalQtyImported AS [Tổng Nhập],
    FORMAT(AvgImportPrice, 'N0') + ' VNĐ' AS [Giá Nhập TB],
    DaysSinceLastOrder AS [Số Ngày Cách Đơn Cuối]
FROM dbo.fn_GetSupplierPerformanceReport(1)
ORDER BY TotalQtyImported DESC;

    -- Câu 7: Phân tích hiệu quả chiến dịch Khuyến mãi (Promotion Analytics)
CREATE FUNCTION fn_GetPromotionUsageDetails (@PromotionID INT)
RETURNS TABLE
AS
RETURN 
(
    SELECT 
        Pr.PromotionName,
        O.OrderID,
        C.CustomerName,
        O.TotalAmount AS OriginalAmount,
        O.DiscountAmount AS DiscountGiven,
        (O.TotalAmount - O.DiscountAmount) AS FinalRevenue,
        O.OrderDate
    FROM Promotions Pr
    JOIN Orders O ON O.TotalAmount >= Pr.DiscountValue -- Giả định logic áp dụng dựa trên giá trị
    JOIN Customers C ON O.CustomerID = C.CustomerID
    WHERE Pr.PromotionID = @PromotionID AND O.Status = 'completed'
);

-- THỰC THI: Báo cáo kết quả của chương trình khuyến mãi 'SALE HÈ'
SELECT 
    PromotionName AS [Chiến Dịch],
    CustomerName AS [Khách Hàng],
    FORMAT(OriginalAmount, 'N0') AS [Giá Gốc],
    FORMAT(DiscountGiven, 'N0') AS [Số Tiền Giảm],
    OrderDate AS [Ngày Giao Dịch]
FROM dbo.fn_GetPromotionUsageDetails(1)
ORDER BY DiscountGiven DESC;

    -- Câu 8: Báo cáo rủi ro và tình trạng Bảo hành (Warranty Risk Report)
CREATE FUNCTION fn_GetWarrantyRiskReport (@MonthsWarning INT)
RETURNS TABLE
AS
RETURN 
(
    SELECT 
        C.CustomerName,
        C.Phone,
        P.ProductName,
        W.EndDate AS ExpiryDate,
        DATEDIFF(DAY, GETDATE(), W.EndDate) AS DaysToExpiry,
        CASE 
            WHEN GETDATE() > W.EndDate THEN N'Đã hết hạn'
            WHEN DATEDIFF(DAY, GETDATE(), W.EndDate) <= 30 THEN N'Nguy cơ (Dưới 1 tháng)'
            ELSE N'An toàn'
        END AS RiskLevel
    FROM WarrantyCards W
    JOIN Customers C ON W.CustomerID = C.CustomerID
    JOIN OrderItems OI ON W.OrderItemID = OI.OrderItemID
    JOIN Products P ON OI.ProductID = P.ProductID
    WHERE W.Status <> 'cancelled'
      AND DATEDIFF(MONTH, GETDATE(), W.EndDate) <= @MonthsWarning
);

-- THỰC THI: Tìm khách hàng có sản phẩm sắp hết hạn trong 2 tháng tới để CSKH
SELECT 
    CustomerName AS [Khách Hàng],
    Phone AS [SĐT],
    ProductName AS [Sản Phẩm],
    ExpiryDate AS [Ngày Hết Hạn],
    RiskLevel AS [Mức Độ Rủi Ro]
FROM dbo.fn_GetWarrantyRiskReport(2)
ORDER BY ExpiryDate ASC;

    /*============
     |  TRIGGER  |
     ============*/
    -- Câu 1: Tạo 1 trigger tr_UpdateTotalAmount khi bạn thêm, xóa hoặc sửa một món hàng trong OrderItems, 
    -- tổng tiền trong bảng Orders phải Tự động cập nhật. (PHONG)
IF EXISTS (SELECT 1 FROM SYS.objects WHERE NAME = 'tr_UpdateTotalAmount')
BEGIN 
    DROP TRIGGER tr_UpdateTotalAmount
END
GO
CREATE TRIGGER tr_UpdateTotalAmount ON OrderItems
AFTER INSERT, UPDATE, DELETE
AS BEGIN
    UPDATE Orders
    SET TotalAmount = (SELECT SUM(Quantity * UnitPrice - Discount) 
                       FROM OrderItems AS OI
                       WHERE OI.OrderID = Orders.OrderID)
    WHERE OrderID IN (SELECT OrderID FROM inserted UNION SELECT OrderID FROM deleted);
END
--TEST
INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice, Discount, WarrantyMonths)
VALUES (1, 10, 2, 500000, 50000, 12);

DELETE FROM OrderItems 
WHERE OrderID = 1 AND ProductID = 10;
-- Kiểm tra kết quả
SELECT OrderID, TotalAmount FROM Orders WHERE OrderID = 1;

    -- Câu 2: Tạo 1 trigger tr_Orders_CheckStock kiểm tra đơn hàng khi status từ pending -> completed 
    -- có bị quá số lượng hàng tồn kho hay không. (PHONG)
IF EXISTS (SELECT 1 FROM SYS.objects WHERE NAME = 'tr_Orders_CheckStock') 
BEGIN
    DROP TRIGGER tr_Orders_CheckStock
END
GO
CREATE TRIGGER tr_Orders_CheckStock ON Orders
AFTER UPDATE
AS BEGIN
    IF EXISTS (SELECT 1 FROM inserted AS I JOIN deleted AS D ON I.OrderID = D.OrderID
               WHERE I.Status = 'Completed' AND D.Status = 'Pending')
    BEGIN
        IF EXISTS (
            SELECT 1 
            FROM (
                SELECT OI.ProductID, SUM(OI.Quantity) AS TotalQlt
                FROM OrderItems AS OI JOIN inserted as I ON I.OrderID = OI.OrderID
                WHERE I.Status = 'Completed'
                GROUP BY OI.ProductID
            ) as TMP join InventoryDetails as ID on ID.ProductID = TMP.ProductID
            WHERE ID.QuantityInStock < TMP.TotalQlt 
        )
        BEGIN
            RAISERROR (N'Lỗi: Không đủ tồn kho để hoàn tất đơn hàng!', 16, 1);
            ROLLBACK TRANSACTION;
        END
    END
END

UPDATE Orders
set Status = 'Completed'
where OrderID = 24

    -- Câu 3: Tạo 1 trigger tr_Orders_SubtractStock khi so luong trong kho đủ
    -- Thực hiện trừ đi số lượng hàng trong kho khi status từ pending -> completed
    -- và tương tự tạo 1 trigger tr_Orders_RestoreStock khi hoàn trả lại hàng
    -- tức là khách hàng hoàn trả lại sản phẩm khi status từ completed -> cancelled 

-- TRIGGER 1
IF EXISTS (SELECT 1 FROM SYS.objects WHERE NAME = 'tr_Orders_SubtractStock') 
BEGIN
    DROP TRIGGER tr_Orders_SubtractStock
END
GO
CREATE TRIGGER tr_Orders_SubtractStock ON Orders
AFTER UPDATE
AS BEGIN
    IF EXISTS (SELECT 1 FROM inserted AS I JOIN deleted AS D ON I.OrderID = D.OrderID
               WHERE I.Status = 'Completed' AND D.Status = 'Pending')
    BEGIN
        UPDATE ID
        SET ID.QuantityInStock = ID.QuantityInStock - TMP.TotalQty,
            ID.LastImportDate = GETDATE()
        FROM InventoryDetails AS ID
        JOIN (
            SELECT oi.ProductID, SUM(oi.Quantity) AS TotalQty
            FROM OrderItems oi
            JOIN inserted i ON oi.OrderID = i.OrderID
            WHERE i.Status = 'Completed'
            GROUP BY oi.ProductID
        ) AS TMP ON TMP.ProductID = ID.ProductID
        PRINT N'Hệ thống: Đã cập nhật trừ tồn kho thành công.';
    END
END
-- TEST
UPDATE Orders
set Status = 'Completed'
where OrderID = 16

-- TRIGGER 2
IF EXISTS (SELECT 1 FROM SYS.objects WHERE NAME = 'trg_Orders_RestoreStock') 
BEGIN
    DROP TRIGGER trg_Orders_RestoreStock
END
GO
CREATE TRIGGER trg_Orders_RestoreStock ON Orders
AFTER UPDATE
AS
BEGIN
IF EXISTS (SELECT 1 FROM inserted i JOIN deleted d ON i.OrderID = d.OrderID 
               WHERE d.Status = 'Completed' AND i.Status = 'Cancelled')
    BEGIN
        UPDATE ID
        SET ID.QuantityInStock = ID.QuantityInStock + TMP.TotalQty
        FROM InventoryDetails ID
        JOIN (
            SELECT oi.ProductID, SUM(oi.Quantity) AS TotalQty
            FROM OrderItems oi
            JOIN inserted i ON oi.OrderID = i.OrderID
            WHERE i.Status = 'Cancelled'
            GROUP BY oi.ProductID
        ) AS TMP ON ID.ProductID = TMP.ProductID;

        PRINT N'Hệ thống: Đã hoàn lại số lượng vào kho.';
    END
END;
-- TEST
UPDATE Orders
set Status = 'Cancelled'
where OrderID = 16

    -- Câu 4: Sau khi cập nhật kho, nếu sản phẩm nào có QuantityInStock nhỏ hơn hoặc bằng MinimumStock, 
    -- hệ thống sẽ đưa ra lời nhắc để nhân viên biết và lên kế hoạch nhập hàng. (PHONG)
IF EXISTS (SELECT 1 FROM SYS.objects WHERE NAME = 'tr_Warning_Low_Stock')
BEGIN
    DROP TRIGGER tr_Warning_Low_Stock
END
GO
CREATE TRIGGER tr_Warning_Low_Stock ON InventoryDetails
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
SET Quantity = 4
WHERE ProductID = 1
UPDATE Orders 
set Status = 'completed'
where OrderID = 1

    -- Câu 5: Từ bảng AuditLog tạo Trigger trên bảng Product, Employee, Orders, Customer, InventoryDetail, Suppliers. (PHONG)
    -- 1. Nhóm Quản lý Danh mục (Sản phẩm & Nhà cung cấp)
IF EXISTS (SELECT 1 FROM SYS.objects WHERE NAME = 'tr_Products_AuditAll')
BEGIN
    DROP TRIGGER tr_Products_AuditAll
END
GO
CREATE TRIGGER tr_Products_AuditAll ON Products
AFTER UPDATE, INSERT, DELETE
AS BEGIN
    DECLARE @IP VARCHAR(50) = CAST(CONNECTIONPROPERTY('client_net_address') AS VARCHAR(50));
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted) -- UPDATE
    BEGIN
        INSERT INTO Audit_Log(ModuleName, TableName, OperationType, RecordID, OldValues, NewValues, ActionStatus, ChangedBy, ChangedAt, IPAddress)
        SELECT N'Catalog', N'Products', N'UPDATE', i.ProductID, (SELECT d.* FOR JSON PATH, WITHOUT_ARRAY_WRAPPER), (SELECT i.* FOR JSON PATH, WITHOUT_ARRAY_WRAPPER), 'Success', SYSTEM_USER, GETDATE(), @IP FROM inserted i JOIN deleted d ON i.ProductID = d.ProductID
    END
    ELSE IF EXISTS (SELECT 1 FROM inserted) -- INSERT
    BEGIN
        INSERT INTO Audit_Log (ModuleName, TableName, OperationType, RecordID, NewValues, ActionStatus, ChangedBy, ChangedAt, IPAddress)
        SELECT N'Catalog', 'Products', 'INSERT', i.ProductID, (SELECT i.* FOR JSON PATH, WITHOUT_ARRAY_WRAPPER), 'Success', SYSTEM_USER, GETDATE(), @IP FROM inserted i;
    END
    ELSE
    BEGIN
        INSERT INTO Audit_Log (ModuleName, TableName, OperationType, RecordID, OldValues, ActionStatus, ChangedBy, ChangedAt, IPAddress)
        SELECT N'Catalog', 'Products', 'DELETE', d.ProductID, (SELECT d.* FOR JSON PATH, WITHOUT_ARRAY_WRAPPER), 'Success', SYSTEM_USER, GETDATE(), @IP FROM deleted d;
    END
END
UPDATE Products 
SET SalePrice = 50000000 
WHERE ProductID = 1;
SELECT * FROM Audit_Log
    
    -- 2. Nhóm Quản lý Kho hàng (Warehouses & InventoryDetails)
IF EXISTS (SELECT 1 FROM SYS.objects WHERE NAME = 'tr_Inventory_AuditAll')
BEGIN
    DROP TRIGGER tr_Inventory_AuditAll
END
GO
CREATE TRIGGER tr_Inventory_AuditAll
ON InventoryDetails
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO Audit_Log (ModuleName, TableName, OperationType, RecordID, OldValues, NewValues, ActionStatus, ChangedBy, ChangedAt, IPAddress, Note)
    SELECT 
        N'Inventory', 'InventoryDetails', 'STOCK_ADJUST', i.ProductID,
        N'Qty: ' + CAST(d.QuantityInStock AS NVARCHAR), N'Qty: ' + CAST(i.QuantityInStock AS NVARCHAR),
        'Success', SYSTEM_USER, GETDATE(), CAST(CONNECTIONPROPERTY('client_net_address') AS VARCHAR(50)),
        N'Thay đổi tồn kho tại kho ID: ' + CAST(i.WarehouseID AS NVARCHAR)
    FROM inserted i JOIN deleted d ON i.ProductID = d.ProductID AND i.WarehouseID = d.WarehouseID
    WHERE i.QuantityInStock <> d.QuantityInStock;
END;
update InventoryDetails
set QuantityInStock = 22
where ProductID = 1
select * from Audit_Log

    -- 3. Nhóm Quản lý Giao dịch (Orders & OrderItems)
IF EXISTS (SELECT 1 FROM SYS.objects WHERE NAME = 'tr_Orders_Audit')
BEGIN
    DROP TRIGGER tr_Orders_Audit
END
GO
CREATE TRIGGER tr_Orders_Audit
ON Orders
AFTER UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @IP VARCHAR(50) = CAST(CONNECTIONPROPERTY('client_net_address') AS VARCHAR(50));
    DECLARE @StatusSuccess NVARCHAR(20) = 'Success'; 

    -- TRƯỜNG HỢP UPDATE 
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO Audit_Log (ModuleName, TableName, OperationType, RecordID, OldValues, NewValues, ActionStatus, ChangedBy, ChangedAt, IPAddress, Note)
        SELECT 
            N'Order Management', 'Orders', 'UPDATE', i.OrderID,
            (SELECT d.Status, d.TotalAmount FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
            (SELECT i.Status, i.TotalAmount FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
            @StatusSuccess, SYSTEM_USER, GETDATE(), @IP,
            N'Cập nhật đơn hàng ID' + CAST(i.OrderID AS NVARCHAR)
        FROM inserted i
        JOIN deleted d ON i.OrderID = d.OrderID
        WHERE i.Status <> d.Status OR i.TotalAmount <> d.TotalAmount;
    END

    -- TRƯỜNG HỢP DELETE 
    IF NOT EXISTS (SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO Audit_Log (ModuleName, TableName, OperationType, RecordID, OldValues, ActionStatus, ChangedBy, ChangedAt, IPAddress, Note)
        SELECT 
            N'Order Management', 'Orders', 'DELETE', d.OrderID,
            (SELECT d.* FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
            @StatusSuccess, SYSTEM_USER, GETDATE(), @IP, N'Xóa đơn hàng khỏi hệ thống'
        FROM deleted d;
    END
END;

    -- orderitems
IF EXISTS (SELECT 1 FROM SYS.objects WHERE NAME = 'tr_OrderItems_Audit')
BEGIN
    DROP TRIGGER tr_OrderItems_Audit
END
GO
CREATE TRIGGER tr_OrderItems_Audit
ON OrderItems
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @IP VARCHAR(50) = CAST(CONNECTIONPROPERTY('client_net_address') AS VARCHAR(50));
    DECLARE @StatusSuccess NVARCHAR(20) = 'Success';

    -- TRƯỜNG HỢP INSERT 
    IF EXISTS(SELECT 1 FROM inserted) AND NOT EXISTS(SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO Audit_Log (ModuleName, TableName, OperationType, RecordID, NewValues, ActionStatus, ChangedBy, ChangedAt, IPAddress, Note)
        SELECT 
            N'Order Detail', 'OrderItems', 'INSERT_ITEM', i.OrderID,
            (SELECT i.ProductID, i.Quantity, i.UnitPrice FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
            @StatusSuccess, SYSTEM_USER, GETDATE(), @IP, 
            N'Thêm sản phẩm ID ' + CAST(i.ProductID AS NVARCHAR) + N' vào đơn hàng'
        FROM inserted i;
    END

    -- TRƯỜNG HỢP UPDATE 
    IF EXISTS(SELECT 1 FROM inserted) AND EXISTS(SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO Audit_Log (ModuleName, TableName, OperationType, RecordID, OldValues, NewValues, ActionStatus, ChangedBy, ChangedAt, IPAddress, Note)
        SELECT 
            N'Order Detail', 'OrderItems', 'UPDATE_ITEM', i.OrderID,
            (SELECT d.Quantity, d.UnitPrice FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
            (SELECT i.Quantity, i.UnitPrice FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
            @StatusSuccess, SYSTEM_USER, GETDATE(), @IP,
            N'Sửa số lượng/giá sản phẩm ID ' + CAST(i.ProductID AS NVARCHAR)
        FROM inserted i
        JOIN deleted d ON i.OrderID = d.OrderID AND i.ProductID = d.ProductID
        WHERE i.Quantity <> d.Quantity OR i.UnitPrice <> d.UnitPrice;
    END

    -- TRƯỜNG HỢP DELETE 
    IF NOT EXISTS(SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO Audit_Log (ModuleName, TableName, OperationType, RecordID, OldValues, ActionStatus, ChangedBy, ChangedAt, IPAddress, Note)
        SELECT 
            N'Order Detail', 'OrderItems', 'DELETE_ITEM', d.OrderID,
            (SELECT d.ProductID, d.Quantity FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
            @StatusSuccess, SYSTEM_USER, GETDATE(), @IP, 
            N'Xóa sản phẩm ID ' + CAST(d.ProductID AS NVARCHAR) + N' khỏi đơn hàng'
        FROM deleted d;
    END
END;

    -- 4. Nhóm Quản lý Nhân sự & Khách hàng (Employees & Customers)
IF EXISTS (SELECT 1 FROM SYS.objects WHERE NAME = 'trg_Employees_AuditAll')
BEGIN
    DROP TRIGGER trg_Employees_AuditAll
END
GO
CREATE TRIGGER trg_Employees_AuditAll
ON Employees
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @IP VARCHAR(50) = CAST(CONNECTIONPROPERTY('client_net_address') AS VARCHAR(50));
    DECLARE @StatusSuccess NVARCHAR(20) = 'Success'; -- Đảm bảo khớp với CHECK constraint

    -- TRƯỜNG HỢP INSERT: Thêm nhân viên mới
    IF EXISTS(SELECT 1 FROM inserted) AND NOT EXISTS(SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO Audit_Log (ModuleName, TableName, OperationType, RecordID, NewValues, ActionStatus, ChangedBy, ChangedAt, IPAddress, Note)
        SELECT 
            N'HR Management', 'Employees', 'INSERT', i.EmployeeID,
            (SELECT i.FullName, i.Position, i.Salary FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
            @StatusSuccess, SYSTEM_USER, GETDATE(), @IP, N'Thêm mới nhân viên: ' + i.FullName
        FROM inserted i;
    END

    -- TRƯỜNG HỢP UPDATE: Thay đổi lương hoặc chức vụ
    IF EXISTS(SELECT 1 FROM inserted) AND EXISTS(SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO Audit_Log (ModuleName, TableName, OperationType, RecordID, OldValues, NewValues, ActionStatus, ChangedBy, ChangedAt, IPAddress, Note)
        SELECT 
            N'HR Management', 'Employees', 'UPDATE', i.EmployeeID,
            (SELECT d.Position, d.Salary FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
            (SELECT i.Position, i.Salary FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
            @StatusSuccess, SYSTEM_USER, GETDATE(), @IP,
            N'Cập nhật thông tin nhân viên: ' + i.FullName
        FROM inserted i
        JOIN deleted d ON i.EmployeeID = d.EmployeeID
        WHERE i.Salary <> d.Salary OR i.Position <> d.Position; -- Chỉ ghi log nếu thông tin quan trọng thay đổi
    END

    -- TRƯỜNG HỢP DELETE: Xóa nhân viên
    IF NOT EXISTS(SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO Audit_Log (ModuleName, TableName, OperationType, RecordID, OldValues, ActionStatus, ChangedBy, ChangedAt, IPAddress, Note)
        SELECT 
            N'HR Management', 'Employees', 'DELETE', d.EmployeeID,
            (SELECT d.FullName, d.Position FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
            @StatusSuccess, SYSTEM_USER, GETDATE(), @IP, N'Xóa nhân viên khỏi hệ thống'
        FROM deleted d;
    END
END;

IF EXISTS (SELECT 1 FROM SYS.objects WHERE NAME = 'tr_Customers_AuditAll')
BEGIN
    DROP TRIGGER tr_Customers_AuditAll
END
GO
CREATE TRIGGER tr_Customers_AuditAll
ON Customers
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @IP VARCHAR(50) = CAST(CONNECTIONPROPERTY('client_net_address') AS VARCHAR(50));
    DECLARE @StatusSuccess NVARCHAR(20) = 'Success';

    -- TRƯỜNG HỢP INSERT: Khách hàng đăng ký mới
    IF EXISTS(SELECT 1 FROM inserted) AND NOT EXISTS(SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO Audit_Log (ModuleName, TableName, OperationType, RecordID, NewValues, ActionStatus, ChangedBy, ChangedAt, IPAddress, Note)
        SELECT 
            N'CRM', 'Customers', 'INSERT', i.CustomerID,
            (SELECT i.CustomerName, i.Phone, i.Email FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
            @StatusSuccess, SYSTEM_USER, GETDATE(), @IP, N'Khách hàng mới đăng ký'
        FROM inserted i;
    END

    -- TRƯỜNG HỢP UPDATE: Thay đổi thông tin liên lạc
    IF EXISTS(SELECT 1 FROM inserted) AND EXISTS(SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO Audit_Log (ModuleName, TableName, OperationType, RecordID, OldValues, NewValues, ActionStatus, ChangedBy, ChangedAt, IPAddress, Note)
        SELECT 
            N'CRM', 'Customers', 'UPDATE', i.CustomerID,
            (SELECT d.Phone, d.Email FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
            (SELECT i.Phone, i.Email FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
            @StatusSuccess, SYSTEM_USER, GETDATE(), @IP,
            N'Cập nhật thông tin liên hệ khách hàng'
        FROM inserted i
        JOIN deleted d ON i.CustomerID = d.CustomerID
        WHERE i.Phone <> d.Phone OR i.Email <> d.Email;
    END

    -- TRƯỜNG HỢP DELETE: Xóa thông tin khách hàng
    IF NOT EXISTS(SELECT 1 FROM inserted)
    BEGIN
        INSERT INTO Audit_Log (ModuleName, TableName, OperationType, RecordID, OldValues, ActionStatus, ChangedBy, ChangedAt, IPAddress, Note)
        SELECT 
            N'CRM', 'Customers', 'DELETE', d.CustomerID,
            (SELECT d.CustomerName FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
            @StatusSuccess, SYSTEM_USER, GETDATE(), @IP, N'Xóa hồ sơ khách hàng'
        FROM deleted d;
    END
END;

    -- trigger cho nha cung cap
IF EXISTS (SELECT 1 FROM SYS.objects WHERE NAME = 'tr_AuditSuppliers')
BEGIN
    DROP TRIGGER tr_AuditSuppliers
END
GO
CREATE TRIGGER tr_AuditSuppliers
ON Suppliers
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Action NVARCHAR(20);
    DECLARE @LogNote NVARCHAR(MAX);

    -- 1. Xác định loại thao tác (OperationType)
    IF EXISTS (SELECT * FROM inserted) AND NOT EXISTS (SELECT * FROM deleted)
        SET @Action = 'INSERT';
    ELSE IF EXISTS (SELECT * FROM inserted) AND EXISTS (SELECT * FROM deleted)
        SET @Action = 'UPDATE';
    ELSE
        SET @Action = 'DELETE';

    -- 2. Ghi nhật ký chi tiết
    INSERT INTO Audit_Log (
        ModuleName, 
        TableName, 
        OperationType, 
        RecordID, 
        OldValues, 
        NewValues, 
        ActionStatus, 
        ChangedBy, 
        ChangedAt, 
        Note
    )
    SELECT 
        N'Supplier Management', -- Module quản lý nhà cung cấp
        'Suppliers', 
        @Action,
        ISNULL(i.SupplierID, d.SupplierID),
        -- Lưu giá trị cũ (chỉ có khi Update hoặc Delete)
        CASE WHEN @Action IN ('UPDATE', 'DELETE') 
             THEN (SELECT d.* FOR JSON PATH, WITHOUT_ARRAY_WRAPPER) 
             ELSE NULL END,
        -- Lưu giá trị mới (chỉ có khi Insert hoặc Update)
        CASE WHEN @Action IN ('INSERT', 'UPDATE') 
             THEN (SELECT i.* FOR JSON PATH, WITHOUT_ARRAY_WRAPPER) 
             ELSE NULL END,
        'Success',
        SUSER_SNAME(), -- Tên người dùng hệ thống
        GETDATE(),
        N'Thực hiện thao tác ' + @Action + N' trên nhà cung cấp'
    FROM inserted i
    FULL OUTER JOIN deleted d ON i.SupplierID = d.SupplierID;
END;

---------------------------------------------------------------------------------------------------------------
    /*======================
     | PHÂN CẤP NGƯỜI DÙNG |
     ======================*/
    -- Câu 1: Tạo Login cho Admin phân cấp toàn quyền sử dụng. (PHONG)
CREATE LOGIN admin_nam WITH PASSWORD = 'Pass123!'
CREATE USER User_Nam FOR LOGIN admin_nam;
ALTER ROLE db_owner ADD MEMBER User_Nam;
    
    -- Câu 2: Tạo login cho ke toan truong (PHONG)
CREATE LOGIN thuy_ke_toan WITH PASSWORD = 'Thuy2024@'
CREATE USER User_Thuy FOR LOGIN thuy_ke_toan;
GRANT SELECT, INSERT, UPDATE ON Orders TO User_Thuy;
GRANT SELECT, INSERT, UPDATE ON OrderItems TO User_Thuy;
GRANT SELECT, INSERT, UPDATE ON Customers TO User_Thuy;
GRANT SELECT, UPDATE(Salary) ON Employees TO User_Thuy;
GRANT SELECT ON Products TO User_Thuy;
GRANT SELECT ON InventoryDetails TO User_Thuy;
DENY UPDATE, INSERT, DELETE ON InventoryDetails TO User_Thuy;
-- Chặn quyền XÓA đơn hàng (Chỉ được phép cập nhật trạng thái hoặc hủy)
DENY DELETE ON Orders TO User_Thuy;
-- QUAN TRỌNG: Chặn quyền chỉnh sửa hoặc xóa bảng Audit_Log
-- Kế toán không được phép xóa dấu vết hành động của chính mình
DENY UPDATE, DELETE ON Audit_Log TO User_Thuy;

    -- Câu 3: Tạo Login cho Trưởng phòng Kinh doanh (Huy)
CREATE LOGIN quan_sale WITH PASSWORD = 'Quan789!';
Go
CREATE USER User_Quan FOR LOGIN quan_sale;
GO

-- 1. QUYỀN QUẢN LÝ BÁN HÀNG
-- Được tạo, xem và cập nhật hóa đơn bán hàng
GRANT SELECT, INSERT, UPDATE ON Orders TO User_Quan;
GRANT SELECT, INSERT, UPDATE ON OrderItems TO User_Quan;

-- 2. QUYỀN QUẢN LÝ KHÁCH HÀNG
-- Được xem và cập nhật thông tin khách hàng
GRANT SELECT, INSERT, UPDATE ON Customers TO User_Quan;

-- 3. QUYỀN XEM SẢN PHẨM
-- Được xem toàn bộ sản phẩm để quản lý doanh số
GRANT SELECT ON Products TO User_Quan;
GRANT SELECT ON Brands TO User_Quan;
GRANT SELECT ON Categories TO User_Quan;
GRANT SELECT ON InstrumentTypes TO User_Quan;

-- 4. QUYỀN XEM THỐNG KÊ DOANH THU

GRANT SELECT ON Promotions TO User_Quan;

-- 5. CÁC ĐIỀU KHOẢN BẢO MẬT

-- Không được xóa hóa đơn
DENY DELETE ON Orders TO User_Quan;
DENY DELETE ON OrderItems TO User_Quan;

-- Không được sửa thông tin sản phẩm
DENY INSERT, UPDATE, DELETE ON Products TO User_Quan;

-- Không được thao tác kho hàng
DENY INSERT, UPDATE, DELETE ON InventoryDetails TO User_Quan;
DENY INSERT, UPDATE, DELETE ON Warehouses TO User_Quan;
DENY INSERT, UPDATE, DELETE ON PurchaseOrders TO User_Quan;
DENY INSERT, UPDATE, DELETE ON PurchaseOrderItems TO User_Quan;

-- Không được truy cập dữ liệu lương nhân viên
DENY SELECT ON Employees TO User_Quan;

-- Không được sửa/xóa nhật ký hệ thống
DENY UPDATE, DELETE ON Audit_Log TO User_Quan;

-- KIỂM TRA QUYỀN CỦA TRƯỞNG PHÒNG KINH DOANH
SELECT USER_NAME() AS [User_Hien_Tai],
       SUSER_SNAME() AS [Login_He_Thong];

EXECUTE AS USER = 'User_Quan';

-- Thử nghiệm: xem danh sách hóa đơn
SELECT * FROM Orders;

-- Thử nghiệm: xem danh sách khách hàng
SELECT * FROM Customers;

-- Thử nghiệm: không được xóa sản phẩm
-- DELETE FROM Products WHERE ProductID = 1;

-- Thử nghiệm: không được xem bảng nhân viên
-- SELECT * FROM Employees;
REVERT;
GO

    -- Câu 4: Tạo Login cho Quản lý kho tổng (Huy)
CREATE LOGIN duc_kho WITH PASSWORD = 'DucKho123';
GO
CREATE USER User_Duc FOR LOGIN duc_kho;
GO

-- 1. QUYỀN QUẢN LÝ KHO VÀ HÀNG HÓA (Toàn quyền trên các bảng liên quan đến kho)
GRANT SELECT, INSERT, UPDATE, DELETE ON InventoryDetails TO User_Duc;
GRANT SELECT, INSERT, UPDATE, DELETE ON Warehouses TO User_Duc;
GRANT SELECT, INSERT, UPDATE, DELETE ON PurchaseOrders TO User_Duc;
GRANT SELECT, INSERT, UPDATE, DELETE ON PurchaseOrderItems TO User_Duc;

-- 2. QUYỀN QUẢN LÝ SẢN PHẨM VÀ NHÀ CUNG CẤP
GRANT SELECT, INSERT, UPDATE ON Products TO User_Duc;
GRANT SELECT, INSERT, UPDATE ON Suppliers TO User_Duc;
GRANT SELECT ON Brands TO User_Duc;
GRANT SELECT ON Categories TO User_Duc;
GRANT SELECT ON InstrumentTypes TO User_Duc;

-- 3. QUYỀN HẠN CHẾ (Để hỗ trợ việc xuất kho, nhưng không cho sửa đơn bán hàng)
GRANT SELECT ON Orders TO User_Duc;
GRANT SELECT ON OrderItems TO User_Duc;

-- 4. CÁC ĐIỀU KHOẢN BẢO MẬT (Chặn quyền truy cập nhạy cảm)
-- Chặn xem thông tin lương và nhân sự
DENY SELECT, INSERT, UPDATE, DELETE ON Employees TO User_Duc;
-- Chặn sửa/xóa nhật ký hệ thống
DENY UPDATE, DELETE ON Audit_Log TO User_Duc;

-- KIỂM TRA QUYỀN CỦA QUẢN LÝ KHO
SELECT USER_NAME() AS [User_Hien_Tai], SUSER_SNAME() AS [Login_He_Thong];

EXECUTE AS USER = 'User_Duc';
-- Thử nghiệm: Kiểm tra xem có thể xem danh sách tồn kho không
SELECT * FROM InventoryDetails;

-- Thử nghiệm: Thêm một nhà cung cấp mới (Quyền hợp lệ)
INSERT INTO Suppliers (SupplierName, ContactPerson) VALUES (N'Nhà cung cấp Yamaha Japan', N'Nguyễn Văn B');

REVERT;
GO

    -- Câu 5: Tạo Login cho Nhân viên Kho (Huy)
CREATE LOGIN dung_kho_hcm WITH PASSWORD = 'DungKho88';
CREATE USER User_Dung FOR LOGIN dung_kho_hcm;

-- Quyền quản lý danh mục sản phẩm và nhà cung cấp
GRANT SELECT, INSERT, UPDATE ON Products TO User_Dung;
GRANT SELECT, INSERT, UPDATE ON Suppliers TO User_Dung;
GRANT SELECT ON Brands TO User_Dung;
GRANT SELECT ON Categories TO User_Dung;

-- Quyền quản lý kho và nhập hàng
GRANT SELECT, INSERT, UPDATE ON Warehouses TO User_Dung;
GRANT SELECT, INSERT, UPDATE ON InventoryDetails TO User_Dung;
GRANT SELECT, INSERT, UPDATE ON PurchaseOrders TO User_Dung;
GRANT SELECT, INSERT, UPDATE ON PurchaseOrderItems TO User_Dung;

-- Các hạn chế bảo mật
DENY SELECT ON Orders TO User_Dung; -- Không xem được hóa đơn bán lẻ
DENY SELECT ON Customers TO User_Dung; -- Bảo mật thông tin khách hàng
DENY SELECT ON Employees TO User_Dung; -- Không xem thông tin lương
DENY UPDATE, DELETE ON Audit_Log TO User_Dung; -- Không được xóa dấu vết hệ thống


--------------------------------------- END -----------------------------------------------------------------
SELECT USER_NAME() AS [User_Hien_Tai], SUSER_SNAME() AS [Login_He_Thong];

EXECUTE AS USER = 'User_Nam';
update InventoryDetails
set QuantityInStock = 25
where ProductID = 12
select * from Audit_Log

REVERT;
go

