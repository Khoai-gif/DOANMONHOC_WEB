CREATE DATABASE QLNSCTABC ON PRIMARY 
(
NAME = QLNSCONGTYXDDATA,
FILENAME = 'D:\HQTCSDL\DOANHQTCSDL1\QLNSCONGTYXDDATA.MDF',
SIZE = 4MB,
MAXSIZE = UNLIMITED,
FILEGROWTH = 2MB
)
LOG ON 
(
NAME = QLNSCONGTYXDLOG,
FILENAME = 'D:\HQTCSDL\DOANHQTCSDL1\QLNSCONGTYXDLOG.LDF',
SIZE = 2MB,
MAXSIZE = UNLIMITED,
FILEGROWTH = 1MB
);
GO


USE QLNSCTABC;
GO


--   1. TỔ CHỨC – NHÂN SỰ

-- 1.1 Phòng ban
CREATE TABLE PHONGBAN (
    MAPB VARCHAR(10) PRIMARY KEY,
    TENPB NVARCHAR(100),
    TRUONGPHONG VARCHAR(10) NULL,
    SOLUONGNV INT DEFAULT 0
);

-- 1.2 Chức vụ
CREATE TABLE CHUCVU (
    MACV VARCHAR(10) PRIMARY KEY,
    TENCV NVARCHAR(100),
    PHUCAP MONEY DEFAULT 0
);

-- 1.3 Nhân viên
CREATE TABLE NHANVIEN (
    MANV VARCHAR(10) PRIMARY KEY,
    HOTEN NVARCHAR(100),
    GIOITINH NVARCHAR(10),
    NGAYSINH DATE,
    SDT VARCHAR(10),
    EMAIL VARCHAR(100),
    DIACHI NVARCHAR(200),
    MAPB VARCHAR(10),
    MACV VARCHAR(10),
    TRINHDO NVARCHAR(50),
    NGAYVAOLAM DATE,
    LUONGCB MONEY,
    TRANGTHAI NVARCHAR(20),
    LoaiNV NVARCHAR(20) DEFAULT N'Full-time',
    FOREIGN KEY (MAPB) REFERENCES PHONGBAN(MAPB),
    FOREIGN KEY (MACV) REFERENCES CHUCVU(MACV)
);

-- 1.4 Nhân thân
CREATE TABLE NHANTHAN (
    MANV VARCHAR(10),
    HOTEN NVARCHAR(100),
    QUANHE NVARCHAR(50),
    NAMSINH INT,
    SDT VARCHAR(15),
    DIACHI NVARCHAR(200),
    NGHENGHIEP NVARCHAR(100),
    GHICHU NVARCHAR(200),
    FOREIGN KEY (MANV) REFERENCES NHANVIEN(MANV)
);

/* ======================================
   2. NĂNG LỰC – TRÌNH ĐỘ – BẰNG CẤP
   ====================================== */

-- 2.1 Danh mục kỹ năng
CREATE TABLE KYNANG (
    MAKN VARCHAR(10) PRIMARY KEY,
    TENKN NVARCHAR(100)
);

CREATE TABLE YEUCAU_KYNANG (
    MACV VARCHAR(10) NOT NULL,
    MAKN VARCHAR(10) NOT NULL,
    MUCDO INT NOT NULL CHECK (MUCDO IN (1, 2, 3)), 

    PRIMARY KEY (MACV, MAKN),
    FOREIGN KEY (MACV) REFERENCES CHUCVU(MACV),
    FOREIGN KEY (MAKN) REFERENCES KYNANG(MAKN)
);

-- 2.2 Đánh giá kỹ năng nhân viên
--- CHX CHÈN --  
CREATE TABLE DANHGIANV (
    MANV VARCHAR(10),
    MAKN VARCHAR(10),
    MUCDO NVARCHAR(20),
    PRIMARY KEY (MANV, MAKN),
    FOREIGN KEY (MANV) REFERENCES NHANVIEN(MANV),
    FOREIGN KEY (MAKN) REFERENCES KYNANG(MAKN)
);

-- 2.3 Danh mục bằng cấp
CREATE TABLE BANGCAP (
    MABC VARCHAR(10) PRIMARY KEY,
    TENBC NVARCHAR(100)
);

-- 2.4 Bằng cấp nhân viên

CREATE TABLE BANGCAPNV (
    MANV VARCHAR(10),
    MABC VARCHAR(10),
    NGAYCAP DATE,
    PRIMARY KEY (MANV, MABC),
    FOREIGN KEY (MANV) REFERENCES NHANVIEN(MANV),
    FOREIGN KEY (MABC) REFERENCES BANGCAP(MABC)
);

/* =====================================
   3. HỢP ĐỒNG – BẢO HIỂM
   ===================================== */
  
CREATE TABLE HOPDONG (
    MAHD VARCHAR(10) PRIMARY KEY,
    MANV VARCHAR(10),
    LOAIHD NVARCHAR(50),
    NGAYKY DATE,
    NGAYHETHAN DATE,
    LUONGTHOATHUAN MONEY,
    TRANGTHAI NVARCHAR(20),
    FOREIGN KEY (MANV) REFERENCES NHANVIEN(MANV)
);

----Thông tin sức khỏe ---
CREATE TABLE THONGTINSUCKHOE (
	MANV VARCHAR(10) PRIMARY KEY FOREIGN KEY REFERENCES NHANVIEN(MANV),
	CHIEUCAO TINYINT,
	CANNANG TINYINT,
	TIENSUBENH NVARCHAR(20),
	THILUCTREN10 TINYINT,
	NGAYCAPNHAT DATE
);

CREATE TABLE THONGTINBAOHIEM (
    MANV VARCHAR(10) PRIMARY KEY,
    LOAIBAOHIEM NVARCHAR(20),
    SOBAOHIEM VARCHAR(4),
    THOIHAN DATE,
    TRANGTHAI NVARCHAR(20),
    FOREIGN KEY (MANV) REFERENCES NHANVIEN(MANV)
);


/* ================================
   4. CHẤM CÔNG – GIỜ LÀM
   ================================ */
CREATE TABLE CHAMCONG_TONGHOP (
    MA INT IDENTITY PRIMARY KEY,

    -- Dữ liệu chung
    MANV VARCHAR(10) NOT NULL,
    NGAY DATE NOT NULL,
    GHICHU NVARCHAR(200),

    -- Chấm công chính
    GIOVAO TIME NULL,
    GIORA TIME NULL,
    SOGIOCONG FLOAT NULL,
    GIOOT FLOAT DEFAULT 0,

    -- Bổ sung (đi trễ / về sớm / quên chấm công / xin sửa)
    LOAIBS NVARCHAR(50) NULL,
    GIOVAO_BS TIME NULL,
    GIORA_BS TIME NULL,
    SOGIOCONG_BS FLOAT NULL,
    TRANGTHAI NVARCHAR(20) DEFAULT N'ChoDuyet',

    -- Địa điểm chấm công
    MADD VARCHAR(10) NULL,
    TENDIADIEM NVARCHAR(200),
    DIACHI NVARCHAR(200),

    -- Ràng buộc
    FOREIGN KEY (MANV) REFERENCES NHANVIEN(MANV)
);


/* ===========================
   5. LƯƠNG – THƯỞNG – PHẠT
   =========================== */

-- 5.1 Lương tháng
CREATE TABLE LUONG (
    MALUONG INT      PRIMARY KEY,
    MANV VARCHAR(10),
    THANG INT,
    NAM INT,
    LUONGCB  MONEY   ,
    PHUCAP MONEY,
    SOGIOLAMVIEC FLOAT,
    TIENLUONG MONEY,
    KHAUTRU MONEY,
    THUONG MONEY,
    TONGLUONG MONEY,
    FOREIGN KEY (MANV) REFERENCES NHANVIEN(MANV)
);

-- 5.2 Phiếu lương
CREATE TABLE PHIEULUONG    (
    MAPHIEU VARCHAR(20) PRIMARY KEY,
    MANV VARCHAR(10) NOT NULL,
    THANG INT CHECK (THANG BETWEEN 1 AND 12),
    NAM INT,
    NGAYLAP DATE DEFAULT GETDATE(),
    LUONGCB MONEY DEFAULT 0,
    TONGPHUCAP MONEY DEFAULT 0,
    TONGTHUONG MONEY DEFAULT 0,
    TONGPHAT MONEY DEFAULT 0,
    KHAUTRU MONEY DEFAULT 0,
    TONGLUONG MONEY DEFAULT 0,
    GHICHU NVARCHAR(500),
    TRANGTHAI NVARCHAR(20) DEFAULT N'CHƯA DUYỆT',
    CONSTRAINT UNQ_PL UNIQUE (MANV, THANG, NAM),
    FOREIGN KEY (MANV) REFERENCES NHANVIEN(MANV)
);

-- 5.3 Thưởng - phạt - thưởng tết 
CREATE TABLE THUONGPHAT_TONGHOP (
    MATP INT IDENTITY PRIMARY KEY,
    MANV VARCHAR(10) NOT NULL,
    LOAI NVARCHAR(20) NOT NULL, 

    
    SOTIEN MONEY NULL,           

    HE_SO FLOAT NULL,           
    
    -- Thông tin chung
    LYDO NVARCHAR(200) NULL,
    NGAY_APDUNG DATE NOT NULL,
    GHICHU NVARCHAR(200) NULL,

    FOREIGN KEY (MANV) REFERENCES NHANVIEN(MANV)
);


/* ======================
   6. NGHỈ PHÉP
   ====================== */

CREATE TABLE NGAY_PHEP (
    MAPHEP INT IDENTITY PRIMARY KEY,
    MANV VARCHAR(10),
    LOAI NVARCHAR(50),
    NGAY_BATDAU DATE,
    NGAY_KETTHUC DATE,
    SOGIO FLOAT,
    LYDO NVARCHAR(200),
    TRANGTHAI NVARCHAR(20) DEFAULT N'CHUA_DUYET',
    NGAYTAO DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (MANV) REFERENCES NHANVIEN(MANV)
);


CREATE TABLE DANHMUC_NGAYLE (
    NGAY DATE PRIMARY KEY,
    TEN_NGAYLE NVARCHAR(100) NOT NULL
);


INSERT INTO DANHMUC_NGAYLE (NGAY, TEN_NGAYLE) VALUES
('2025-01-01', N'Tết Dương Lịch'),
('2025-04-30', N'Giải phóng Miền Nam'),
('2025-05-01', N'Quốc tế Lao động'),
('2025-09-02', N'Quốc Khánh');


/* ======================
   7. TÀI KHOẢN HỆ THỐNG
   ====================== */
   
CREATE TABLE TAIKHOANNHANVIEN (
    TENDANGNHAP VARCHAR(50) PRIMARY KEY,
    MATKHAU VARCHAR(200),
    MANV VARCHAR(10),
    QUYEN NVARCHAR(20),
    FOREIGN KEY (MANV) REFERENCES NHANVIEN(MANV)
);

/* ======================
   8. TUYỂN DỤNG
   ====================== */

-- 8.1 Vị trí tuyển dụng
CREATE TABLE VITRITUYENDUNG (
    MAVT VARCHAR(10) PRIMARY KEY,
    TENVT NVARCHAR(100),
    MOTA NVARCHAR(500),
    NGAYDANG DATE DEFAULT GETDATE(),
    TRANGTHAI NVARCHAR(20) DEFAULT N'Đang tuyển'  -- Ngừng tuyển, Tạm dừng
);
ALTER TABLE VITRITUYENDUNG ADD CHITIEU INT DEFAULT 1; -- Chỉ tiêu tuyển dụng
ALTER TABLE VITRITUYENDUNG ADD YEUCAU NVARCHAR(MAX); -- Yêu cầu kỹ năng
-- 8.2 Ứng viên
CREATE TABLE UNGVIEN (
    MAUV VARCHAR(10) PRIMARY KEY,
    HOTEN NVARCHAR(100),
    SDT VARCHAR(20),
    EMAIL VARCHAR(100),
    DIACHI NVARCHAR(200),
    NGAYNOP DATE DEFAULT GETDATE(),
    CV_FILE NVARCHAR(300),    
    MAVT VARCHAR(10),
    TRANGTHAI NVARCHAR(20) DEFAULT N'Chưa phỏng vấn',   -- Đã PV, Đậu, Rớt

    FOREIGN KEY (MAVT) REFERENCES VITRITUYENDUNG(MAVT)
);

-- 8.3 Kết quả phỏng vấn
CREATE TABLE KETQUA_PHONGVAN (
    MAPV INT IDENTITY PRIMARY KEY,
    MAUV VARCHAR(10),
    NGAYPV DATE,
    DIEM FLOAT,
    NHANXET NVARCHAR(300),
    KETQUA NVARCHAR(20),        -- Đậu / Rớt / Dự Bị
    FOREIGN KEY (MAUV) REFERENCES UNGVIEN(MAUV)
);

-- 8.4 Tuyển dụng → chuyển ứng viên thành nhân viên
CREATE TABLE TUYEN_DUNG_NHANVIEN (
    MATD INT IDENTITY PRIMARY KEY,
    MAUV VARCHAR(10),
    MANV VARCHAR(10),         -- nếu ứng viên được nhận thì gán MANV vào đây
    NGAYTUYEN DATE DEFAULT GETDATE(),
    GHI_CHU NVARCHAR(300),

    FOREIGN KEY (MAUV) REFERENCES UNGVIEN(MAUV),
    FOREIGN KEY (MANV) REFERENCES NHANVIEN(MANV)
);
-- Tạo bảng audit_log ghi nhận sự thao tác
CREATE TABLE AUDIT_LOG
(
    ID INT IDENTITY PRIMARY KEY,
    TENBANG NVARCHAR(50),
    HANHDONG NVARCHAR(50),
    NGUOITHUCHIEN NVARCHAR(50),
    THOIGIAN DATETIME DEFAULT GETDATE(),
    GHICHU NVARCHAR(100)
);

--THêm ảnh cho sinh động =)))--
ALTER TABLE NHANVIEN
ADD HINHANH NVARCHAR(MAX);

INSERT INTO PHONGBAN (MAPB, TENPB, TRUONGPHONG, SOLUONGNV) VALUES
('KD01', N'Phòng Kinh doanh', NULL, 0),
('KT01', N'Phòng Kỹ thuật & Thiết kế', NULL, 0),
('TCKT', N'Phòng Tài chính - Kế toán', NULL, 0),
('HCNS', N'Phòng Hành chính - Nhân sự', NULL, 0),
('QLDA', N'Phòng Quản lý Dự án', NULL, 0),
('TSMT', N'Phòng Thi công & Giám sát', NULL, 0),
('VPTK', N'Văn phòng Tổng Giám đốc', NULL, 0),
('VT01', N'Phòng Cung ứng & Vật tư', NULL, 0),
('PC01', N'Phòng Pháp chế & Hợp đồng', NULL, 0),
('ATSK', N'Ban An toàn - Sức khỏe - Môi trường (HSE)', NULL, 0),
('KSCL', N'Phòng Kiểm soát Chất lượng (QC)', NULL, 0),
('NCPT', N'Phòng Nghiên cứu và Phát triển (R&D)', NULL, 0),
('CNTT', N'Phòng Công nghệ thông tin', NULL, 0),
('MKTG', N'Phòng Marketing & Truyền thông', NULL, 0),
('PTDA', N'Phòng Phát triển Dự án & Đầu tư', NULL, 0),
('BHMA', N'Bộ phận Bảo hành & Hậu mãi', NULL, 0),
('VPĐN', N'Văn phòng Đại diện (Chi nhánh)', NULL, 0),
('QLCT', N'Ban Quản lý Công trình (Site Office)', NULL, 0),
('TTNB', N'Phòng Thanh tra & Kiểm toán Nội bộ', NULL, 0);

INSERT INTO CHUCVU (MACV, TENCV, PHUCAP) VALUES
--lãnh đạo 
('TGĐ', N'Tổng Giám đốc', 10000000),
('PGD', N'Phó Tổng Giám đốc', 7000000),
('TDA', N'Trợ lý Giám đốc/Tổng Giám đốc', 3000000),
-- quản lý phòng ban và dự án 
('TP', N'Trưởng Phòng', 5000000),
('PP', N'Phó Trưởng Phòng', 3500000),
('GĐDA', N'Giám đốc Dự án', 6000000),
('PQLDA', N'Phó Giám đốc Dự án', 4000000),
-- quản lý hiên trg và nhóm 
('CHDA', N'Chỉ huy Trưởng Công trình', 4500000),
('KSTCCT', N'Kỹ sư Trưởng Công trình', 3500000),
('TD', N'Trưởng nhóm/Tổ trưởng', 1500000),
-- chuyên viên kỹ thuật
('KSKT', N'Kỹ sư Kết cấu/Kiến trúc', 2000000),
('KSGS', N'Kỹ sư Giám sát (Hiện trường)', 2500000),
('KSTC', N'Kỹ sư Thi công', 1800000),
('KSAT', N'Kỹ sư An toàn Lao động', 2200000),
('KSCV', N'Kỹ sư Chuyên viên (Lâu năm)', 2800000),
('KSCU', N'Kỹ sư Cung ứng Vật tư', 2000000),
-- Nhân viên văn phòng
('NVTC', N'Nhân viên Tài chính/Kế toán', 1500000),
('NVHC', N'Nhân viên Hành chính/Nhân sự', 1200000),
('NVKD', N'Nhân viên Kinh doanh', 1500000),
('NVPL', N'Nhân viên Pháp lý/Hợp đồng', 2500000),
('NVKTNB', N'Nhân viên Kiểm toán Nội bộ', 2800000),
-- cấp hỗ trợ và lao động
('TKL', N'Thủ kho/Thủ quỹ', 800000),
('CNLT', N'Công nhân Lành nghề', 500000),
('NVTV', N'Nhân viên Tập sự/Thực tập', 300000);

INSERT INTO NHANVIEN (MANV, HOTEN, GIOITINH, NGAYSINH, SDT, EMAIL, DIACHI, MAPB, MACV, TRINHDO, NGAYVAOLAM, LUONGCB, TRANGTHAI, LoaiNV) VALUES
-- Lãnh đạo 
('NV001', N'Trần Đình Công', N'Nam', '1975-05-15', '0901234567', 'congtd@xydung.vn', N'25 Nguyễn Huệ, TP.HCM', 'VPTK', 'TGĐ', N'Thạc sĩ', '1998-09-01', 50000000, N'Đang làm việc', N'Full-time'),
('NV002', N'Lê Thị Hương', N'Nữ', '1980-11-20', '0902345678', 'huonglt@xydung.vn', N'12 Bến Vân Đồn, Q.4', 'VPTK', 'PGD', N'Thạc sĩ', '2005-03-10', 40000000, N'Đang làm việc', N'Full-time'),
('NV003', N'Phạm Văn Cường', N'Nam', '1982-01-30', '0903456789', 'cuongpv@xydung.vn', N'55 Hai Bà Trưng, Hà Nội', 'VPTK', 'TDA', N'Đại học', '2010-06-01', 25000000, N'Đang làm việc', N'Full-time'),
-- quản lý dự án 
('NV004', N'Nguyễn Đức Anh', N'Nam', '1985-03-01', '0904567890', 'anhnd@xydung.vn', N'78 Lê Văn Sỹ, Q.3', 'QLDA', 'GĐDA', N'Đại học', '2008-11-15', 30000000, N'Đang làm việc', N'Full-time'),
('NV005', N'Võ Thanh Tú', N'Nữ', '1990-07-22', '0905678901', 'tutv@xydung.vn', N'45 Hoàng Diệu, Đà Nẵng', 'QLDA', 'PQLDA', N'Đại học', '2015-02-20', 20000000, N'Đang làm việc', N'Full-time'),
('NV006', N'Trần Minh Khôi', N'Nam', '1992-04-12', '0906789012', 'khoitm@xydung.vn', N'10 Võ Thị Sáu, Q.3', 'TSMT', 'CHDA', N'Đại học', '2016-08-01', 22000000, N'Đang làm việc', N'Full-time'),
('NV007', N'Bùi Thị Mai', N'Nữ', '1995-10-05', '0907890123', 'maibt@xydung.vn', N'33 Trương Định, Q.3', 'TSMT', 'KSTCCT', N'Đại học', '2018-05-10', 18000000, N'Đang làm việc', N'Full-time'),
('NV008', N'Lê Quang Huy', N'Nam', '1993-02-18', '0908901234', 'huylq@xydung.vn', N'88 Phạm Ngọc Thạch, Q.3', 'TSMT', 'KSGS', N'Đại học', '2017-09-05', 15000000, N'Đang làm việc', N'Full-time'),
('NV009', N'Đinh Văn Mạnh', N'Nam', '1994-11-29', '0909012345', 'manhdv@xydung.vn', N'99 Lý Tự Trọng, Q.1', 'TSMT', 'KSGS', N'Đại học', '2019-03-25', 15000000, N'Đang làm việc', N'Full-time'),
('NV010', N'Nguyễn Thị Thu', N'Nữ', '1996-06-08', '0910123456', 'thunt@xydung.vn', N'40 Lý Thường Kiệt, Q.10', 'TSMT', 'KSTC', N'Đại học', '2020-01-15', 13000000, N'Đang làm việc', N'Full-time'),
('NV011', N'Hoàng Anh Dũng', N'Nam', '1991-08-03', '0911234567', 'dungha@xydung.vn', N'213 Điện Biên Phủ, Q.3', 'QLDA', 'PQLDA', N'Đại học', '2014-04-20', 20000000, N'Đang làm việc', N'Full-time'),
('NV012', N'Mai Văn Lợi', N'Nam', '1993-12-19', '0912345678', 'loimv@xydung.vn', N'54 Ngô Thời Nhiệm, Q.3', 'TSMT', 'KSGS', N'Đại học', '2017-06-01', 15000000, N'Đang làm việc', N'Full-time'),
('NV013', N'Trần Hải Yến', N'Nữ', '1995-01-25', '0913456789', 'yentv@xydung.vn', N'70 Pasteur, Q.1', 'TSMT', 'KSTC', N'Đại học', '2019-04-05', 13000000, N'Đang làm việc', N'Full-time'),
('NV014', N'Lê Đức Thắng', N'Nam', '1990-09-11', '0914567890', 'thangld@xydung.vn', N'120 Nguyễn Đình Chiểu, Q.3', 'QLDA', 'GĐDA', N'Thạc sĩ', '2012-10-01', 30000000, N'Đang làm việc', N'Full-time'),
('NV015', N'Phan Thị Ngọc', N'Nữ', '1997-03-07', '0915678901', 'ngocpt@xydung.vn', N'345 Lê Lợi, Q.1', 'TSMT', 'KSGS', N'Đại học', '2021-01-20', 14000000, N'Đang làm việc', N'Full-time'),
('NV016', N'Đào Trung Kiên', N'Nam', '1992-05-18', '0916789012', 'kienvt@xydung.vn', N'66 Lý Thường Kiệt, Q.10', 'TSMT', 'CHDA', N'Đại học', '2015-07-01', 21000000, N'Đang làm việc', N'Full-time'),
('NV017', N'Vũ Văn Lâm', N'Nam', '1994-08-28', '0917890123', 'lamvv@xydung.vn', N'111 Trường Sơn, Q.Tân Bình', 'TSMT', 'KSTC', N'Đại học', '2018-02-14', 13500000, N'Đang làm việc', N'Full-time'),
('NV018', N'Hồ Ngọc Hà', N'Nữ', '1996-12-03', '0918901234', 'hahm@xydung.vn', N'222 Võ Văn Kiệt, Q.1', 'TSMT', 'KSGS', N'Đại học', '2020-05-01', 14000000, N'Đang làm việc', N'Full-time'),
('NV019', N'Trần Quang Lộc', N'Nam', '1991-04-16', '0919012345', 'loctq@xydung.vn', N'333 Xô Viết Nghệ Tĩnh, Q. Bình Thạnh', 'QLDA', 'PQLDA', N'Đại học', '2013-11-22', 19000000, N'Đang làm việc', N'Full-time'),
('NV020', N'Nguyễn Hồng Phúc', N'Nam', '1993-06-20', '0920123456', 'phucnh@xydung.vn', N'444 Cách Mạng Tháng 8, Q.3', 'TSMT', 'KSTC', N'Đại học', '2017-10-10', 13000000, N'Đang làm việc', N'Full-time'),
('NV021', N'Lương Thanh Hằng', N'Nữ', '1995-09-09', '0921234567', 'hanglt@xydung.vn', N'555 Hùng Vương, Q.5', 'TSMT', 'KSGS', N'Đại học', '2019-07-01', 14500000, N'Đang làm việc', N'Full-time'),
('NV022', N'Đỗ Minh Quân', N'Nam', '1990-11-14', '0922345678', 'quandm@xydung.vn', N'666 Lạc Long Quân, Q.Tân Bình', 'QLDA', 'PQLDA', N'Đại học', '2015-01-01', 20000000, N'Đang làm việc', N'Full-time'),
('NV023', N'Ngô Tấn Lợi', N'Nam', '1992-02-28', '0923456789', 'loint@xydung.vn', N'777 Cộng Hòa, Q.Tân Bình', 'TSMT', 'KSAT', N'Đại học', '2016-09-20', 16000000, N'Đang làm việc', N'Full-time'),
('NV024', N'Vũ Thị Hồng', N'Nữ', '1994-04-10', '0924567890', 'hongvt@xydung.vn', N'888 Quang Trung, Q.Gò Vấp', 'TSMT', 'KSTC', N'Đại học', '2018-11-05', 13000000, N'Đang làm việc', N'Full-time'),
--quản lý hiên trg và nhóm 
('NV025', N'Trần Văn Thọ', N'Nam', '1993-01-01', '0925678901', 'thotv@xydung.vn', N'100 Hai Bà Trưng, Q.1', 'QLDA', 'KSGS', N'Đại học', '2017-01-01', 15000000, N'Đang làm việc', N'Full-time'),
('NV026', N'Lê Hùng', N'Nam', '1995-03-03', '0926789012', 'hungl@xydung.vn', N'101 Hai Bà Trưng, Q.1', 'TSMT', 'KSTC', N'Đại học', '2018-03-03', 13000000, N'Đang làm việc', N'Full-time'),
('NV027', N'Phan Hà', N'Nữ', '1997-05-05', '0927890123', 'hapt@xydung.vn', N'102 Hai Bà Trưng, Q.1', 'QLDA', 'KSGS', N'Đại học', '2019-05-05', 14000000, N'Đang làm việc', N'Full-time'),
('NV028', N'Đào Minh', N'Nam', '1994-07-07', '0928901234', 'minhdp@xydung.vn', N'103 Hai Bà Trưng, Q.1', 'TSMT', 'KSGS', N'Đại học', '2017-07-07', 15500000, N'Đang làm việc', N'Full-time'),
('NV029', N'Vũ Loan', N'Nữ', '1996-09-09', '0929012345', 'loanvt@xydung.vn', N'104 Hai Bà Trưng, Q.1', 'QLDA', 'KSTC', N'Đại học', '2019-09-09', 13000000, N'Đang làm việc', N'Full-time'),
('NV030', N'Hồ Dũng', N'Nam', '1992-11-11', '0930123456', 'dunghh@xydung.vn', N'105 Hai Bà Trưng, Q.1', 'TSMT', 'KSGS', N'Đại học', '2016-11-11', 16000000, N'Đang làm việc', N'Full-time'),
('NV031', N'Nguyễn Phước', N'Nam', '1993-02-14', '0931234567', 'phuocnn@xydung.vn', N'106 Hai Bà Trưng, Q.1', 'QLDA', 'KSTC', N'Đại học', '2018-02-14', 14000000, N'Đang làm việc', N'Full-time'),
('NV032', N'Lê Văn Tùng', N'Nam', '1995-04-16', '0932345678', 'tunglv@xydung.vn', N'107 Hai Bà Trưng, Q.1', 'TSMT', 'KSGS', N'Đại học', '2019-04-16', 15000000, N'Đang làm việc', N'Full-time'),
('NV033', N'Phan Tuấn', N'Nam', '1997-06-18', '0933456789', 'tuanpb@xydung.vn', N'108 Hai Bà Trưng, Q.1', 'QLDA', 'KSTC', N'Đại học', '2020-06-18', 13000000, N'Đang làm việc', N'Full-time'),
('NV034', N'Đinh Hùng', N'Nam', '1994-08-20', '0934567890', 'hungdt@xydung.vn', N'109 Hai Bà Trưng, Q.1', 'TSMT', 'KSGS', N'Đại học', '2017-08-20', 15500000, N'Đang làm việc', N'Full-time'),
('NV035', N'Võ Mai', N'Nữ', '1996-10-22', '0935678901', 'maivt@xydung.vn', N'110 Hai Bà Trưng, Q.1', 'QLDA', 'KSTC', N'Đại học', '2019-10-22', 14000000, N'Đang làm việc', N'Full-time'),
('NV036', N'Trần Huy', N'Nam', '1992-12-24', '0936789012', 'huytd@xydung.vn', N'111 Hai Bà Trưng, Q.1', 'TSMT', 'KSGS', N'Đại học', '2016-12-24', 16000000, N'Đang làm việc', N'Full-time'),
('NV037', N'Nguyễn Tú', N'Nữ', '1993-03-27', '0937890123', 'tuant@xydung.vn', N'112 Hai Bà Trưng, Q.1', 'QLDA', 'KSTC', N'Đại học', '2018-03-27', 14000000, N'Đang làm việc', N'Full-time'),
('NV038', N'Lê Minh', N'Nam', '1995-05-29', '0938901234', 'minhlv@xydung.vn', N'113 Hai Bà Trưng, Q.1', 'TSMT', 'KSGS', N'Đại học', '2019-05-29', 15000000, N'Đang làm việc', N'Full-time'),
('NV039', N'Phan Dũng', N'Nam', '1997-07-31', '0939012345', 'dungph@xydung.vn', N'114 Hai Bà Trưng, Q.1', 'QLDA', 'KSTC', N'Đại học', '2020-07-31', 13000000, N'Đang làm việc', N'Full-time'),
('NV040', N'Đào Nguyệt', N'Nữ', '1994-09-02', '0940123456', 'nguyetd@xydung.vn', N'115 Hai Bà Trưng, Q.1', 'TSMT', 'KSGS', N'Đại học', '2017-09-02', 15500000, N'Đang làm việc', N'Full-time'),

-- Kỹ thuật và nghiên cứu
('NV041', N'Nguyễn Trung Hiếu', N'Nam', '1987-05-05', '0941234567', 'hieunt@xydung.vn', N'99 Phan Đăng Lưu, Q. Phú Nhuận', 'KT01', 'TP', N'Thạc sĩ', '2009-07-01', 28000000, N'Đang làm việc', N'Full-time'),
('NV042', N'Mai Thanh Tùng', N'Nam', '1989-11-17', '0942345678', 'tungmt@xydung.vn', N'100 Cao Thắng, Q.3', 'KT01', 'PP', N'Đại học', '2012-03-15', 20000000, N'Đang làm việc', N'Full-time'),
('NV043', N'Đỗ Thị Ngọc', N'Nữ', '1991-03-28', '0943456789', 'ngocdt@xydung.vn', N'55 Vạn Kiếp, Q. Bình Thạnh', 'KT01', 'KSKT', N'Đại học', '2014-06-01', 17000000, N'Đang làm việc', N'Full-time'),
('NV044', N'Lê Minh Trí', N'Nam', '1993-07-10', '0944567890', 'trilm@xydung.vn', N'30 Nguyễn Trãi, Q.1', 'KT01', 'KSKT', N'Đại học', '2016-12-01', 16000000, N'Đang làm việc', N'Full-time'),
('NV045', N'Phạm Thu Phương', N'Nữ', '1995-09-21', '0945678901', 'phuongpt@xydung.vn', N'40 Trần Hưng Đạo, Q.1', 'KT01', 'KSCV', N'Đại học', '2018-04-10', 18000000, N'Đang làm việc', N'Full-time'),
('NV046', N'Trần Văn Long', N'Nam', '1990-01-05', '0946789012', 'longtv@xydung.vn', N'50 Đinh Tiên Hoàng, Q.1', 'NCPT', 'TP', N'Tiến sĩ', '2010-10-10', 32000000, N'Đang làm việc', N'Full-time'),
('NV047', N'Võ Đức Tài', N'Nam', '1992-04-19', '0947890123', 'taivd@xydung.vn', N'60 Lê Duẩn, Q.1', 'NCPT', 'KSCV', N'Thạc sĩ', '2015-08-01', 25000000, N'Đang làm việc', N'Full-time'),
('NV048', N'Nguyễn Thị Kim', N'Nữ', '1994-06-25', '0948901234', 'kimnt@xydung.vn', N'70 Đồng Khởi, Q.1', 'KT01', 'KSKT', N'Đại học', '2017-05-01', 17500000, N'Đang làm việc', N'Full-time'),
('NV049', N'Đỗ Quốc Bảo', N'Nam', '1996-08-08', '0949012345', 'baodq@xydung.vn', N'80 Nguyễn Thị Minh Khai, Q.1', 'KT01', 'KSKT', N'Đại học', '2019-11-01', 16000000, N'Đang làm việc', N'Full-time'),
('NV050', N'Lê Văn Sang', N'Nam', '1991-10-14', '0950123456', 'sanglv@xydung.vn', N'90 Cách Mạng Tháng 8, Q.3', 'KT01', 'KSCV', N'Đại học', '2014-02-01', 18500000, N'Đang làm việc', N'Full-time'),
('NV051', N'Trần Đình Phúc', N'Nam', '1993-12-27', '0951234567', 'phuctd@xydung.vn', N'111 Hai Bà Trưng, Q.1', 'KT01', 'KSKT', N'Đại học', '2016-04-01', 16000000, N'Đang làm việc', N'Full-time'),
('NV052', N'Bùi Thị Hồng', N'Nữ', '1995-02-02', '0952345678', 'hongbt@xydung.vn', N'222 Võ Văn Tần, Q.3', 'KT01', 'KSKT', N'Đại học', '2018-08-01', 17000000, N'Đang làm việc', N'Full-time'),
('NV053', N'Phạm Minh Duy', N'Nam', '1997-04-15', '0953456789', 'duypm@xydung.vn', N'333 Nam Kỳ Khởi Nghĩa, Q.3', 'KT01', 'KSKT', N'Đại học', '2020-10-01', 15500000, N'Đang làm việc', N'Full-time'),
('NV054', N'Đào Thị Thanh', N'Nữ', '1992-06-21', '0954567890', 'thanhdt@xydung.vn', N'444 Bà Huyện Thanh Quan, Q.3', 'NCPT', 'KSCV', N'Thạc sĩ', '2015-06-01', 24000000, N'Đang làm việc', N'Full-time'),
('NV055', N'Vũ Văn Tiến', N'Nam', '1994-08-05', '0955678901', 'tienvv@xydung.vn', N'555 Trần Quốc Thảo, Q.3', 'KT01', 'KSKT', N'Đại học', '2017-12-01', 16500000, N'Đang làm việc', N'Full-time'),

-- Hành chính (HCNS), Tài chính (TCKT), Pháp chế (PC01), Kiểm toán (TTNB) 
('NV056', N'Phan Ngọc Hiền', N'Nữ', '1988-03-03', '0956789012', 'hienpn@xydung.vn', N'145 Tôn Đức Thắng, Q.1', 'HCNS', 'TP', N'Thạc sĩ', '2011-04-10', 25000000, N'Đang làm việc', N'Full-time'),
('NV057', N'Mai Văn Trường', N'Nam', '1990-07-15', '0957890123', 'truongmv@xydung.vn', N'150 Nguyễn Văn Cừ, Q.5', 'HCNS', 'NVHC', N'Đại học', '2015-01-01', 12000000, N'Đang làm việc', N'Full-time'),
('NV058', N'Lê Thị Minh', N'Nữ', '1992-09-26', '0958901234', 'minhlt@xydung.vn', N'155 Đinh Bộ Lĩnh, Q. Bình Thạnh', 'TCKT', 'TP', N'Thạc sĩ', '2014-06-15', 26000000, N'Đang làm việc', N'Full-time'),
('NV059', N'Đỗ Văn Đức', N'Nam', '1994-11-30', '0959012345', 'ducdv@xydung.vn', N'160 Hoàng Văn Thụ, Q. Phú Nhuận', 'TCKT', 'NVTC', N'Đại học', '2018-03-01', 14000000, N'Đang làm việc', N'Full-time'),
('NV060', N'Nguyễn Thị Hoa', N'Nữ', '1996-01-05', '0960123456', 'hoant@xydung.vn', N'165 Cộng Hòa, Q.Tân Bình', 'TCKT', 'NVTC', N'Đại học', '2020-05-01', 13500000, N'Đang làm việc', N'Full-time'),
('NV061', N'Trần Minh Tâm', N'Nam', '1989-05-12', '0961234567', 'tamtq@xydung.vn', N'170 Lý Thường Kiệt, Q.10', 'PC01', 'TP', N'Thạc sĩ Luật', '2012-11-20', 27000000, N'Đang làm việc', N'Full-time'),
('NV062', N'Bùi Thị Nguyệt', N'Nữ', '1991-08-25', '0962345678', 'nguyetbt@xydung.vn', N'175 Hùng Vương, Q.5', 'PC01', 'NVPL', N'Đại học Luật', '2015-09-01', 18000000, N'Đang làm việc', N'Full-time'),
('NV063', N'Phạm Văn Lợi', N'Nam', '1993-10-10', '0963456789', 'loipv@xydung.vn', N'180 Võ Văn Kiệt, Q.1', 'HCNS', 'NVHC', N'Đại học', '2017-04-01', 12500000, N'Đang làm việc', N'Full-time'),
('NV064', N'Đào Minh Anh', N'Nữ', '1995-12-21', '0964567890', 'anhdm@xydung.vn', N'185 Đinh Tiên Hoàng, Q.1', 'TTNB', 'TP', N'Thạc sĩ', '2016-01-01', 28000000, N'Đang làm việc', N'Full-time'),
('NV065', N'Vũ Đức Long', N'Nam', '1997-03-05', '0965678901', 'longvd@xydung.vn', N'190 Hai Bà Trưng, Q.1', 'TTNB', 'NVKTNB', N'Đại học', '2019-02-01', 17000000, N'Đang làm việc', N'Full-time'),
('NV066', N'Hồ Thị Kim', N'Nữ', '1990-06-15', '0966789012', 'kimht@xydung.vn', N'195 Lê Lợi, Q.1', 'TCKT', 'NVTC', N'Đại học', '2013-08-10', 14500000, N'Đang làm việc', N'Full-time'),
('NV067', N'Nguyễn Văn Thắng', N'Nam', '1992-09-01', '0967890123', 'thangnv@xydung.vn', N'200 Đồng Khởi, Q.1', 'HCNS', 'NVHC', N'Đại học', '2016-10-01', 12000000, N'Đang làm việc', N'Full-time'),
('NV068', N'Lê Thị Loan', N'Nữ', '1994-11-13', '0968901234', 'loanlt@xydung.vn', N'205 Nguyễn Huệ, Q.1', 'TCKT', 'NVTC', N'Đại học', '2018-07-01', 14000000, N'Đang làm việc', N'Full-time'),
('NV069', N'Đỗ Minh Quang', N'Nam', '1996-01-27', '0969012345', 'quangdm@xydung.vn', N'210 Hàm Nghi, Q.1', 'HCNS', 'NVHC', N'Đại học', '2020-09-01', 12000000, N'Đang làm việc', N'Full-time'),
('NV070', N'Vũ Thị Mai', N'Nữ', '1998-03-03', '0970123456', 'maivt@xydung.vn', N'215 Trần Hưng Đạo, Q.1', 'TCKT', 'NVTC', N'Đại học', '2021-11-01', 13000000, N'Đang làm việc', N'Full-time'),

-- Kinh doanh (KD01), Marketing (MKTG) & Hậu mãi (BHMA) 
('NV071', N'Nguyễn Quang Minh', N'Nam', '1986-04-04', '0971234567', 'minhnq@xydung.vn', N'123 Nguyễn Văn Linh, Q.7', 'KD01', 'TP', N'Thạc sĩ QTKD', '2010-05-01', 26000000, N'Đang làm việc', N'Full-time'),
('NV072', N'Lê Văn Chiến', N'Nam', '1989-07-07', '0972345678', 'chienlv@xydung.vn', N'124 Lương Định Của, Q.2', 'KD01', 'PP', N'Đại học', '2013-09-01', 18000000, N'Đang làm việc', N'Full-time'),
('NV073', N'Phạm Thị Thanh', N'Nữ', '1991-09-09', '0973456789', 'thanhpt@xydung.vn', N'125 Mai Chí Thọ, Q.2', 'KD01', 'NVKD', N'Đại học', '2015-11-01', 15000000, N'Đang làm việc', N'Full-time'),
('NV074', N'Đào Duy Anh', N'Nam', '1993-11-11', '0974567890', 'anhdd@xydung.vn', N'126 Trần Não, Q.2', 'KD01', 'NVKD', N'Đại học', '2017-01-01', 15000000, N'Đang làm việc', N'Full-time'),
('NV075', N'Vũ Hải Yến', N'Nữ', '1995-01-13', '0975678901', 'yenvh@xydung.vn', N'127 Nguyễn Cơ Thạch, Q.2', 'MKTG', 'TP', N'Thạc sĩ', '2016-06-01', 24000000, N'Đang làm việc', N'Full-time'),
('NV076', N'Hồ Minh Trí', N'Nam', '1997-03-15', '0976789012', 'trihm@xydung.vn', N'128 Xuân Thủy, Q.2', 'MKTG', 'NVHC', N'Đại học', '2018-08-01', 13000000, N'Đang làm việc', N'Full-time'),
('NV077', N'Trần Văn Long', N'Nam', '1987-05-17', '0977890123', 'longtv@xydung.vn', N'129 Quốc Hương, Q.2', 'BHMA', 'TP', N'Đại học', '2014-02-01', 20000000, N'Đang làm việc', N'Full-time'),
('NV078', N'Nguyễn Thị Kim', N'Nữ', '1989-07-19', '0978901234', 'kimnt@xydung.vn', N'130 Thảo Điền, Q.2', 'BHMA', 'NVHC', N'Đại học', '2017-04-01', 12500000, N'Đang làm việc', N'Full-time'),
('NV079', N'Lê Văn Tâm', N'Nam', '1991-09-21', '0979012345', 'tamlv@xydung.vn', N'131 Võ Nguyên Giáp, Q.2', 'KD01', 'NVKD', N'Đại học', '2015-06-01', 15500000, N'Đang làm việc', N'Full-time'),
('NV080', N'Đỗ Thị Ngọc', N'Nữ', '1993-11-23', '0980123456', 'ngocdt@xydung.vn', N'132 Nguyễn Duy Trinh, Q.2', 'KD01', 'NVKD', N'Đại học', '2018-10-01', 14500000, N'Đang làm việc', N'Full-time'),
('NV081', N'Vũ Văn Hải', N'Nam', '1995-01-25', '0981234567', 'haivv@xydung.vn', N'133 Đỗ Xuân Hợp, Q.9', 'MKTG', 'NVHC', N'Đại học', '2019-12-01', 12000000, N'Đang làm việc', N'Full-time'),
('NV082', N'Trần Minh Tuấn', N'Nam', '1997-03-27', '0982345678', 'tuantm@xydung.vn', N'134 Lê Văn Việt, Q.9', 'KD01', 'NVKD', N'Đại học', '2021-03-01', 14000000, N'Đang làm việc', N'Full-time'),
('NV083', N'Nguyễn Thị Loan', N'Nữ', '1988-05-29', '0983456789', 'loannv@xydung.vn', N'135 Bưng Ông Thoàn, Q.9', 'BHMA', 'NVHC', N'Đại học', '2015-08-01', 13000000, N'Đang làm việc', N'Full-time'),
('NV084', N'Lê Văn Hùng', N'Nam', '1990-07-31', '0984567890', 'hunglv@xydung.vn', N'136 Võ Chí Công, Q.9', 'KD01', 'NVKD', N'Đại học', '2016-11-01', 15000000, N'Đang làm việc', N'Full-time'),
('NV085', N'Phạm Thị Mai', N'Nữ', '1992-09-02', '0985678901', 'maipt@xydung.vn', N'137 Nguyễn Xiển, Q.9', 'MKTG', 'NVHC', N'Đại học', '2017-12-01', 12500000, N'Đang làm việc', N'Full-time'),

-- Công nhân Lành nghề (CNLT) 
('NV086', N'Đào Văn Tài', N'Nam', '1978-01-01', '0986789012', 'taidv@xydung.vn', N'Khu vực công trường 1', 'TSMT', 'CNLT', N'THPT', '2005-01-01', 8000000, N'Đang làm việc', N'Full-time'),
('NV087', N'Vũ Đình Thanh', N'Nam', '1980-03-03', '0987890123', 'thanhvd@xydung.vn', N'Khu vực công trường 2', 'TSMT', 'CNLT', N'THPT', '2006-03-03', 8200000, N'Đang làm việc', N'Full-time'),
('NV088', N'Hồ Văn Bằng', N'Nam', '1982-05-05', '0988901234', 'banghv@xydung.vn', N'Khu vực công trường 3', 'TSMT', 'CNLT', N'THPT', '2007-05-05', 8500000, N'Đang làm việc', N'Full-time'),
('NV089', N'Trần Văn Dũng', N'Nam', '1984-07-07', '0989012345', 'dungtv@xydung.vn', N'Khu vực công trường 4', 'TSMT', 'CNLT', N'THPT', '2008-07-07', 8000000, N'Đang làm việc', N'Full-time'),
('NV090', N'Nguyễn Văn Sơn', N'Nam', '1986-09-09', '0990123456', 'sonnv@xydung.vn', N'Khu vực công trường 5', 'TSMT', 'CNLT', N'THPT', '2009-09-09', 8300000, N'Đang làm việc', N'Full-time'),
('NV091', N'Lê Văn Tài', N'Nam', '1988-11-11', '0991234567', 'tailv@xydung.vn', N'Khu vực công trường 6', 'TSMT', 'CNLT', N'THPT', '2010-11-11', 8000000, N'Đang làm việc', N'Full-time'),
('NV092', N'Phạm Văn Trung', N'Nam', '1990-01-13', '0992345678', 'trungpv@xydung.vn', N'Khu vực công trường 7', 'TSMT', 'CNLT', N'THPT', '2011-01-13', 8500000, N'Đang làm việc', N'Full-time'),
('NV093', N'Đào Văn Nam', N'Nam', '1992-03-15', '0993456789', 'namdv@xydung.vn', N'Khu vực công trường 8', 'TSMT', 'CNLT', N'THPT', '2012-03-15', 8200000, N'Đang làm việc', N'Full-time'),
('NV094', N'Vũ Văn Tiến', N'Nam', '1994-05-17', '0994567890', 'tienvv@xydung.vn', N'Khu vực công trường 9', 'TSMT', 'CNLT', N'THPT', '2013-05-17', 8000000, N'Đang làm việc', N'Full-time'),
('NV095', N'Hồ Văn Lợi', N'Nam', '1996-07-19', '0995678901', 'loihv@xydung.vn', N'Khu vực công trường 10', 'TSMT', 'CNLT', N'THPT', '2014-07-19', 8300000, N'Đang làm việc', N'Full-time'),
('NV096', N'Trần Văn Long', N'Nam', '1998-09-21', '0996789012', 'longtv@xydung.vn', N'Khu vực công trường 11', 'TSMT', 'CNLT', N'THPT', '2015-09-21', 8000000, N'Đang làm việc', N'Full-time'),
('NV097', N'Nguyễn Văn Đức', N'Nam', '1979-11-23', '0997890123', 'ducnv@xydung.vn', N'Khu vực công trường 12', 'TSMT', 'CNLT', N'THPT', '2005-11-23', 8500000, N'Đang làm việc', N'Full-time'),
('NV098', N'Lê Văn Hùng', N'Nam', '1981-01-25', '0998901234', 'hunglv@xydung.vn', N'Khu vực công trường 13', 'TSMT', 'CNLT', N'THPT', '2006-01-25', 8200000, N'Đang làm việc', N'Full-time'),
('NV099', N'Phạm Văn Minh', N'Nam', '1983-03-27', '0999012345', 'minhpv@xydung.vn', N'Khu vực công trường 14', 'TSMT', 'CNLT', N'THPT', '2007-03-27', 8000000, N'Đang làm việc', N'Full-time'),
('NV100', N'Đào Văn Phong', N'Nam', '1985-05-29', '0100123456', 'phongdv@xydung.vn', N'Khu vực công trường 15', 'TSMT', 'CNLT', N'THPT', '2008-05-29', 8500000, N'Đang làm việc', N'Full-time'),

-- 20 Part-time đang làm việc
('NV101', N'Nguyễn Minh Ánh', N'Nữ', '2000-01-01', '0101234567', 'anhnm@xydung.vn', N'345 Lê Hồng Phong, Q.10', 'TCKT', 'NVTV', N'Sinh viên', '2023-01-01', 3000000, N'Đang làm việc', N'Part-time'),
('NV102', N'Trần Thanh Phong', N'Nam', '2001-03-03', '0102345678', 'phongtt@xydung.vn', N'346 Lê Hồng Phong, Q.10', 'HCNS', 'NVTV', N'Sinh viên', '2023-03-03', 3000000, N'Đang làm việc', N'Part-time'),
('NV103', N'Lê Thị Thuý', N'Nữ', '2002-05-05', '0103456789', 'thuytt@xydung.vn', N'347 Lê Hồng Phong, Q.10', 'MKTG', 'NVTV', N'Sinh viên', '2023-05-05', 3000000, N'Đang làm việc', N'Part-time'),
('NV104', N'Phạm Văn Kiên', N'Nam', '2003-07-07', '0104567890', 'kienpv@xydung.vn', N'348 Lê Hồng Phong, Q.10', 'KD01', 'NVTV', N'Sinh viên', '2023-07-07', 3000000, N'Đang làm việc', N'Part-time'),
('NV105', N'Đỗ Thị Mai', N'Nữ', '2004-09-09', '0105678901', 'maidt@xydung.vn', N'349 Lê Hồng Phong, Q.10', 'KT01', 'NVTV', N'Sinh viên', '2023-09-09', 3000000, N'Đang làm việc', N'Part-time'),
('NV106', N'Vũ Đình Hùng', N'Nam', '1970-11-11', '0106789012', 'hunghd@xydung.vn', N'350 Lê Hồng Phong, Q.10', 'KT01', 'KSCV', N'Thạc sĩ', '2022-11-11', 20000000, N'Đang làm việc', N'Part-time'),
('NV107', N'Hồ Thị Loan', N'Nữ', '1972-01-13', '0107890123', 'loanht@xydung.vn', N'351 Lê Hồng Phong, Q.10', 'PC01', 'NVPL', N'Tiến sĩ', '2023-01-13', 25000000, N'Đang làm việc', N'Part-time'),
('NV108', N'Trần Văn Tâm', N'Nam', '1974-03-15', '0108901234', 'tamtv@xydung.vn', N'352 Lê Hồng Phong, Q.10', 'TSMT', 'KSGS', N'Đại học', '2022-03-15', 18000000, N'Đang làm việc', N'Part-time'),
('NV109', N'Nguyễn Văn Phát', N'Nam', '2000-05-17', '0109012345', 'phatnv@xydung.vn', N'353 Lê Hồng Phong, Q.10', 'QLDA', 'NVTV', N'Sinh viên', '2023-05-17', 3000000, N'Đang làm việc', N'Part-time'),
('NV110', N'Lê Thị Hương', N'Nữ', '2001-07-19', '0110123456', 'huonglt@xydung.vn', N'354 Lê Hồng Phong, Q.10', 'TCKT', 'NVTV', N'Sinh viên', '2023-07-19', 3000000, N'Đang làm việc', N'Part-time'),
('NV111', N'Phạm Thanh Dũng', N'Nam', '2002-09-21', '0111234567', 'dungpt@xydung.vn', N'355 Lê Hồng Phong, Q.10', 'HCNS', 'NVTV', N'Sinh viên', '2023-09-21', 3000000, N'Đang làm việc', N'Part-time'),
('NV112', N'Đỗ Minh Quân', N'Nam', '2003-11-23', '0112345678', 'quandm@xydung.vn', N'356 Lê Hồng Phong, Q.10', 'MKTG', 'NVTV', N'Sinh viên', '2023-11-23', 3000000, N'Đang làm việc', N'Part-time'),
('NV113', N'Vũ Thị Hồng', N'Nữ', '2004-01-25', '0113456789', 'hongvt@xydung.vn', N'357 Lê Hồng Phong, Q.10', 'KD01', 'NVTV', N'Sinh viên', '2024-01-25', 3000000, N'Đang làm việc', N'Part-time'),
('NV114', N'Hồ Văn Lợi', N'Nam', '1976-03-27', '0114567890', 'loihv@xydung.vn', N'358 Lê Hồng Phong, Q.10', 'KT01', 'KSCV', N'Thạc sĩ', '2023-03-27', 21000000, N'Đang làm việc', N'Part-time'),
('NV115', N'Trần Quang Huy', N'Nam', '1978-05-29', '0115678901', 'huytq@xydung.vn', N'359 Lê Hồng Phong, Q.10', 'PC01', 'NVPL', N'Tiến sĩ', '2022-05-29', 26000000, N'Đang làm việc', N'Part-time'),
('NV116', N'Nguyễn Thị Mai', N'Nữ', '1980-07-31', '0116789012', 'maintt@xydung.vn', N'360 Lê Hồng Phong, Q.10', 'TSMT', 'KSGS', N'Đại học', '2023-07-31', 19000000, N'Đang làm việc', N'Part-time'),
('NV117', N'Lê Văn Thắng', N'Nam', '2000-09-02', '0117890123', 'thanglv@xydung.vn', N'361 Lê Hồng Phong, Q.10', 'QLDA', 'NVTV', N'Sinh viên', '2024-09-02', 3000000, N'Đang làm việc', N'Part-time'),
('NV118', N'Phạm Thị Tuyết', N'Nữ', '2001-11-04', '0118901234', 'tuyetpt@xydung.vn', N'362 Lê Hồng Phong, Q.10', 'TCKT', 'NVTV', N'Sinh viên', '2023-11-04', 3000000, N'Đang làm việc', N'Part-time'),
('NV119', N'Đỗ Minh Đức', N'Nam', '2002-12-06', '0119012345', 'ducdm@xydung.vn', N'363 Lê Hồng Phong, Q.10', 'HCNS', 'NVTV', N'Sinh viên', '2024-12-06', 3000000, N'Đang làm việc', N'Part-time'),
('NV120', N'Vũ Văn Hải', N'Nam', '2003-02-08', '0120123456', 'haivv@xydung.vn', N'364 Lê Hồng Phong, Q.10', 'MKTG', 'NVTV', N'Sinh viên', '2023-02-08', 3000000, N'Đang làm việc', N'Part-time'),

-- 10 Full-time Đã nghỉ việc
('NV121', N'Hoàng Văn Tuấn', N'Nam', '1985-04-10', '0121234567', 'tuanhv@xydung.vn', N'400 Trường Chinh, Q.Tân Bình', 'KD01', 'NVKD', N'Đại học', '2010-01-01', 14000000, N'Đã nghỉ việc', N'Full-time'),
('NV122', N'Trần Thị Mai', N'Nữ', '1987-06-12', '0122345678', 'maitt@xydung.vn', N'401 Trường Chinh, Q.Tân Bình', 'TCKT', 'NVTC', N'Đại học', '2011-03-01', 13500000, N'Đã nghỉ việc', N'Full-time'),
('NV123', N'Nguyễn Minh Khang', N'Nam', '1989-08-14', '0123456789', 'khangnm@xydung.vn', N'402 Trường Chinh, Q.Tân Bình', 'KT01', 'KSKT', N'Đại học', '2012-05-01', 16000000, N'Đã nghỉ việc', N'Full-time'),
('NV124', N'Lê Văn Việt', N'Nam', '1991-10-16', '0124567890', 'vietlv@xydung.vn', N'403 Trường Chinh, Q.Tân Bình', 'TSMT', 'KSTC', N'Đại học', '2013-07-01', 13000000, N'Đã nghỉ việc', N'Full-time'),
('NV125', N'Phạm Thị Huệ', N'Nữ', '1993-12-18', '0125678901', 'huept@xydung.vn', N'404 Trường Chinh, Q.Tân Bình', 'HCNS', 'NVHC', N'Đại học', '2014-09-01', 11500000, N'Đã nghỉ việc', N'Full-time'),
('NV126', N'Đỗ Văn An', N'Nam', '1986-02-20', '0126789012', 'andv@xydung.vn', N'405 Trường Chinh, Q.Tân Bình', 'QLDA', 'KSGS', N'Đại học', '2015-11-01', 15000000, N'Đã nghỉ việc', N'Full-time'),
('NV127', N'Vũ Thị Phương', N'Nữ', '1988-04-22', '0127890123', 'phuongvt@xydung.vn', N'406 Trường Chinh, Q.Tân Bình', 'KD01', 'NVKD', N'Đại học', '2016-01-01', 14500000, N'Đã nghỉ việc', N'Full-time'),
('NV128', N'Hồ Văn Sỹ', N'Nam', '1990-06-24', '0128901234', 'syhv@xydung.vn', N'407 Trường Chinh, Q.Tân Bình', 'TSMT', 'CNLT', N'THPT', '2017-03-01', 8000000, N'Đã nghỉ việc', N'Full-time'),
('NV129', N'Trần Minh Đức', N'Nam', '1992-08-26', '0129012345', 'ductm@xydung.vn', N'408 Trường Chinh, Q.Tân Bình', 'KT01', 'KSKT', N'Đại học', '2018-05-01', 15500000, N'Đã nghỉ việc', N'Full-time'),
('NV130', N'Nguyễn Thị Lan', N'Nữ', '1994-10-28', '0130123456', 'lannt@xydung.vn', N'409 Trường Chinh, Q.Tân Bình', 'TCKT', 'NVTC', N'Đại học', '2019-07-01', 13000000, N'Đã nghỉ việc', N'Full-time'),

-- 10 Part-time Đã nghỉ việc
('NV131', N'Lê Văn Lợi', N'Nam', '1995-12-30', '0131234567', 'loilv@xydung.vn', N'410 Trường Chinh, Q.Tân Bình', 'HCNS', 'NVTV', N'Sinh viên', '2021-01-01', 3000000, N'Đã nghỉ việc', N'Part-time'),
('NV132', N'Phạm Thị Mai', N'Nữ', '1997-02-01', '0132345678', 'maipt@xydung.vn', N'411 Trường Chinh, Q.Tân Bình', 'KD01', 'NVTV', N'Sinh viên', '2021-03-01', 3000000, N'Đã nghỉ việc', N'Part-time'),
('NV133', N'Đỗ Minh Hùng', N'Nam', '1998-04-03', '0133456789', 'hunghdm@xydung.vn', N'412 Trường Chinh, Q.Tân Bình', 'MKTG', 'NVTV', N'Sinh viên', '2021-05-01', 3000000, N'Đã nghỉ việc', N'Part-time'),
('NV134', N'Vũ Thị Thanh', N'Nữ', '1999-06-05', '0134567890', 'thanhvt@xydung.vn', N'413 Trường Chinh, Q.Tân Bình', 'KT01', 'NVTV', N'Sinh viên', '2021-07-01', 3000000, N'Đã nghỉ việc', N'Part-time'),
('NV135', N'Hồ Văn Phúc', N'Nam', '2000-08-07', '0135678901', 'phuchv@xydung.vn', N'414 Trường Chinh, Q.Tân Bình', 'TSMT', 'CNLT', N'THPT', '2021-09-01', 7500000, N'Đã nghỉ việc', N'Part-time'),
('NV136', N'Trần Minh Tấn', N'Nam', '1996-10-09', '0136789012', 'tantm@xydung.vn', N'415 Trường Chinh, Q.Tân Bình', 'TCKT', 'NVTV', N'Sinh viên', '2022-01-01', 3000000, N'Đã nghỉ việc', N'Part-time'),
('NV137', N'Nguyễn Văn Thắng', N'Nam', '1998-12-11', '0137890123', 'thangnv@xydung.vn', N'416 Trường Chinh, Q.Tân Bình', 'QLDA', 'NVTV', N'Sinh viên', '2022-03-01', 3000000, N'Đã nghỉ việc', N'Part-time'),
('NV138', N'Lê Thị Hương', N'Nữ', '2000-02-13', '0138901234', 'huonglt@xydung.vn', N'417 Trường Chinh, Q.Tân Bình', 'HCNS', 'NVTV', N'Sinh viên', '2022-05-01', 3000000, N'Đã nghỉ việc', N'Part-time'),
('NV139', N'Phạm Văn Sơn', N'Nam', '2002-04-15', '0139012345', 'sonpv@xydung.vn', N'418 Trường Chinh, Q.Tân Bình', 'KD01', 'NVTV', N'Sinh viên', '2022-07-01', 3000000, N'Đã nghỉ việc', N'Part-time'),
('NV140', N'Đỗ Thị Mai', N'Nữ', '2004-06-17', '0140123456', 'maidt@xydung.vn', N'419 Trường Chinh, Q.Tân Bình', 'MKTG', 'NVTV', N'Sinh viên', '2022-09-01', 3000000, N'Đã nghỉ việc', N'Part-time');


INSERT INTO NHANTHAN (MANV, HOTEN, QUANHE, NAMSINH, SDT, DIACHI, NGHENGHIEP, GHICHU) VALUES
-- NV001
('NV001', N'Trần Văn Hòa', N'Bố', 1945, '0912111001', N'25 Nguyễn Huệ, TP.HCM', N'Cán bộ hưu trí', N'Người phụ thuộc'),
('NV001', N'Nguyễn Thị Tuyết', N'Mẹ', 1948, '0912111002', N'25 Nguyễn Huệ, TP.HCM', N'Nội trợ', N'Người phụ thuộc'),
-- NV002
('NV002', N'Lê Văn Phát', N'Bố', 1950, '0912222003', N'12 Bến Vân Đồn, Q.4', N'Giáo viên hưu trí', N'Người phụ thuộc'),
('NV002', N'Trần Thị Mai', N'Mẹ', 1953, '0912222004', N'12 Bến Vân Đồn, Q.4', N'Nội trợ', N'Người phụ thuộc'),
-- NV003
('NV003', N'Phạm Quang Hải', N'Bố', 1952, '0912333005', N'55 Hai Bà Trưng, Hà Nội', N'Kỹ sư xây dựng (hưu)', N'Người phụ thuộc'),
('NV003', N'Đỗ Thị Ngân', N'Mẹ', 1956, '0912333006', N'55 Hai Bà Trưng, Hà Nội', N'Nội trợ', N'Người phụ thuộc'),
-- NV004
('NV004', N'Nguyễn Văn Trọng', N'Bố', 1955, '0912444007', N'78 Lê Văn Sỹ, Q.3', N'Công nhân (hưu)', N'Người phụ thuộc'),
('NV004', N'Hồ Thị Loan', N'Mẹ', 1958, '0912444008', N'78 Lê Văn Sỹ, Q.3', N'Buôn bán nhỏ', N'Người phụ thuộc'),
-- NV005
('NV005', N'Võ Văn Dũng', N'Bố', 1960, '0912555009', N'45 Hoàng Diệu, Đà Nẵng', N'Nông dân', N'Người phụ thuộc'),
('NV005', N'Mai Thị Lan', N'Mẹ', 1962, '0912555010', N'45 Hoàng Diệu, Đà Nẵng', N'Nội trợ', N'Người phụ thuộc'),
-- NV006
('NV006', N'Trần Văn Đức', N'Bố', 1962, '0912666011', N'10 Võ Thị Sáu, Q.3', N'Lái xe', N'Người phụ thuộc'),
('NV006', N'Phạm Thị Hoài', N'Mẹ', 1965, '0912666012', N'10 Võ Thị Sáu, Q.3', N'Nhân viên văn phòng (hưu)', N'Người phụ thuộc'),
-- NV007
('NV007', N'Bùi Văn Tuyên', N'Bố', 1965, '0912777013', N'33 Trương Định, Q.3', N'Bộ đội hưu trí', N'Người phụ thuộc'),
('NV007', N'Nguyễn Thị Lụa', N'Mẹ', 1968, '0912777014', N'33 Trương Định, Q.3', N'Nội trợ', N'Người phụ thuộc'),
-- NV008
('NV008', N'Lê Văn Hiền', N'Bố', 1963, '0912888015', N'88 Phạm Ngọc Thạch, Q.3', N'Tiểu thương', N'Người phụ thuộc'),
('NV008', N'Đinh Thị Tú', N'Mẹ', 1966, '0912888016', N'88 Phạm Ngọc Thạch, Q.3', N'Tiểu thương', N'Người phụ thuộc'),
-- NV009
('NV009', N'Đinh Văn Nam', N'Bố', 1964, '0912999017', N'99 Lý Tự Trọng, Q.1', N'Công an (hưu)', N'Người phụ thuộc'),
('NV009', N'Cao Thị Hạnh', N'Mẹ', 1968, '0912999018', N'99 Lý Tự Trọng, Q.1', N'Nội trợ', N'Người phụ thuộc'),
-- NV010
('NV010', N'Nguyễn Văn Thắng', N'Bố', 1966, '0913000019', N'40 Lý Thường Kiệt, Q.10', N'Thợ cơ khí', N'Người phụ thuộc'),
('NV010', N'Phan Thị Xuân', N'Mẹ', 1970, '0913000020', N'40 Lý Thường Kiệt, Q.10', N'May mặc', N'Người phụ thuộc'),
-- NV011
('NV011', N'Hoàng Văn Trung', N'Bố', 1961, '0913111021', N'213 Điện Biên Phủ, Q.3', N'Kỹ sư', N'Người phụ thuộc'),
('NV011', N'Lê Thị Thu', N'Mẹ', 1964, '0913111022', N'213 Điện Biên Phủ, Q.3', N'Nội trợ', N'Người phụ thuộc'),
-- NV012
('NV012', N'Mai Văn Hiếu', N'Bố', 1963, '0913222023', N'54 Ngô Thời Nhiệm, Q.3', N'Thương binh', N'Người phụ thuộc'),
('NV012', N'Trần Thị Anh', N'Mẹ', 1966, '0913222024', N'54 Ngô Thời Nhiệm, Q.3', N'Y tá (hưu)', N'Người phụ thuộc'),
-- NV013
('NV013', N'Trần Văn Thanh', N'Bố', 1965, '0913333025', N'70 Pasteur, Q.1', N'Giám đốc công ty (hưu)', N'Người phụ thuộc'),
('NV013', N'Phạm Thị Hà', N'Mẹ', 1969, '0913333026', N'70 Pasteur, Q.1', N'Tiểu thương', N'Người phụ thuộc'),
-- NV014
('NV014', N'Lê Văn Tâm', N'Bố', 1960, '0913444027', N'120 Nguyễn Đình Chiểu, Q.3', N'Bộ đội (hưu)', N'Người phụ thuộc'),
('NV014', N'Nguyễn Thị Tuyền', N'Mẹ', 1963, '0913444028', N'120 Nguyễn Đình Chiểu, Q.3', N'Nội trợ', N'Người phụ thuộc'),
-- NV015
('NV015', N'Phan Văn Minh', N'Bố', 1967, '0913555029', N'345 Lê Lợi, Q.1', N'Công nhân may', N'Người phụ thuộc'),
('NV015', N'Đỗ Thị Thủy', N'Mẹ', 1971, '0913555030', N'345 Lê Lợi, Q.1', N'Nội trợ', N'Người phụ thuộc'),
-- NV016
('NV016', N'Đào Văn Thắng', N'Bố', 1962, '0913666031', N'66 Lý Thường Kiệt, Q.10', N'Lái xe', N'Người phụ thuộc'),
('NV016', N'Hoàng Thị Vân', N'Mẹ', 1965, '0913666032', N'66 Lý Thường Kiệt, Q.10', N'Buôn bán', N'Người phụ thuộc'),
-- NV017
('NV017', N'Vũ Văn Đạt', N'Bố', 1964, '0913777033', N'111 Trường Sơn, Q.Tân Bình', N'Thợ xây', N'Người phụ thuộc'),
('NV017', N'Nguyễn Thị Kim', N'Mẹ', 1968, '0913777034', N'111 Trường Sơn, Q.Tân Bình', N'Nội trợ', N'Người phụ thuộc'),
-- NV018
('NV018', N'Hồ Văn Lợi', N'Bố', 1966, '0913888035', N'222 Võ Văn Kiệt, Q.1', N'Doanh nhân', N'Người phụ thuộc'),
('NV018', N'Trần Thị Hằng', N'Mẹ', 1970, '0913888036', N'222 Võ Văn Kiệt, Q.1', N'Giáo viên', N'Người phụ thuộc'),
-- NV019
('NV019', N'Trần Văn Khang', N'Bố', 1961, '0913999037', N'333 Xô Viết Nghệ Tĩnh, Q. Bình Thạnh', N'Kỹ sư (hưu)', N'Người phụ thuộc'),
('NV019', N'Đỗ Thị Mai', N'Mẹ', 1964, '0913999038', N'333 Xô Viết Nghệ Tĩnh, Q. Bình Thạnh', N'Nội trợ', N'Người phụ thuộc'),
-- NV020
('NV020', N'Nguyễn Văn Trí', N'Bố', 1963, '0914000039', N'444 Cách Mạng Tháng 8, Q.3', N'Công nhân', N'Người phụ thuộc'),
('NV020', N'Lê Thị Hằng', N'Mẹ', 1967, '0914000040', N'444 Cách Mạng Tháng 8, Q.3', N'Nội trợ', N'Người phụ thuộc'),
-- NV021
('NV021', N'Lương Văn An', N'Bố', 1965, '0914111041', N'555 Hùng Vương, Q.5', N'Công nhân (hưu)', N'Người phụ thuộc'),
('NV021', N'Phan Thị Lan', N'Mẹ', 1969, '0914111042', N'555 Hùng Vương, Q.5', N'Buôn bán', N'Người phụ thuộc'),
-- NV022
('NV022', N'Đỗ Văn Đức', N'Bố', 1960, '0914222043', N'666 Lạc Long Quân, Q.Tân Bình', N'Kỹ sư (hưu)', N'Người phụ thuộc'),
('NV022', N'Vũ Thị Hồng', N'Mẹ', 1963, '0914222044', N'666 Lạc Long Quân, Q.Tân Bình', N'Nội trợ', N'Người phụ thuộc'),
-- NV023
('NV023', N'Ngô Văn Tài', N'Bố', 1962, '0914333045', N'777 Cộng Hòa, Q.Tân Bình', N'Giáo viên', N'Người phụ thuộc'),
('NV023', N'Trần Thị Mai', N'Mẹ', 1966, '0914333046', N'777 Cộng Hòa, Q.Tân Bình', N'Kế toán (hưu)', N'Người phụ thuộc'),
-- NV024
('NV024', N'Vũ Văn Thắng', N'Bố', 1964, '0914444047', N'888 Quang Trung, Q.Gò Vấp', N'Nông dân', N'Người phụ thuộc'),
('NV024', N'Lê Thị Thanh', N'Mẹ', 1968, '0914444048', N'888 Quang Trung, Q.Gò Vấp', N'Nội trợ', N'Người phụ thuộc'),
-- NV025
('NV025', N'Trần Văn Hòa', N'Bố', 1963, '0914555049', N'100 Hai Bà Trưng, Q.1', N'Cán bộ (hưu)', N'Người phụ thuộc'),
('NV025', N'Nguyễn Thị Nhung', N'Mẹ', 1966, '0914555050', N'100 Hai Bà Trưng, Q.1', N'Y tá (hưu)', N'Người phụ thuộc'),
-- NV026
('NV026', N'Lê Văn Minh', N'Bố', 1965, '0914666051', N'101 Hai Bà Trưng, Q.1', N'Thợ điện', N'Người phụ thuộc'),
('NV026', N'Phạm Thị Hiền', N'Mẹ', 1969, '0914666052', N'101 Hai Bà Trưng, Q.1', N'Buôn bán nhỏ', N'Người phụ thuộc'),
-- NV027
('NV027', N'Phan Văn Nam', N'Bố', 1967, '0914777053', N'102 Hai Bà Trưng, Q.1', N'Bộ đội (hưu)', N'Người phụ thuộc'),
('NV027', N'Đỗ Thị Thủy', N'Mẹ', 1971, '0914777054', N'102 Hai Bà Trưng, Q.1', N'Nội trợ', N'Người phụ thuộc'),
-- NV028
('NV028', N'Đào Văn Lợi', N'Bố', 1964, '0914888055', N'103 Hai Bà Trưng, Q.1', N'Thợ xây', N'Người phụ thuộc'),
('NV028', N'Vũ Thị Loan', N'Mẹ', 1968, '0914888056', N'103 Hai Bà Trưng, Q.1', N'Nội trợ', N'Người phụ thuộc'),
-- NV029
('NV029', N'Vũ Văn Đạt', N'Bố', 1966, '0914999057', N'104 Hai Bà Trưng, Q.1', N'Kỹ sư (hưu)', N'Người phụ thuộc'),
('NV029', N'Hồ Thị Kim', N'Mẹ', 1970, '0914999058', N'104 Hai Bà Trưng, Q.1', N'Nhân viên văn phòng', N'Người phụ thuộc'),
-- NV030
('NV030', N'Hồ Văn Thắng', N'Bố', 1962, '0915000059', N'105 Hai Bà Trưng, Q.1', N'Giáo viên (hưu)', N'Người phụ thuộc'),
('NV030', N'Trần Thị Mai', N'Mẹ', 1965, '0915000060', N'105 Hai Bà Trưng, Q.1', N'Nội trợ', N'Người phụ thuộc'),
-- NV031
('NV031', N'Nguyễn Văn An', N'Bố', 1963, '0915111061', N'106 Hai Bà Trưng, Q.1', N'Bộ đội (hưu)', N'Người phụ thuộc'),
('NV031', N'Lê Thị Thảo', N'Mẹ', 1967, '0915111062', N'106 Hai Bà Trưng, Q.1', N'Nội trợ', N'Người phụ thuộc'),
-- NV032
('NV032', N'Lê Văn Lợi', N'Bố', 1965, '0915222063', N'107 Hai Bà Trưng, Q.1', N'Công nhân', N'Người phụ thuộc'),
('NV032', N'Phạm Thị Lan', N'Mẹ', 1969, '0915222064', N'107 Hai Bà Trưng, Q.1', N'Buôn bán', N'Người phụ thuộc'),
-- NV033
('NV033', N'Phan Văn Hiếu', N'Bố', 1967, '0915333065', N'108 Hai Bà Trưng, Q.1', N'Kỹ sư', N'Người phụ thuộc'),
('NV033', N'Đỗ Thị Hồng', N'Mẹ', 1971, '0915333066', N'108 Hai Bà Trưng, Q.1', N'Kế toán', N'Người phụ thuộc'),
-- NV034
('NV034', N'Đinh Văn Mạnh', N'Bố', 1964, '0915444067', N'109 Hai Bà Trưng, Q.1', N'Công nhân', N'Người phụ thuộc'),
('NV034', N'Vũ Thị Ngân', N'Mẹ', 1968, '0915444068', N'109 Hai Bà Trưng, Q.1', N'Nội trợ', N'Người phụ thuộc'),
-- NV035
('NV035', N'Võ Văn Hùng', N'Bố', 1966, '0915555069', N'110 Hai Bà Trưng, Q.1', N'Giáo viên', N'Người phụ thuộc'),
('NV035', N'Trần Thị Thu', N'Mẹ', 1970, '0915555070', N'110 Hai Bà Trưng, Q.1', N'Nội trợ', N'Người phụ thuộc'),
-- NV036
('NV036', N'Trần Văn Tâm', N'Bố', 1962, '0915666071', N'111 Hai Bà Trưng, Q.1', N'Thợ cơ khí', N'Người phụ thuộc'),
('NV036', N'Nguyễn Thị Hoa', N'Mẹ', 1965, '0915666072', N'111 Hai Bà Trưng, Q.1', N'Nội trợ', N'Người phụ thuộc'),
-- NV037
('NV037', N'Nguyễn Văn Thắng', N'Bố', 1963, '0915777073', N'112 Hai Bà Trưng, Q.1', N'Bộ đội (hưu)', N'Người phụ thuộc'),
('NV037', N'Lê Thị Lan', N'Mẹ', 1967, '0915777074', N'112 Hai Bà Trưng, Q.1', N'Buôn bán', N'Người phụ thuộc'),
-- NV038
('NV038', N'Lê Văn Hiếu', N'Bố', 1965, '0915888075', N'113 Hai Bà Trưng, Q.1', N'Kỹ sư', N'Người phụ thuộc'),
('NV038', N'Phạm Thị Mai', N'Mẹ', 1969, '0915888076', N'113 Hai Bà Trưng, Q.1', N'Nội trợ', N'Người phụ thuộc'),
-- NV039
('NV039', N'Phan Văn Lợi', N'Bố', 1967, '0915999077', N'114 Hai Bà Trưng, Q.1', N'Thợ mộc', N'Người phụ thuộc'),
('NV039', N'Đỗ Thị Ánh', N'Mẹ', 1971, '0915999078', N'114 Hai Bà Trưng, Q.1', N'Nội trợ', N'Người phụ thuộc'),
-- NV040
('NV040', N'Đào Văn Phúc', N'Bố', 1964, '0916000079', N'115 Hai Bà Trưng, Q.1', N'Giáo viên (hưu)', N'Người phụ thuộc'),
('NV040', N'Vũ Thị Thanh', N'Mẹ', 1968, '0916000080', N'115 Hai Bà Trưng, Q.1', N'Nội trợ', N'Người phụ thuộc'),
-- NV041
('NV041', N'Nguyễn Văn Phước', N'Bố', 1957, '0916100081', N'99 Phan Đăng Lưu, Q. Phú Nhuận', N'Cán bộ (hưu)', N'Người phụ thuộc'),
('NV041', N'Trần Thị Ngọc', N'Mẹ', 1960, '0916100082', N'99 Phan Đăng Lưu, Q. Phú Nhuận', N'Nội trợ', N'Người phụ thuộc'),
-- NV042
('NV042', N'Mai Văn An', N'Bố', 1959, '0916200083', N'100 Cao Thắng, Q.3', N'Công nhân', N'Người phụ thuộc'),
('NV042', N'Lê Thị Lan', N'Mẹ', 1962, '0916200084', N'100 Cao Thắng, Q.3', N'Buôn bán', N'Người phụ thuộc'),
-- NV043
('NV043', N'Đỗ Văn Phước', N'Bố', 1961, '0916300085', N'Quê nhà NV043', N'Kỹ sư', N'Người phụ thuộc'),
('NV043', N'Nguyễn Thị Mai', N'Mẹ', 1964, '0916300086', N'Quê nhà NV043', N'Nội trợ', N'Người phụ thuộc'),
-- NV044
('NV044', N'Lê Văn Tùng', N'Bố', 1963, '0916400087', 'Quê nhà NV044', N'Công nhân', N'Người phụ thuộc'),
('NV044', N'Phạm Thị Loan', N'Mẹ', 1966, '0916400088', 'Quê nhà NV044', N'Buôn bán', N'Người phụ thuộc'),
-- NV045
('NV045', N'Phạm Văn Tâm', N'Bố', 1965, '0916500089', 'Quê nhà NV045', N'Giáo viên', N'Người phụ thuộc'),
('NV045', N'Trần Thị Hiền', N'Mẹ', 1968, '0916500090', 'Quê nhà NV045', N'Nội trợ', N'Người phụ thuộc'),
-- NV046
('NV046', N'Trần Văn An', N'Bố', 1960, '0916600091', N'50 Đinh Tiên Hoàng, Q.1', N'Giáo sư (hưu)', N'Người phụ thuộc'),
('NV046', N'Đỗ Thị Hà', N'Mẹ', 1963, '0916600092', N'50 Đinh Tiên Hoàng, Q.1', N'Giáo viên', N'Người phụ thuộc'),
-- NV047
('NV047', N'Võ Văn Tâm', N'Bố', 1962, '0916700093', 'Quê nhà NV047', N'Bác sĩ (hưu)', N'Người phụ thuộc'),
('NV047', N'Lê Thị Hương', N'Mẹ', 1965, '0916700094', 'Quê nhà NV047', N'Y tá', N'Người phụ thuộc'),
-- NV048
('NV048', N'Nguyễn Văn Thắng', N'Bố', 1964, '0916800095', 'Quê nhà NV048', N'Công an (hưu)', N'Người phụ thuộc'),
('NV048', N'Đỗ Thị Thủy', N'Mẹ', 1967, '0916800096', 'Quê nhà NV048', N'Nội trợ', N'Người phụ thuộc'),
-- NV049
('NV049', N'Đỗ Văn Hùng', N'Bố', 1966, '0916900097', 'Quê nhà NV049', N'Thợ điện', N'Người phụ thuộc'),
('NV049', N'Vũ Thị Thanh', N'Mẹ', 1969, '0916900098', 'Quê nhà NV049', N'Nội trợ', N'Người phụ thuộc'),
-- NV050
('NV050', N'Lê Văn Hiếu', N'Bố', 1961, '0917000099', 'Quê nhà NV050', N'Thợ mộc', N'Người phụ thuộc'),
('NV050', N'Hồ Thị Loan', N'Mẹ', 1964, '0917000100', 'Quê nhà NV050', N'Nội trợ', N'Người phụ thuộc'),
-- NV051
('NV051', N'Trần Văn Long', N'Bố', 1963, '0917100101', 'Quê nhà NV051', N'Kỹ sư (hưu)', N'Người phụ thuộc'),
('NV051', N'Nguyễn Thị Thảo', N'Mẹ', 1966, '0917100102', 'Quê nhà NV051', N'Nội trợ', N'Người phụ thuộc'),
-- NV052
('NV052', N'Bùi Văn Lợi', N'Bố', 1965, '0917200103', 'Quê nhà NV052', N'Công nhân', N'Người phụ thuộc'),
('NV052', N'Phạm Thị Mai', N'Mẹ', 1968, '0917200104', 'Quê nhà NV052', N'Buôn bán', N'Người phụ thuộc'),
-- NV053
('NV053', N'Phạm Văn Cường', N'Bố', 1967, '0917300105', 'Quê nhà NV053', N'Bộ đội (hưu)', N'Người phụ thuộc'),
('NV053', N'Đào Thị Hằng', N'Mẹ', 1970, '0917300106', 'Quê nhà NV053', N'Nội trợ', N'Người phụ thuộc'),
-- NV054
('NV054', N'Đào Văn Đức', N'Bố', 1962, '0917400107', 'Quê nhà NV054', N'Giáo viên (hưu)', N'Người phụ thuộc'),
('NV054', N'Vũ Thị Lan', N'Mẹ', 1965, '0917400108', 'Quê nhà NV054', N'Nội trợ', N'Người phụ thuộc'),
-- NV055
('NV055', N'Vũ Văn Tâm', N'Bố', 1964, '0917500109', 'Quê nhà NV055', N'Thợ xây', N'Người phụ thuộc'),
('NV055', N'Hồ Thị Kim', N'Mẹ', 1967, '0917500110', 'Quê nhà NV055', N'Buôn bán nhỏ', N'Người phụ thuộc'),
-- NV056
('NV056', N'Phan Văn Tâm', N'Bố', 1958, '0917600111', N'145 Tôn Đức Thắng, Q.1', N'Doanh nhân', N'Người phụ thuộc'),
('NV056', N'Nguyễn Thị Thu', N'Mẹ', 1961, '0917600112', N'145 Tôn Đức Thắng, Q.1', N'Nội trợ', N'Người phụ thuộc'),
-- NV057
('NV057', N'Mai Văn Lợi', N'Bố', 1960, '0917700113', 'Quê nhà NV057', N'Công nhân', N'Người phụ thuộc'),
('NV057', N'Trần Thị Hiền', N'Mẹ', 1963, '0917700114', 'Quê nhà NV057', N'Nội trợ', N'Người phụ thuộc'),
-- NV058
('NV058', N'Lê Văn Long', N'Bố', 1962, '0917800115', 'Quê nhà NV058', N'Kỹ sư', N'Người phụ thuộc'),
('NV058', N'Đỗ Thị Mai', N'Mẹ', 1965, '0917800116', 'Quê nhà NV058', N'Nội trợ', N'Người phụ thuộc'),
-- NV059
('NV059', N'Đỗ Văn Thanh', N'Bố', 1964, '0917900117', 'Quê nhà NV059', N'Giáo viên', N'Người phụ thuộc'),
('NV059', N'Vũ Thị Hoa', N'Mẹ', 1967, '0917900118', 'Quê nhà NV059', N'Nội trợ', N'Người phụ thuộc'),
-- NV060
('NV060', N'Nguyễn Văn Minh', N'Bố', 1966, '0918000119', 'Quê nhà NV060', N'Thợ mộc', N'Người phụ thuộc'),
('NV060', N'Hồ Thị Hồng', N'Mẹ', 1969, '0918000120', 'Quê nhà NV060', N'Nội trợ', N'Người phụ thuộc'),
-- NV061
('NV061', N'Trần Văn Hùng', N'Bố', 1959, '0918100121', N'170 Lý Thường Kiệt, Q.10', N'Luật sư (hưu)', N'Người phụ thuộc'),
('NV061', N'Bùi Thị Nhung', N'Mẹ', 1962, '0918100122', N'170 Lý Thường Kiệt, Q.10', N'Nội trợ', N'Người phụ thuộc'),
-- NV062
('NV062', N'Bùi Văn An', N'Bố', 1961, '0918200123', 'Quê nhà NV062', N'Luật sư (hưu)', N'Người phụ thuộc'),
('NV062', N'Phạm Thị Tình', N'Mẹ', 1964, '0918200124', 'Quê nhà NV062', N'Nội trợ', N'Người phụ thuộc'),
-- NV063
('NV063', N'Phạm Văn Dũng', N'Bố', 1963, '0918300125', 'Quê nhà NV063', N'Công nhân', N'Người phụ thuộc'),
('NV063', N'Đào Thị Thanh', N'Mẹ', 1966, '0918300126', 'Quê nhà NV063', N'Buôn bán', N'Người phụ thuộc'),
-- NV064
('NV064', N'Đào Văn Quang', N'Bố', 1965, '0918400127', 'Quê nhà NV064', N'Cán bộ (hưu)', N'Người phụ thuộc'),
('NV064', N'Vũ Thị Lan', N'Mẹ', 1968, '0918400128', 'Quê nhà NV064', N'Nội trợ', N'Người phụ thuộc'),
-- NV065
('NV065', N'Vũ Văn An', N'Bố', 1967, '0918500129', 'Quê nhà NV065', N'Kỹ sư', N'Người phụ thuộc'),
('NV065', N'Hồ Thị Mai', N'Mẹ', 1970, '0918500130', 'Quê nhà NV065', N'Nội trợ', N'Người phụ thuộc'),
-- NV066
('NV066', N'Hồ Văn Tâm', N'Bố', 1960, '0918600131', 'Quê nhà NV066', N'Giáo viên (hưu)', N'Người phụ thuộc'),
('NV066', N'Trần Thị Thu', N'Mẹ', 1963, '0918600132', 'Quê nhà NV066', N'Nội trợ', N'Người phụ thuộc'),
-- NV067
('NV067', N'Nguyễn Văn Lợi', N'Bố', 1962, '0918700133', 'Quê nhà NV067', N'Bộ đội (hưu)', N'Người phụ thuộc'),
('NV067', N'Lê Thị Hiền', N'Mẹ', 1965, '0918700134', 'Quê nhà NV067', N'Buôn bán', N'Người phụ thuộc'),
-- NV068
('NV068', N'Lê Văn Hải', N'Bố', 1964, '0918800135', 'Quê nhà NV068', N'Công nhân', N'Người phụ thuộc'),
('NV068', N'Phạm Thị Mai', N'Mẹ', 1967, '0918800136', 'Quê nhà NV068', N'Nội trợ', N'Người phụ thuộc'),
-- NV069
('NV069', N'Đỗ Văn Nam', N'Bố', 1966, '0918900137', 'Quê nhà NV069', N'Thợ xây', N'Người phụ thuộc'),
('NV069', N'Vũ Thị Hồng', N'Mẹ', 1969, '0918900138', 'Quê nhà NV069', N'Nội trợ', N'Người phụ thuộc'),
-- NV070
('NV070', N'Vũ Văn Đức', N'Bố', 1968, '0919000139', 'Quê nhà NV070', N'Kỹ sư', N'Người phụ thuộc'),
('NV070', N'Hồ Thị Loan', N'Mẹ', 1971, '0919000140', 'Quê nhà NV070', N'Nội trợ', N'Người phụ thuộc'),
-- NV071
('NV071', N'Nguyễn Văn Trí', N'Bố', 1956, '0919100141', N'123 Nguyễn Văn Linh, Q.7', N'Cán bộ (hưu)', N'Người phụ thuộc'),
('NV071', N'Phạm Thị Loan', N'Mẹ', 1959, '0919100142', N'123 Nguyễn Văn Linh, Q.7', N'Nội trợ', N'Người phụ thuộc'),
-- NV072
('NV072', N'Lê Văn Phước', N'Bố', 1959, '0919200143', 'Quê nhà NV072', N'Công nhân', N'Người phụ thuộc'),
('NV072', N'Phạm Thị Thảo', N'Mẹ', 1962, '0919200144', 'Quê nhà NV072', N'Buôn bán', N'Người phụ thuộc'),
-- NV073
('NV073', N'Phạm Văn Lợi', N'Bố', 1961, '0919300145', 'Quê nhà NV073', N'Giáo viên (hưu)', N'Người phụ thuộc'),
('NV073', N'Đào Thị Mai', N'Mẹ', 1964, '0919300146', 'Quê nhà NV073', N'Nội trợ', N'Người phụ thuộc'),
-- NV074
('NV074', N'Đào Văn Tùng', N'Bố', 1963, '0919400147', 'Quê nhà NV074', N'Bộ đội (hưu)', N'Người phụ thuộc'),
('NV074', N'Vũ Thị Thanh', N'Mẹ', 1966, '0919400148', 'Quê nhà NV074', N'Nội trợ', N'Người phụ thuộc'),
-- NV075
('NV075', N'Vũ Văn Đạt', N'Bố', 1965, '0919500149', N'127 Nguyễn Cơ Thạch, Q.2', N'Giáo viên', N'Người phụ thuộc'),
('NV075', N'Trần Thị Hiền', N'Mẹ', 1968, '0919500150', N'127 Nguyễn Cơ Thạch, Q.2', N'Nội trợ', N'Người phụ thuộc'),
-- NV076
('NV076', N'Hồ Văn Lợi', N'Bố', 1967, '0919600151', 'Quê nhà NV076', N'Thợ may', N'Người phụ thuộc'),
('NV076', N'Trần Thị Nga', N'Mẹ', 1970, '0919600152', 'Quê nhà NV076', N'Nội trợ', N'Người phụ thuộc'),
-- NV077
('NV077', N'Trần Văn An', N'Bố', 1957, '0919700153', 'Quê nhà NV077', N'Cán bộ (hưu)', N'Người phụ thuộc'),
('NV077', N'Nguyễn Thị Hồng', N'Mẹ', 1960, '0919700154', 'Quê nhà NV077', N'Nội trợ', N'Người phụ thuộc'),
-- NV078
('NV078', N'Nguyễn Văn Phát', N'Bố', 1959, '0919800155', 'Quê nhà NV078', N'Công nhân', N'Người phụ thuộc'),
('NV078', N'Lê Thị Lan', N'Mẹ', 1962, '0919800156', 'Quê nhà NV078', N'Buôn bán', N'Người phụ thuộc'),
-- NV079
('NV079', N'Lê Văn Hiếu', N'Bố', 1961, '0919900157', 'Quê nhà NV079', N'Thợ điện', N'Người phụ thuộc'),
('NV079', N'Phạm Thị Anh', N'Mẹ', 1964, '0919900158', 'Quê nhà NV079', N'Nội trợ', N'Người phụ thuộc'),
-- NV080
('NV080', N'Đỗ Văn Long', N'Bố', 1963, '0920000159', 'Quê nhà NV080', N'Giáo viên (hưu)', N'Người phụ thuộc'),
('NV080', N'Vũ Thị Thu', N'Mẹ', 1966, '0920000160', 'Quê nhà NV080', N'Nội trợ', N'Người phụ thuộc'),
-- NV081
('NV081', N'Vũ Văn Lợi', N'Bố', 1965, '0920100161', 'Quê nhà NV081', N'Kỹ sư', N'Người phụ thuộc'),
('NV081', N'Hồ Thị Ngọc', N'Mẹ', 1968, '0920100162', 'Quê nhà NV081', N'Nội trợ', N'Người phụ thuộc'),
-- NV082
('NV082', N'Trần Văn Tâm', N'Bố', 1967, '0920200163', 'Quê nhà NV082', N'Công nhân', N'Người phụ thuộc'),
('NV082', N'Nguyễn Thị Mai', N'Mẹ', 1970, '0920200164', 'Quê nhà NV082', N'Buôn bán', N'Người phụ thuộc'),
-- NV083
('NV083', N'Nguyễn Văn Thắng', N'Bố', 1958, '0920300165', 'Quê nhà NV083', N'Bộ đội (hưu)', N'Người phụ thuộc'),
('NV083', N'Lê Thị Thảo', N'Mẹ', 1961, '0920300166', 'Quê nhà NV083', N'Nội trợ', N'Người phụ thuộc'),
-- NV084
('NV084', N'Lê Văn An', N'Bố', 1960, '0920400167', 'Quê nhà NV084', N'Thợ xây', N'Người phụ thuộc'),
('NV084', N'Phạm Thị Lan', N'Mẹ', 1963, '0920400168', 'Quê nhà NV084', N'Nội trợ', N'Người phụ thuộc'),
-- NV085
('NV085', N'Phạm Văn Tâm', N'Bố', 1962, '0920500169', 'Quê nhà NV085', N'Giáo viên', N'Người phụ thuộc'),
('NV085', N'Đào Thị Thanh', N'Mẹ', 1965, '0920500170', 'Quê nhà NV085', N'Nội trợ', N'Người phụ thuộc'),
-- NV086
('NV086', N'Đào Văn Đức', N'Bố', 1948, '0920600171', N'Quê nhà NV086 (công trường)', N'Nông dân', N'Người phụ thuộc'),
('NV086', N'Nguyễn Thị Mai', N'Mẹ', 1950, '0920600172', N'Quê nhà NV086 (công trường)', N'Nội trợ', N'Người phụ thuộc'),
-- NV087
('NV087', N'Vũ Văn Long', N'Bố', 1950, '0920700173', 'Quê nhà NV087', N'Nông dân', N'Người phụ thuộc'),
('NV087', N'Hồ Thị Loan', N'Mẹ', 1952, '0920700174', 'Quê nhà NV087', N'Nội trợ', N'Người phụ thuộc'),
-- NV088
('NV088', N'Hồ Văn Đức', N'Bố', 1952, '0920800175', 'Quê nhà NV088', N'Thợ cơ khí', N'Người phụ thuộc'),
('NV088', N'Trần Thị Hằng', N'Mẹ', 1955, '0920800176', 'Quê nhà NV088', N'Buôn bán', N'Người phụ thuộc'),
-- NV089
('NV089', N'Trần Văn An', N'Bố', 1954, '0920900177', 'Quê nhà NV089', N'Công nhân (hưu)', N'Người phụ thuộc'),
('NV089', N'Nguyễn Thị Mai', N'Mẹ', 1957, '0920900178', 'Quê nhà NV089', N'Nội trợ', N'Người phụ thuộc'),
-- NV090
('NV090', N'Nguyễn Văn Hải', N'Bố', 1956, '0921000179', 'Quê nhà NV090', N'Bộ đội (hưu)', N'Người phụ thuộc'),
('NV090', N'Lê Thị Phương', N'Mẹ', 1959, '0921000180', 'Quê nhà NV090', N'Nội trợ', N'Người phụ thuộc'),
-- NV091
('NV091', N'Lê Văn Tâm', N'Bố', 1958, '0921100181', N'Quê nhà NV091 (công trường)', N'Công nhân (hưu)', N'Người phụ thuộc'),
('NV091', N'Phạm Thị Lan', N'Mẹ', 1960, '0921100182', N'Quê nhà NV091 (công trường)', N'Buôn bán', N'Người phụ thuộc'),
-- NV092
('NV092', N'Phạm Văn Dũng', N'Bố', 1960, '0921200183', 'Quê nhà NV092', N'Nông dân', N'Người phụ thuộc'),
('NV092', N'Đào Thị Hiền', N'Mẹ', 1963, '0921200184', 'Quê nhà NV092', N'Buôn bán', N'Người phụ thuộc'),
-- NV093
('NV093', N'Đào Văn Lợi', N'Bố', 1962, '0921300185', 'Quê nhà NV093', N'Thợ xây', N'Người phụ thuộc'),
('NV093', N'Vũ Thị Lan', N'Mẹ', 1965, '0921300186', 'Quê nhà NV093', N'Nội trợ', N'Người phụ thuộc'),
-- NV094
('NV094', N'Vũ Văn Thắng', N'Bố', 1964, '0921400187', 'Quê nhà NV094', N'Công nhân', N'Người phụ thuộc'),
('NV094', N'Hồ Thị Thu', N'Mẹ', 1967, '0921400188', 'Quê nhà NV094', N'Nội trợ', N'Người phụ thuộc'),
-- NV095
('NV095', N'Hồ Văn Tâm', N'Bố', 1966, '0921500189', 'Quê nhà NV095', N'Thợ điện', N'Người phụ thuộc'),
('NV095', N'Trần Thị Ngọc', N'Mẹ', 1969, '0921500190', 'Quê nhà NV095', N'Buôn bán nhỏ', N'Người phụ thuộc'),

('NV096', N'Lê Văn An', N'Bố', 1959, '0921600191', 'Quê nhà NV096', N'Nông dân', N'Người phụ thuộc'),
('NV096', N'Phạm Thị Hiền', N'Mẹ', 1962, '0921600192', 'Quê nhà NV096', N'Nội trợ', N'Người phụ thuộc'),
('NV097', N'Phạm Văn Lợi', N'Bố', 1961, '0921700193', 'Quê nhà NV097', N'Thợ mộc', N'Người phụ thuộc'),
('NV097', N'Đào Thị Mai', N'Mẹ', 1964, '0921700194', 'Quê nhà NV097', N'Buôn bán', N'Người phụ thuộc'),
('NV098', N'Đào Văn Tùng', N'Bố', 1963, '0921800195', 'Quê nhà NV098', N'Công an (hưu)', N'Người phụ thuộc'),
('NV098', N'Vũ Thị Thanh', N'Mẹ', 1966, '0921800196', 'Quê nhà NV098', N'Nội trợ', N'Người phụ thuộc'),
('NV099', N'Vũ Văn Đạt', N'Bố', 1965, '0921900197', 'Quê nhà NV099', N'Giáo viên (hưu)', N'Người phụ thuộc'),
('NV099', N'Hồ Thị Loan', N'Mẹ', 1968, '0921900198', 'Quê nhà NV099', N'Nội trợ', N'Người phụ thuộc'),
('NV100', N'Hồ Văn Đức', N'Bố', 1967, '0922000199', 'Quê nhà NV100', N'Kỹ sư', N'Người phụ thuộc'),
('NV100', N'Trần Thị Hằng', N'Mẹ', 1970, '0922000200', 'Quê nhà NV100', N'Nội trợ', N'Người phụ thuộc'),
('NV101', N'Trần Văn Tâm', N'Bố', 1962, '0922100201', 'Quê nhà NV101', N'Bộ đội (hưu)', N'Người phụ thuộc'),
('NV101', N'Nguyễn Thị Hoa', N'Mẹ', 1965, '0922100202', 'Quê nhà NV101', N'Buôn bán', N'Người phụ thuộc'),
('NV102', N'Nguyễn Văn Thắng', N'Bố', 1964, '0922200203', 'Quê nhà NV102', N'Thợ xây', N'Người phụ thuộc'),
('NV102', N'Lê Thị Lan', N'Mẹ', 1967, '0922200204', 'Quê nhà NV102', N'Nội trợ', N'Người phụ thuộc'),
('NV103', N'Lê Văn Hiếu', N'Bố', 1966, '0922300205', 'Quê nhà NV103', N'Công nhân', N'Người phụ thuộc'),
('NV103', N'Phạm Thị Mai', N'Mẹ', 1969, '0922300206', 'Quê nhà NV103', N'Nội trợ', N'Người phụ thuộc'),
('NV104', N'Phan Văn Lợi', N'Bố', 1968, '0922400207', 'Quê nhà NV104', N'Giáo viên', N'Người phụ thuộc'),
('NV104', N'Đỗ Thị Ánh', N'Mẹ', 1971, '0922400208', 'Quê nhà NV104', N'Nội trợ', N'Người phụ thuộc'),
('NV105', N'Đào Văn Phúc', N'Bố', 1960, '0922500209', 'Quê nhà NV105', N'Kỹ sư (hưu)', N'Người phụ thuộc'),
('NV105', N'Vũ Thị Thanh', N'Mẹ', 1963, '0922500210', 'Quê nhà NV105', N'Nội trợ', N'Người phụ thuộc'),
('NV106', N'Vũ Đình Lân', N'Bố', 1945, '0922600211', 'Quê nhà NV106', N'Nông dân', N'Người phụ thuộc'),
('NV106', N'Hoàng Thị Hồng', N'Mẹ', 1948, '0922600212', 'Quê nhà NV106', N'Nội trợ', N'Người phụ thuộc'),
('NV107', N'Hồ Văn Tâm', N'Bố', 1950, '0922700213', 'Quê nhà NV107', N'Thợ cơ khí', N'Người phụ thuộc'),
('NV107', N'Trần Thị Thu', N'Mẹ', 1953, '0922700214', 'Quê nhà NV107', N'Buôn bán', N'Người phụ thuộc'),
('NV108', N'Trần Văn An', N'Bố', 1952, '0922800215', 'Quê nhà NV108', N'Công nhân (hưu)', N'Người phụ thuộc'),
('NV108', N'Nguyễn Thị Mai', N'Mẹ', 1955, '0922800216', 'Quê nhà NV108', N'Nội trợ', N'Người phụ thuộc'),
('NV109', N'Nguyễn Văn Hải', N'Bố', 1954, '0922900217', 'Quê nhà NV109', N'Bộ đội (hưu)', N'Người phụ thuộc'),
('NV109', N'Lê Thị Phương', N'Mẹ', 1957, '0922900218', 'Quê nhà NV109', N'Nội trợ', N'Người phụ thuộc'),
('NV110', N'Lê Văn Tâm', N'Bố', 1956, '0923000219', 'Quê nhà NV110', N'Nông dân', N'Người phụ thuộc'),
('NV110', N'Phạm Thị Lan', N'Mẹ', 1959, '0923000220', 'Quê nhà NV110', N'Buôn bán', N'Người phụ thuộc'),
('NV111', N'Phạm Văn Dũng', N'Bố', 1958, '0923100221', 'Quê nhà NV111', N'Thợ xây', N'Người phụ thuộc'),
('NV111', N'Đào Thị Hiền', N'Mẹ', 1961, '0923100222', 'Quê nhà NV111', N'Nội trợ', N'Người phụ thuộc'),
('NV112', N'Đào Văn Lợi', N'Bố', 1960, '0923200223', 'Quê nhà NV112', N'Công nhân', N'Người phụ thuộc'),
('NV112', N'Vũ Thị Lan', N'Mẹ', 1963, '0923200224', 'Quê nhà NV112', N'Nội trợ', N'Người phụ thuộc'),
('NV113', N'Vũ Văn Thắng', N'Bố', 1962, '0923300225', 'Quê nhà NV113', N'Thợ điện', N'Người phụ thuộc'),
('NV113', N'Hồ Thị Thu', N'Mẹ', 1965, '0923300226', 'Quê nhà NV113', N'Buôn bán nhỏ', N'Người phụ thuộc'),
('NV114', N'Hồ Văn Tâm', N'Bố', 1964, '0923400227', 'Quê nhà NV114', N'Giáo viên (hưu)', N'Người phụ thuộc'),
('NV114', N'Trần Thị Ngọc', N'Mẹ', 1967, '0923400228', 'Quê nhà NV114', N'Nội trợ', N'Người phụ thuộc'),
('NV115', N'Trần Văn Long', N'Bố', 1966, '0923500229', 'Quê nhà NV115', N'Kỹ sư', N'Người phụ thuộc'),
('NV115', N'Nguyễn Thị Thảo', N'Mẹ', 1969, '0923500230', 'Quê nhà NV115', N'Nội trợ', N'Người phụ thuộc'),
('NV116', N'Bùi Văn Lợi', N'Bố', 1968, '0923600231', 'Quê nhà NV116', N'Công nhân (hưu)', N'Người phụ thuộc'),
('NV116', N'Phạm Thị Mai', N'Mẹ', 1971, '0923600232', 'Quê nhà NV116', N'Buôn bán', N'Người phụ thuộc'),
('NV117', N'Phạm Văn Cường', N'Bố', 1960, '0923700233', 'Quê nhà NV117', N'Bộ đội (hưu)', N'Người phụ thuộc'),
('NV117', N'Đào Thị Hằng', N'Mẹ', 1963, '0923700234', 'Quê nhà NV117', N'Nội trợ', N'Người phụ thuộc'),
('NV118', N'Đào Văn Đức', N'Bố', 1962, '0923800235', 'Quê nhà NV118', N'Giáo viên', N'Người phụ thuộc'),
('NV118', N'Vũ Thị Lan', N'Mẹ', 1965, '0923800236', 'Quê nhà NV118', N'Nội trợ', N'Người phụ thuộc'),
('NV119', N'Vũ Văn Tâm', N'Bố', 1964, '0923900237', 'Quê nhà NV119', N'Thợ xây', N'Người phụ thuộc'),
('NV119', N'Hồ Thị Kim', N'Mẹ', 1967, '0923900238', 'Quê nhà NV119', N'Buôn bán nhỏ', N'Người phụ thuộc'),
('NV120', N'Hồ Văn Lợi', N'Bố', 1966, '0924000239', 'Quê nhà NV120', N'Doanh nhân', N'Người phụ thuộc'),
('NV120', N'Trần Thị Nga', N'Mẹ', 1970, '0924000240', 'Quê nhà NV120', N'Giáo viên', N'Người phụ thuộc'),
('NV121', N'Hoàng Văn Hùng', N'Bố', 1955, '0924100241', 'Quê nhà NV121', N'Cán bộ hưu trí', N'Người phụ thuộc'),
('NV121', N'Lê Thị Ngọc', N'Mẹ', 1958, '0924100242', 'Quê nhà NV121', N'Nội trợ', N'Người phụ thuộc'),
('NV122', N'Lê Văn Phước', N'Bố', 1957, '0924200243', 'Quê nhà NV122', N'Công nhân', N'Người phụ thuộc'),
('NV122', N'Phạm Thị Thảo', N'Mẹ', 1960, '0924200244', 'Quê nhà NV122', N'Buôn bán', N'Người phụ thuộc'),
('NV123', N'Nguyễn Văn Thắng', N'Bố', 1959, '0924300245', 'Quê nhà NV123', N'Giáo viên (hưu)', N'Người phụ thuộc'),
('NV123', N'Đào Thị Mai', N'Mẹ', 1962, '0924300246', 'Quê nhà NV123', N'Nội trợ', N'Người phụ thuộc'),
('NV124', N'Đào Văn Tùng', N'Bố', 1961, '0924400247', 'Quê nhà NV124', N'Bộ đội (hưu)', N'Người phụ thuộc'),
('NV124', N'Vũ Thị Thanh', N'Mẹ', 1964, '0924400248', 'Quê nhà NV124', N'Nội trợ', N'Người phụ thuộc'),
('NV125', N'Vũ Văn Đạt', N'Bố', 1963, '0924500249', 'Quê nhà NV125', N'Thợ may', N'Người phụ thuộc'),
('NV125', N'Trần Thị Hiền', N'Mẹ', 1966, '0924500250', 'Quê nhà NV125', N'Nội trợ', N'Người phụ thuộc'),
('NV126', N'Trần Văn An', N'Bố', 1965, '0924600251', 'Quê nhà NV126', N'Cán bộ (hưu)', N'Người phụ thuộc'),
('NV126', N'Nguyễn Thị Hồng', N'Mẹ', 1968, '0924600252', 'Quê nhà NV126', N'Nội trợ', N'Người phụ thuộc'),
('NV127', N'Nguyễn Văn Phát', N'Bố', 1967, '0924700253', 'Quê nhà NV127', N'Công nhân', N'Người phụ thuộc'),
('NV127', N'Lê Thị Lan', N'Mẹ', 1970, '0924700254', 'Quê nhà NV127', N'Buôn bán', N'Người phụ thuộc'),
('NV128', N'Lê Văn Hiếu', N'Bố', 1958, '0924800255', 'Quê nhà NV128', N'Thợ điện', N'Người phụ thuộc'),
('NV128', N'Phạm Thị Anh', N'Mẹ', 1961, '0924800256', 'Quê nhà NV128', N'Nội trợ', N'Người phụ thuộc'),
('NV129', N'Đỗ Văn Long', N'Bố', 1960, '0924900257', 'Quê nhà NV129', N'Giáo viên (hưu)', N'Người phụ thuộc'),
('NV129', N'Vũ Thị Thu', N'Mẹ', 1963, '0924900258', 'Quê nhà NV129', N'Nội trợ', N'Người phụ thuộc'),
('NV130', N'Vũ Văn Lợi', N'Bố', 1962, '0925000259', 'Quê nhà NV130', N'Kỹ sư', N'Người phụ thuộc'),
('NV130', N'Hồ Thị Ngọc', N'Mẹ', 1965, '0925000260', 'Quê nhà NV130', N'Nội trợ', N'Người phụ thuộc'),
('NV131', N'Trần Văn Tâm', N'Bố', 1964, '0925100261', 'Quê nhà NV131', N'Công nhân', N'Người phụ thuộc'),
('NV131', N'Nguyễn Thị Mai', N'Mẹ', 1967, '0925100262', 'Quê nhà NV131', N'Buôn bán', N'Người phụ thuộc'),
('NV132', N'Nguyễn Văn Thắng', N'Bố', 1966, '0925200263', 'Quê nhà NV132', N'Bộ đội (hưu)', N'Người phụ thuộc'),
('NV132', N'Lê Thị Thảo', N'Mẹ', 1969, '0925200264', 'Quê nhà NV132', N'Nội trợ', N'Người phụ thuộc'),
('NV133', N'Lê Văn An', N'Bố', 1968, '0925300265', 'Quê nhà NV133', N'Thợ xây', N'Người phụ thuộc'),
('NV133', N'Phạm Thị Lan', N'Mẹ', 1971, '0925300266', 'Quê nhà NV133', N'Nội trợ', N'Người phụ thuộc'),
('NV134', N'Phạm Văn Tâm', N'Bố', 1960, '0925400267', 'Quê nhà NV134', N'Giáo viên', N'Người phụ thuộc'),
('NV134', N'Đào Thị Thanh', N'Mẹ', 1963, '0925400268', 'Quê nhà NV134', N'Nội trợ', N'Người phụ thuộc'),
('NV135', N'Võ Văn Dũng', N'Bố', 1962, '0925500269', 'Quê nhà NV135', N'Nông dân', N'Người phụ thuộc'),
('NV135', N'Mai Thị Lan', N'Mẹ', 1965, '0925500270', 'Quê nhà NV135', N'Nội trợ', N'Người phụ thuộc'),
('NV136', N'Trần Văn Đức', N'Bố', 1964, '0925600271', 'Quê nhà NV136', N'Lái xe', N'Người phụ thuộc'),
('NV136', N'Phạm Thị Hoài', N'Mẹ', 1967, '0925600272', 'Quê nhà NV136', N'Nhân viên văn phòng (hưu)', N'Người phụ thuộc'),
('NV137', N'Bùi Văn Tuyên', N'Bố', 1966, '0925700273', 'Quê nhà NV137', N'Bộ đội hưu trí', N'Người phụ thuộc'),
('NV137', N'Nguyễn Thị Lụa', N'Mẹ', 1969, '0925700274', 'Quê nhà NV137', N'Nội trợ', N'Người phụ thuộc'),
('NV138', N'Lê Văn Hiền', N'Bố', 1968, '0925800275', 'Quê nhà NV138', N'Tiểu thương', N'Người phụ thuộc'),
('NV138', N'Đinh Thị Tú', N'Mẹ', 1971, '0925800276', 'Quê nhà NV138', N'Tiểu thương', N'Người phụ thuộc'),
('NV139', N'Đinh Văn Nam', N'Bố', 1960, '0925900277', 'Quê nhà NV139', N'Công an (hưu)', N'Người phụ thuộc'),
('NV139', N'Cao Thị Hạnh', N'Mẹ', 1963, '0925900278', 'Quê nhà NV139', N'Nội trợ', N'Người phụ thuộc'),
('NV140', N'Nguyễn Văn Thắng', N'Bố', 1962, '0926000279', 'Quê nhà NV140', N'Thợ cơ khí', N'Người phụ thuộc'),
('NV140', N'Phan Thị Xuân', N'Mẹ', 1965, '0926000280', 'Quê nhà NV140', N'May mặc', N'Người phụ thuộc'),

-- NV001: Trần Đình Công
('NV001', N'Trần Đình Long', N'Con trai', 2000, NULL, N'25 Nguyễn Huệ, TP.HCM', N'Sinh viên', N''),
('NV001', N'Trần Thị Vân', N'Con gái', 2003, NULL, N'25 Nguyễn Huệ, TP.HCM', N'Học sinh', N''),
-- NV002: Lê Thị Hương
('NV002', N'Nguyễn Minh Quang', N'Con trai', 2005, NULL, N'12 Bến Vân Đồn, Q.4', N'Học sinh', N''),
-- NV003: Phạm Văn Cường
('NV003', N'Phạm Thị Yến', N'Con gái', 2008, NULL, N'55 Hai Bà Trưng, Hà Nội', N'Học sinh', N''),
-- NV004: Nguyễn Đức Anh
('NV004', N'Nguyễn Văn Hưng', N'Con trai', 2010, NULL, N'78 Lê Văn Sỹ, Q.3', N'Học sinh', N''),
('NV004', N'Nguyễn Thị Hà', N'Con gái', 2013, NULL, N'78 Lê Văn Sỹ, Q.3', N'Học sinh', N''),
-- NV006: Trần Minh Khôi
('NV006', N'Trần Minh Hoàng', N'Con trai', 2018, NULL, N'10 Võ Thị Sáu, Q.3', N'Mẫu giáo', N''),
-- NV008: Lê Quang Huy
('NV008', N'Lê Thị Bảo', N'Con gái', 2020, NULL, N'88 Phạm Ngọc Thạch, Q.3', N'Mẫu giáo', N''),
-- NV011: Hoàng Anh Dũng
('NV011', N'Hoàng Thị Ngọc', N'Con gái', 2016, NULL, N'213 Điện Biên Phủ, Q.3', N'Học sinh', N''),
-- NV014: Lê Đức Thắng
('NV014', N'Lê Văn Hiếu', N'Con trai', 2015, NULL, N'120 Nguyễn Đình Chiểu, Q.3', N'Học sinh', N''),
-- NV016: Đào Trung Kiên
('NV016', N'Đào Thị Thanh', N'Con gái', 2019, NULL, N'66 Lý Thường Kiệt, Q.10', N'Mẫu giáo', N''),
-- NV019: Trần Quang Lộc
('NV019', N'Trần Văn Long', N'Con trai', 2017, NULL, N'333 Xô Viết Nghệ Tĩnh, Q. Bình Thạnh', N'Học sinh', N''),
-- NV022: Đỗ Minh Quân
('NV022', N'Đỗ Thị Nguyệt', N'Con gái', 2015, NULL, N'666 Lạc Long Quân, Q.Tân Bình', N'Học sinh', N''),
-- NV025: Trần Văn Thọ
('NV025', N'Trần Văn Tâm', N'Con trai', 2021, NULL, N'100 Hai Bà Trưng, Q.1', N'Sơ sinh', N''),
-- NV029: Vũ Loan
('NV029', N'Nguyễn Văn Phúc', N'Con trai', 2022, NULL, N'104 Hai Bà Trưng, Q.1', N'Sơ sinh', N''),
-- NV030: Hồ Dũng
('NV030', N'Hồ Thị Minh', N'Con gái', 2018, NULL, N'105 Hai Bà Trưng, Q.1', N'Mẫu giáo', N''),
-- NV037: Nguyễn Tú
('NV037', N'Trần Văn Nam', N'Con trai', 2020, NULL, N'112 Hai Bà Trưng, Q.1', N'Mẫu giáo', N''),
-- NV041: Nguyễn Trung Hiếu
('NV041', N'Nguyễn Thị An', N'Con gái', 2012, NULL, N'99 Phan Đăng Lưu, Q. Phú Nhuận', N'Học sinh', N''),
('NV041', N'Nguyễn Văn Minh', N'Con trai', 2015, NULL, N'99 Phan Đăng Lưu, Q. Phú Nhuận', N'Học sinh', N''),
-- NV042: Mai Thanh Tùng
('NV042', N'Mai Thị Thảo', N'Con gái', 2016, NULL, N'100 Cao Thắng, Q.3', N'Học sinh', N''),
-- NV046: Trần Văn Long
('NV046', N'Trần Văn Đức', N'Con trai', 2014, NULL, N'50 Đinh Tiên Hoàng, Q.1', N'Học sinh', N''),
('NV046', N'Trần Thị Hiền', N'Con gái', 2017, NULL, N'50 Đinh Tiên Hoàng, Q.1', N'Học sinh', N''),
-- NV056: Phan Ngọc Hiền
('NV056', N'Nguyễn Minh An', N'Con trai', 2013, NULL, N'145 Tôn Đức Thắng, Q.1', N'Học sinh', N''),
-- NV061: Trần Minh Tâm
('NV061', N'Trần Thị Mai', N'Con gái', 2015, NULL, N'170 Lý Thường Kiệt, Q.10', N'Học sinh', N''),
-- NV071: Nguyễn Quang Minh
('NV071', N'Nguyễn Văn Thắng', N'Con trai', 2011, NULL, N'123 Nguyễn Văn Linh, Q.7', N'Học sinh', N''),
('NV071', N'Nguyễn Thị Lan', N'Con gái', 2016, NULL, N'123 Nguyễn Văn Linh, Q.7', N'Học sinh', N''),
-- NV077: Trần Văn Long
('NV077', N'Trần Minh Hải', N'Con trai', 2013, NULL, N'129 Quốc Hương, Q.2', N'Học sinh', N''),
-- NV086: Đào Văn Tài
('NV086', N'Đào Văn An', N'Con trai', 2002, NULL, N'Quê nhà NV086', N'Sinh viên', N''),
-- NV090: Nguyễn Văn Sơn
('NV090', N'Nguyễn Thị Hoa', N'Con gái', 2010, NULL, N'Quê nhà NV090', N'Học sinh', N''),
-- NV095: Hồ Văn Lợi
('NV095', N'Hồ Văn Minh', N'Con trai', 2022, NULL, N'Quê nhà NV095', N'Sơ sinh', N''),
-- NV106: Vũ Đình Hùng
('NV106', N'Vũ Đình Dũng', N'Con trai', 1995, NULL, N'350 Lê Hồng Phong, Q.10', N'Kỹ sư', N'Đã đi làm'),
('NV106', N'Vũ Thị An', N'Con gái', 1998, NULL, N'350 Lê Hồng Phong, Q.10', N'Giáo viên', N'Đã đi làm'),
-- NV121: Hoàng Văn Tuấn
('NV121', N'Hoàng Thị Ngọc', N'Con gái', 2010, NULL, N'400 Trường Chinh, Q.Tân Bình', N'Học sinh', N''),
-- NV123: Nguyễn Minh Khang
('NV123', N'Nguyễn Văn Lợi', N'Con trai', 2015, NULL, N'402 Trường Chinh, Q.Tân Bình', N'Học sinh', N'');

INSERT INTO KYNANG (MAKN, TENKN) VALUES
-- Nhóm Quản lý & Dự án
('KN001', N'Lập kế hoạch & Quản lý Tiến độ (Primavera/MS Project)'),
('KN002', N'Quản lý Chi phí & Hợp đồng (Thanh toán, Quyết toán)'),
('KN003', N'Quản lý Chất lượng (QA/QC & Hệ thống ISO)'),
('KN004', N'Giao tiếp, Đàm phán & Thuyết trình'),
('KN005', N'Quản lý An toàn, Sức khỏe & Môi trường (HSE) & PCCC'),
('KN016', N'Quản lý Rủi ro & Giải quyết Khủng hoảng'),
('KN017', N'Quản lý Thầu phụ & Nhà cung cấp'),

-- Nhóm Kỹ thuật Chuyên môn
('KN006', N'Đọc & Phân tích Bản vẽ Kỹ thuật chuyên sâu'),
('KN007', N'Tính toán Kết cấu & Bóc tách Khối lượng (QS)'),
('KN008', N'Sử dụng Phần mềm Thiết kế & Mô hình (AutoCAD, Revit)'),
('KN009', N'Nghiệm thu Vật liệu & Công trình (Test vật liệu)'),
('KN010', N'Kỹ thuật Thi công Chuyên sâu (Formwork, Erection, Finishing)'),

-- Nhóm Chấp hành & An toàn
('KN014', N'Pháp luật Xây dựng & Tiêu chuẩn Quốc gia/Quốc tế'),
('KN015', N'Thực hành An toàn Lao động Cơ bản (Sử dụng BHLĐ, 5S)'),

-- Nhóm Kỹ năng Hỗ trợ
('KN011', N'Ngoại ngữ (Tiếng Anh Kỹ thuật)'),
('KN012', N'Tin học Văn phòng (Word, Excel nâng cao)'),
('KN013', N'Làm việc Nhóm & Thích ứng với môi trường áp lực'),

-- NHÓM MỚI: Quản lý Nhân sự & Phát triển Nguồn lực (Bổ sung theo yêu cầu)
('KN018', N'Hoạch định Nguồn nhân lực & Quản lý Thay đổi'),
('KN019', N'Tuyển dụng & Giữ chân nhân tài trong lĩnh vực Xây dựng'),
('KN020', N'Đánh giá Năng lực & Xây dựng Lộ trình Phát triển (L&D)'),
('KN021', N'Quản lý Quan hệ Lao động, Kỷ luật & Giải quyết Tranh chấp');
--YÊU CẦU KĨ NĂNG--
INSERT INTO YEUCAU_KYNANG (MACV, MAKN, MUCDO) VALUES
('TGĐ', 'KN004', 3), -- Giao tiếp, Đàm phán (Tối quan trọng)
('TGĐ', 'KN016', 3), -- Quản lý Rủi ro & Khủng hoảng (Tối quan trọng)
('TGĐ', 'KN018', 3), -- Hoạch định NNL & Quản lý Thay đổi (Chiến lược)
('TGĐ', 'KN001', 2), -- Lập kế hoạch & Tiến độ (Hiểu biết)
('TGĐ', 'KN002', 2), -- Quản lý Chi phí & Hợp đồng (Hiểu biết)
('PGD', 'KN004', 3),
('PGD', 'KN016', 2),
('PGD', 'KN001', 3), -- Quản lý dự án/Tiến độ thường là vai trò chính của PGD
('PGD', 'KN002', 3);

INSERT INTO YEUCAU_KYNANG (MACV, MAKN, MUCDO) VALUES
('GĐDA', 'KN001', 3), -- Lập kế hoạch & Tiến độ
('GĐDA', 'KN002', 3), -- Quản lý Chi phí & Hợp đồng
('GĐDA', 'KN004', 3), -- Giao tiếp, Đàm phán
('GĐDA', 'KN017', 3), -- Quản lý Thầu phụ
('GĐDA', 'KN003', 2), -- Quản lý Chất lượng
('GĐDA', 'KN016', 2), -- Quản lý Rủi ro
('PQLDA', 'KN001', 3),
('PQLDA', 'KN002', 2),
('PQLDA', 'KN010', 2); -- Kỹ thuật Thi công Chuyên sâu (để hỗ trợ GĐDA)

INSERT INTO YEUCAU_KYNANG (MACV, MAKN, MUCDO) VALUES
('CHDA', 'KN010', 3), -- Kỹ thuật Thi công Chuyên sâu
('CHDA', 'KN005', 3), -- Quản lý An toàn, HSE & PCCC
('CHDA', 'KN006', 3), -- Đọc & Phân tích Bản vẽ Kỹ thuật
('CHDA', 'KN013', 3), -- Làm việc Nhóm & Thích ứng (Lãnh đạo hiện trường)
('CHDA', 'KN014', 2), -- Pháp luật Xây dựng
('KSTCCT', 'KN010', 3),
('KSTCCT', 'KN006', 3),
('KSTCCT', 'KN003', 2), -- Quản lý Chất lượng
('KSTCCT', 'KN009', 2); -- Nghiệm thu Vật liệu

INSERT INTO YEUCAU_KYNANG (MACV, MAKN, MUCDO) VALUES
('KSKT', 'KN007', 3), -- Tính toán Kết cấu & Bóc tách (Core)
('KSKT', 'KN008', 3), -- Sử dụng Phần mềm Thiết kế & Mô hình (Core)
('KSKT', 'KN006', 3), -- Đọc & Phân tích Bản vẽ
('KSKT', 'KN011', 2), -- Ngoại ngữ (Đọc tiêu chuẩn, tài liệu)
('KSGS', 'KN009', 3), -- Nghiệm thu Vật liệu & Công trình (Core)
('KSGS', 'KN006', 3), -- Đọc & Phân tích Bản vẽ
('KSGS', 'KN010', 2), -- Kỹ thuật Thi công (Cần để giám sát)
('KSGS', 'KN015', 2); -- An toàn Lao động Cơ bản

INSERT INTO YEUCAU_KYNANG (MACV, MAKN, MUCDO) VALUES
('NVHC', 'KN012', 3), -- Tin học Văn phòng (Bắt buộc)
('NVHC', 'KN019', 3), -- Tuyển dụng & Giữ chân nhân tài (Core HR)
('NVHC', 'KN021', 2), -- Quản lý Quan hệ Lao động
('NVHC', 'KN020', 1); -- Đánh giá Năng lực (Cơ bản)

INSERT INTO YEUCAU_KYNANG (MACV, MAKN, MUCDO) VALUES
('KSCV', 'KN006', 3), -- Đọc & Phân tích Bản vẽ
('KSCV', 'KN007', 2), -- Tính toán Kết cấu (Kỹ sư tổng hợp)
('KSCV', 'KN011', 3), -- Ngoại ngữ (Tiếp cận công nghệ mới)
('KSCV', 'KN012', 2), -- Tin học Văn phòng
('KSCU', 'KN017', 3), -- Quản lý Thầu phụ & Nhà cung cấp (Core)
('KSCU', 'KN002', 2), -- Quản lý Chi phí & Hợp đồng (Đàm phán giá)
('KSCU', 'KN009', 2), -- Nghiệm thu Vật liệu (Kiểm tra chất lượng đầu vào)
('KSCU', 'KN012', 3); -- Tin học Văn phòng (Quản lý đơn hàng, báo cáo)


INSERT INTO YEUCAU_KYNANG (MACV, MAKN, MUCDO) VALUES
('NVKD', 'KN004', 3), -- Giao tiếp, Đàm phán & Thuyết trình (Bắt buộc)
('NVKD', 'KN012', 2), -- Tin học Văn phòng (Làm proposal, báo cáo)
('NVKD', 'KN011', 2), -- Ngoại ngữ (Tiếp xúc khách hàng nước ngoài)
('NVKD', 'KN014', 1); -- Pháp luật Xây dựng (Nền tảng hợp đồng)

INSERT INTO YEUCAU_KYNANG (MACV, MAKN, MUCDO) VALUES
('TD', 'KN013', 3), -- Làm việc Nhóm & Thích ứng (Lãnh đạo nhóm nhỏ)
('TD', 'KN010', 2), -- Kỹ thuật Thi công (Cần để hướng dẫn)
('TD', 'KN015', 2), -- Thực hành An toàn Lao động Cơ bản
('TD', 'KN006', 2); -- Đọc & Phân tích Bản vẽ (Cơ bản)

INSERT INTO YEUCAU_KYNANG (MACV, MAKN, MUCDO) VALUES
('NVTC', 'KN002', 3), -- Quản lý Chi phí & Hợp đồng (Core)
('NVTC', 'KN012', 3), -- Tin học Văn phòng (Excel nâng cao)
('NVTC', 'KN007', 1), -- Tính toán Khối lượng (Hiểu biết cơ bản về khối lượng)
('NVPL', 'KN014', 3), -- Pháp luật Xây dựng & Tiêu chuẩn Quốc gia/Quốc tế (Core)
('NVPL', 'KN002', 3), -- Quản lý Hợp đồng (Core)
('NVPL', 'KN004', 2), -- Giao tiếp, Đàm phán
('NVPL', 'KN012', 2);

INSERT INTO YEUCAU_KYNANG (MACV, MAKN, MUCDO) VALUES
('NVKTNB', 'KN002', 3), -- Quản lý Chi phí & Hợp đồng (Kiểm tra tài chính)
('NVKTNB', 'KN003', 2), -- Quản lý Chất lượng (Kiểm tra quy trình)
('NVKTNB', 'KN016', 2), -- Quản lý Rủi ro (Đánh giá rủi ro)
('NVKTNB', 'KN012', 3); -- Tin học Văn phòng (Phân tích dữ liệu)

INSERT INTO YEUCAU_KYNANG (MACV, MAKN, MUCDO) VALUES
('TKL', 'KN012', 2), -- Thủ kho/Thủ quỹ: Tin học Văn phòng (Quản lý nhập xuất)
('TKL', 'KN009', 1), -- Nghiệm thu Vật liệu (Kiểm tra số lượng, tem nhãn cơ bản)
('TKL', 'KN015', 1),
('CNLT', 'KN015', 3), -- Công nhân Lành nghề: An toàn Lao động Cơ bản (Bắt buộc)
('CNLT', 'KN013', 2), -- Làm việc Nhóm
('CNLT', 'KN010', 1), -- Kỹ thuật Thi công Chuyên sâu (Cơ bản)
('NVTV', 'KN012', 1), -- Nhân viên Tập sự: Tin học Văn phòng
('NVTV', 'KN013', 1), -- Làm việc Nhóm
('NVTV', 'KN011', 1); -- Ngoại ngữ (Cơ bản)

---- THÊM BẰNG CẤP ----
INSERT INTO BANGCAP (MABC, TENBC) VALUES
('THPT', N'Tốt nghiệp Trung học Phổ thông'),
('DA', N'Đại học (Chung)'),
('TS', N'Thạc sĩ'),
('TSi', N'Tiến sĩ'),
('DHL', N'Đại học Luật'),
('QTKD', N'Thạc sĩ Quản trị Kinh doanh'),
('SV', N'Sinh viên (Thực tập/Bán thời gian)'),
-- Chứng chỉ ngoại ngữ/kỹ năng văn phòng
('IELTS', N'Chứng chỉ IELTS'),
('TOEIC', N'Chứng chỉ TOEIC'),
('MOS', N'Chứng chỉ Tin học MOS'),
('PMP', N'Chứng chỉ Quản lý Dự án PMP'),
-- Bổ sung các chứng chỉ liên quan đến Xây dựng/Thiết kế/Hội họa ứng dụng
('CAD', N'Chứng chỉ sử dụng AutoCAD/Thiết kế kỹ thuật 2D'),
('REVIT', N'Chứng chỉ Autodesk Revit (Mô hình BIM)'),
('SKETCHUP', N'Chứng chỉ Google SketchUp/Thiết kế 3D'),
('KTS', N'Chứng chỉ Hành nghề Kiến trúc sư'),
('KSXD', N'Chứng chỉ Hành nghề Kỹ sư Xây dựng'),
('ATLD', N'Chứng chỉ An toàn Lao động');

--- BẰNG CẤP NHÂN VIÊN ---
INSERT INTO BANGCAPNV (MANV, MABC, NGAYCAP) VALUES
-- Lãnh đạo cấp cao (NV001 - NV003)
('NV001', 'TS', '2005-10-01'), 
('NV001', 'QTKD', '2006-05-10'),
('NV001', 'PMP', '2015-03-20'),
('NV002', 'TS', '2008-11-20'),
('NV002', 'IELTS', '2016-04-15'),
('NV003', 'DA', '2004-12-30'),
('NV003', 'PMP', '2017-09-01'),
-- Quản lý dự án & Kỹ sư Giám sát (NV004 - NV040)
('NV004', 'DA', '2008-08-01'),
('NV004', 'PMP', '2018-05-10'),
('NV005', 'DA', '2014-06-25'),
('NV005', 'CAD', '2017-01-01'),
('NV006', 'DA', '2016-07-01'),
('NV006', 'KSXD', '2019-01-01'),
('NV007', 'DA', '2018-04-01'),
('NV008', 'DA', '2017-08-01'),
('NV009', 'DA', '2019-02-01'),
('NV010', 'DA', '2019-12-01'),
('NV011', 'DA', '2013-05-15'),
('NV011', 'KSXD', '2019-01-01'),
('NV012', 'DA', '2017-05-01'),
('NV013', 'DA', '2019-03-01'),
('NV014', 'TS', '2012-05-01'),
('NV014', 'PMP', '2016-08-01'),
('NV014', 'REVIT', '2018-03-01'),
('NV015', 'DA', '2020-12-01'),
('NV016', 'DA', '2015-06-01'),
('NV016', 'KSXD', '2018-01-01'),
('NV017', 'DA', '2018-01-01'),
('NV018', 'DA', '2020-04-01'),
('NV019', 'DA', '2013-10-01'),
('NV020', 'DA', '2017-09-01'),
('NV021', 'DA', '2019-06-01'),
('NV022', 'DA', '2014-12-01'),
('NV022', 'TOEIC', '2016-09-01'),
('NV023', 'DA', '2016-08-01'),
('NV023', 'ATLD', '2019-05-01'),
('NV024', 'DA', '2018-10-01'),
('NV025', 'DA', '2016-12-01'),
('NV026', 'DA', '2018-02-01'),
('NV027', 'DA', '2019-04-01'),
('NV028', 'DA', '2017-06-01'),
('NV029', 'DA', '2019-08-01'),
('NV030', 'DA', '2016-10-01'),
('NV031', 'DA', '2018-01-01'),
('NV032', 'DA', '2019-03-01'),
('NV033', 'DA', '2020-05-01'),
('NV034', 'DA', '2017-07-01'),
('NV035', 'DA', '2019-09-01'),
('NV036', 'DA', '2016-11-01'),
('NV037', 'DA', '2018-02-01'),
('NV038', 'DA', '2019-04-01'),
('NV039', 'DA', '2020-06-01'),
('NV040', 'DA', '2017-08-01'),

-- Kỹ sư, Chuyên viên phòng Kỹ thuật (NV041 - NV055)
('NV041', 'TS', '2008-09-01'),
('NV041', 'KTS', '2015-01-01'),
('NV042', 'DA', '2011-10-01'),
('NV042', 'KSXD', '2016-01-01'),
('NV043', 'DA', '2014-05-01'),
('NV044', 'DA', '2016-11-01'),
('NV045', 'DA', '2018-03-01'),
('NV045', 'CAD', '2020-05-01'),
('NV046', 'TSi', '2010-09-01'), 
('NV046', 'IELTS', '2011-01-01'),
('NV047', 'TS', '2015-07-01'),
('NV047', 'REVIT', '2018-07-01'),
('NV048', 'DA', '2017-04-01'),
('NV049', 'DA', '2019-10-01'),
('NV050', 'DA', '2014-01-01'),
('NV050', 'KSXD', '2017-02-01'),
('NV051', 'DA', '2016-03-01'),
('NV052', 'DA', '2018-07-01'),
('NV053', 'DA', '2020-09-01'),
('NV054', 'TS', '2015-05-01'),
('NV055', 'DA', '2017-11-01'),
('NV055', 'KSXD', '2020-01-01'),

-- Hành chính, Tài chính, Pháp chế, Kiểm toán (NV056 - NV070)
('NV056', 'TS', '2010-10-01'),
('NV056', 'MOS', '2018-01-01'),
('NV057', 'DA', '2014-12-01'),
('NV058', 'TS', '2014-05-01'),
('NV058', 'TOEIC', '2017-03-01'),
('NV059', 'DA', '2018-02-01'),
('NV060', 'DA', '2020-04-01'),
('NV060', 'MOS', '2021-01-01'),
('NV061', 'DHL', '2012-10-01'), 
('NV061', 'TS', '2015-01-01'),
('NV061', 'MOS', '2017-01-01'),
('NV062', 'DHL', '2015-08-01'),
('NV063', 'DA', '2017-03-01'),
('NV064', 'TS', '2015-12-01'),
('NV064', 'MOS', '2019-01-01'),
('NV065', 'DA', '2019-01-01'),
('NV066', 'DA', '2013-07-01'),
('NV067', 'DA', '2016-09-01'),
('NV068', 'DA', '2018-06-01'),
('NV069', 'DA', '2020-08-01'),
('NV070', 'DA', '2021-10-01'),

-- Kinh doanh, Marketing & Hậu mãi (NV071 - NV085)
('NV071', 'QTKD', '2009-05-01'),
('NV071', 'TOEIC', '2016-01-01'),
('NV072', 'DA', '2013-08-01'),
('NV073', 'DA', '2015-10-01'),
('NV074', 'DA', '2016-12-01'),
('NV075', 'TS', '2015-05-01'),
('NV075', 'IELTS', '2018-06-01'),
('NV076', 'DA', '2018-07-01'),
('NV077', 'DA', '2013-01-01'),
('NV078', 'DA', '2017-03-01'),
('NV079', 'DA', '2015-05-01'),
('NV080', 'DA', '2018-09-01'),
('NV081', 'DA', '2019-11-01'),
('NV082', 'DA', '2021-02-01'),
('NV083', 'DA', '2015-07-01'),
('NV084', 'DA', '2016-10-01'),
('NV085', 'DA', '2017-11-01'),

-- Công nhân (NV086 - NV100)
('NV086', 'THPT', '2004-06-01'),
('NV086', 'ATLD', '2010-01-01'),
('NV087', 'THPT', '2005-06-01'),
('NV088', 'THPT', '2006-06-01'),
('NV089', 'THPT', '2007-06-01'),
('NV090', 'THPT', '2008-06-01'),
('NV090', 'ATLD', '2015-01-01'),
('NV091', 'THPT', '2009-06-01'),
('NV092', 'THPT', '2010-06-01'),
('NV093', 'THPT', '2011-06-01'),
('NV094', 'THPT', '2012-06-01'),
('NV095', 'THPT', '2013-06-01'),
('NV096', 'THPT', '2014-06-01'),
('NV097', 'THPT', '2004-06-01'),
('NV098', 'THPT', '2005-06-01'),
('NV099', 'THPT', '2006-06-01'),
('NV100', 'THPT', '2007-06-01'),

-- Nhân viên Part-time/Chuyên gia (NV101 - NV120)
('NV101', 'SV', '2023-01-01'),
('NV102', 'SV', '2023-03-03'),
('NV103', 'SV', '2023-05-05'),
('NV104', 'SV', '2023-07-07'),
('NV105', 'SV', '2023-09-09'),
('NV106', 'TS', '2019-01-01'),
('NV106', 'KTS', '2022-01-01'),
('NV107', 'TSi', '2021-01-01'),
('NV107', 'DHL', '2016-01-01'),
('NV108', 'DA', '2010-01-01'),
('NV109', 'SV', '2023-05-17'),
('NV110', 'SV', '2023-07-19'),
('NV111', 'SV', '2023-09-21'),
('NV112', 'SV', '2023-11-23'),
('NV113', 'SV', '2024-01-25'),
('NV114', 'TS', '2022-01-01'),
('NV114', 'KSXD', '2023-01-01'),
('NV115', 'TSi', '2020-05-01'),
('NV116', 'DA', '2015-07-01'),
('NV117', 'SV', '2024-09-02'),
('NV118', 'SV', '2023-11-04'),
('NV119', 'SV', '2024-12-06'),
('NV120', 'SV', '2023-02-08'),

-- Nhân viên đã nghỉ việc (NV121 - NV140)
('NV121', 'DA', '2009-01-01'),
('NV122', 'DA', '2010-01-01'),
('NV123', 'DA', '2011-05-01'),
('NV124', 'DA', '2012-07-01'),
('NV125', 'DA', '2013-09-01'),
('NV126', 'DA', '2014-11-01'),
('NV127', 'DA', '2015-01-01'),
('NV128', 'THPT', '2005-01-01'),
('NV129', 'DA', '2017-05-01'),
('NV130', 'DA', '2018-07-01'),
('NV131', 'SV', '2020-01-01'),
('NV132', 'SV', '2021-03-01'),
('NV133', 'SV', '2021-05-01'),
('NV134', 'SV', '2021-07-01'),
('NV135', 'THPT', '2020-01-01'),
('NV136', 'SV', '2021-10-01'),
('NV137', 'SV', '2022-01-01'),
('NV138', 'SV', '2022-03-01'),
('NV139', 'SV', '2022-05-01'),
('NV140', 'SV', '2022-07-01');
---THÊM HỢP ĐỒNG ---
INSERT INTO HOPDONG (MAHD, MANV, LOAIHD, NGAYKY, NGAYHETHAN, LUONGTHOATHUAN, TRANGTHAI) VALUES
-- 1. Hợp đồng Nhân viên Chính thức (NV001 - NV100)
-- 1.1. Chính thức Đang làm việc (NV001 - NV085)
('HD001', 'NV001', N'Không xác định thời hạn', '2010-01-01', NULL, 50000000, N'Có hiệu lực'),
('HD002', 'NV002', N'Không xác định thời hạn', '2005-06-15', NULL, 45000000, N'Có hiệu lực'),
('HD003', 'NV003', N'Không xác định thời hạn', '2008-03-20', NULL, 38000000, N'Có hiệu lực'),
('HD004', 'NV004', N'Không xác định thời hạn', '2010-08-01', NULL, 30000000, N'Có hiệu lực'),
('HD005', 'NV005', N'Không xác định thời hạn', '2014-06-25', NULL, 25000000, N'Có hiệu lực'),
('HD006', 'NV006', N'Không xác định thời hạn', '2016-07-01', NULL, 18000000, N'Có hiệu lực'),
('HD007', 'NV007', N'Không xác định thời hạn', '2018-04-01', NULL, 17000000, N'Có hiệu lực'),
('HD008', 'NV008', N'Không xác định thời hạn', '2017-08-01', NULL, 17500000, N'Có hiệu lực'),
('HD009', 'NV009', N'Hợp đồng 36 tháng', '2019-02-01', '2022-02-01', 16000000, N'Đã tái ký'), -- Hợp đồng cũ
('HD010', 'NV009', N'Không xác định thời hạn', '2022-02-02', NULL, 18000000, N'Có hiệu lực'), -- Hợp đồng tái ký
('HD011', 'NV010', N'Hợp đồng 36 tháng', '2019-12-01', '2022-12-01', 15500000, N'Đã tái ký'),
('HD012', 'NV010', N'Không xác định thời hạn', '2022-12-02', NULL, 17500000, N'Có hiệu lực'),
('HD013', 'NV011', N'Không xác định thời hạn', '2013-05-15', NULL, 28000000, N'Có hiệu lực'),
('HD014', 'NV012', N'Hợp đồng 36 tháng', '2017-05-01', '2020-05-01', 16500000, N'Đã tái ký'),
('HD015', 'NV012', N'Không xác định thời hạn', '2020-05-02', NULL, 18500000, N'Có hiệu lực'),
('HD016', 'NV013', N'Hợp đồng 36 tháng', '2019-03-01', '2022-03-01', 15800000, N'Đã tái ký'),
('HD017', 'NV013', N'Không xác định thời hạn', '2022-03-02', NULL, 17800000, N'Có hiệu lực'),
('HD018', 'NV014', N'Không xác định thời hạn', '2012-05-01', NULL, 26000000, N'Có hiệu lực'),
('HD019', 'NV015', N'Hợp đồng 36 tháng', '2020-12-01', '2023-12-01', 15000000, N'Đã tái ký'),
('HD020', 'NV015', N'Không xác định thời hạn', '2023-12-02', NULL, 17000000, N'Có hiệu lực'),
('HD021', 'NV016', N'Không xác định thời hạn', '2015-06-01', NULL, 18500000, N'Có hiệu lực'),
('HD022', 'NV017', N'Không xác định thời hạn', '2018-01-01', NULL, 16800000, N'Có hiệu lực'),
('HD023', 'NV018', N'Hợp đồng 36 tháng', '2020-04-01', '2023-04-01', 15200000, N'Đã tái ký'),
('HD024', 'NV018', N'Không xác định thời hạn', '2023-04-02', NULL, 17200000, N'Có hiệu lực'),
('HD025', 'NV019', N'Không xác định thời hạn', '2013-10-01', NULL, 27000000, N'Có hiệu lực'),
('HD026', 'NV020', N'Không xác định thời hạn', '2017-09-01', NULL, 16200000, N'Có hiệu lực'),
('HD027', 'NV021', N'Không xác định thời hạn', '2019-06-01', NULL, 15600000, N'Có hiệu lực'),
('HD028', 'NV022', N'Không xác định thời hạn', '2014-12-01', NULL, 24000000, N'Có hiệu lực'),
('HD029', 'NV023', N'Không xác định thời hạn', '2016-08-01', NULL, 16000000, N'Có hiệu lực'),
('HD030', 'NV024', N'Không xác định thời hạn', '2018-10-01', NULL, 15800000, N'Có hiệu lực'),
('HD031', 'NV025', N'Không xác định thời hạn', '2016-12-01', NULL, 16500000, N'Có hiệu lực'),
('HD032', 'NV026', N'Không xác định thời hạn', '2018-02-01', NULL, 15500000, N'Có hiệu lực'),
('HD033', 'NV027', N'Hợp đồng 36 tháng', '2019-04-01', '2022-04-01', 15200000, N'Đã tái ký'),
('HD034', 'NV027', N'Không xác định thời hạn', '2022-04-02', NULL, 17200000, N'Có hiệu lực'),
('HD035', 'NV028', N'Không xác định thời hạn', '2017-06-01', NULL, 16800000, N'Có hiệu lực'),
('HD036', 'NV029', N'Hợp đồng 36 tháng', '2019-08-01', '2022-08-01', 15000000, N'Đã tái ký'),
('HD037', 'NV029', N'Không xác định thời hạn', '2022-08-02', NULL, 17000000, N'Có hiệu lực'),
('HD038', 'NV030', N'Không xác định thời hạn', '2016-10-01', NULL, 16200000, N'Có hiệu lực'),
('HD039', 'NV031', N'Không xác định thời hạn', '2018-01-01', NULL, 15700000, N'Có hiệu lực'),
('HD040', 'NV032', N'Không xác định thời hạn', '2019-03-01', NULL, 15100000, N'Có hiệu lực'),
('HD041', 'NV033', N'Hợp đồng 36 tháng', '2020-05-01', '2023-05-01', 14800000, N'Đã tái ký'),
('HD042', 'NV033', N'Không xác định thời hạn', '2023-05-02', NULL, 16800000, N'Có hiệu lực'),
('HD043', 'NV034', N'Không xác định thời hạn', '2017-07-01', NULL, 16400000, N'Có hiệu lực'),
('HD044', 'NV035', N'Không xác định thời hạn', '2019-09-01', NULL, 14900000, N'Có hiệu lực'),
('HD045', 'NV036', N'Không xác định thời hạn', '2016-11-01', NULL, 16100000, N'Có hiệu lực'),
('HD046', 'NV037', N'Không xác định thời hạn', '2018-02-01', NULL, 15400000, N'Có hiệu lực'),
('HD047', 'NV038', N'Không xác định thời hạn', '2019-04-01', NULL, 15000000, N'Có hiệu lực'),
('HD048', 'NV039', N'Hợp đồng 36 tháng', '2020-06-01', '2023-06-01', 14700000, N'Đã tái ký'),
('HD049', 'NV039', N'Không xác định thời hạn', '2023-06-02', NULL, 16700000, N'Có hiệu lực'),
('HD050', 'NV040', N'Không xác định thời hạn', '2017-08-01', NULL, 16300000, N'Có hiệu lực'),

-- 1.2. Chính thức Đang làm việc (NV041 - NV085)
('HD051', 'NV041', N'Không xác định thời hạn', '2008-09-01', NULL, 32000000, N'Có hiệu lực'),
('HD052', 'NV042', N'Không xác định thời hạn', '2011-10-01', NULL, 25000000, N'Có hiệu lực'),
('HD053', 'NV043', N'Không xác định thời hạn', '2014-05-01', NULL, 20000000, N'Có hiệu lực'),
('HD054', 'NV044', N'Không xác định thời hạn', '2016-11-01', NULL, 18000000, N'Có hiệu lực'),
('HD055', 'NV045', N'Không xác định thời hạn', '2018-03-01', NULL, 17000000, N'Có hiệu lực'),
('HD056', 'NV046', N'Không xác định thời hạn', '2010-09-01', NULL, 28000000, N'Có hiệu lực'),
('HD057', 'NV047', N'Không xác định thời hạn', '2015-07-01', NULL, 22000000, N'Có hiệu lực'),
('HD058', 'NV048', N'Không xác định thời hạn', '2017-04-01', NULL, 19000000, N'Có hiệu lực'),
('HD059', 'NV049', N'Không xác định thời hạn', '2019-10-01', NULL, 16500000, N'Có hiệu lực'),
('HD060', 'NV050', N'Không xác định thời hạn', '2014-01-01', NULL, 21000000, N'Có hiệu lực'),
('HD061', 'NV051', N'Không xác định thời hạn', '2016-03-01', NULL, 19500000, N'Có hiệu lực'),
('HD062', 'NV052', N'Không xác định thời hạn', '2018-07-01', NULL, 17500000, N'Có hiệu lực'),
('HD063', 'NV053', N'Hợp đồng 36 tháng', '2020-09-01', '2023-09-01', 16000000, N'Đã tái ký'),
('HD064', 'NV053', N'Không xác định thời hạn', '2023-09-02', NULL, 18000000, N'Có hiệu lực'),
('HD065', 'NV054', N'Không xác định thời hạn', '2015-05-01', NULL, 23000000, N'Có hiệu lực'),
('HD066', 'NV055', N'Không xác định thời hạn', '2017-11-01', NULL, 18500000, N'Có hiệu lực'),
('HD067', 'NV056', N'Không xác định thời hạn', '2010-10-01', NULL, 28000000, N'Có hiệu lực'),
('HD068', 'NV057', N'Không xác định thời hạn', '2014-12-01', NULL, 22000000, N'Có hiệu lực'),
('HD069', 'NV058', N'Không xác định thời hạn', '2014-05-01', NULL, 20000000, N'Có hiệu lực'),
('HD070', 'NV059', N'Không xác định thời hạn', '2018-02-01', NULL, 17000000, N'Có hiệu lực'),
('HD071', 'NV060', N'Hợp đồng 36 tháng', '2020-04-01', '2023-04-01', 16000000, N'Đã tái ký'),
('HD072', 'NV060', N'Không xác định thời hạn', '2023-04-02', NULL, 18000000, N'Có hiệu lực'),
('HD073', 'NV061', N'Không xác định thời hạn', '2012-10-01', NULL, 25000000, N'Có hiệu lực'),
('HD074', 'NV062', N'Không xác định thời hạn', '2015-08-01', NULL, 19000000, N'Có hiệu lực'),
('HD075', 'NV063', N'Không xác định thời hạn', '2017-03-01', NULL, 18000000, N'Có hiệu lực'),
('HD076', 'NV064', N'Không xác định thời hạn', '2015-12-01', NULL, 21000000, N'Có hiệu lực'),
('HD077', 'NV065', N'Không xác định thời hạn', '2019-01-01', NULL, 17500000, N'Có hiệu lực'),
('HD078', 'NV066', N'Không xác định thời hạn', '2013-07-01', NULL, 19500000, N'Có hiệu lực'),
('HD079', 'NV067', N'Không xác định thời hạn', '2016-09-01', NULL, 18500000, N'Có hiệu lực'),
('HD080', 'NV068', N'Không xác định thời hạn', '2018-06-01', NULL, 17200000, N'Có hiệu lực'),
('HD081', 'NV069', N'Hợp đồng 36 tháng', '2020-08-01', '2023-08-01', 15800000, N'Đã tái ký'),
('HD082', 'NV069', N'Không xác định thời hạn', '2023-08-02', NULL, 17800000, N'Có hiệu lực'),
('HD083', 'NV070', N'Hợp đồng 36 tháng', '2021-10-01', '2024-10-01', 15000000, N'Có hiệu lực'),
('HD084', 'NV071', N'Không xác định thời hạn', '2009-05-01', NULL, 35000000, N'Có hiệu lực'),
('HD085', 'NV072', N'Không xác định thời hạn', '2013-08-01', NULL, 28000000, N'Có hiệu lực'),
('HD086', 'NV073', N'Không xác định thời hạn', '2015-10-01', NULL, 20000000, N'Có hiệu lực'),
('HD087', 'NV074', N'Không xác định thời hạn', '2016-12-01', NULL, 19000000, N'Có hiệu lực'),
('HD088', 'NV075', N'Không xác định thời hạn', '2015-05-01', NULL, 22000000, N'Có hiệu lực'),
('HD089', 'NV076', N'Không xác định thời hạn', '2018-07-01', NULL, 18000000, N'Có hiệu lực'),
('HD090', 'NV077', N'Không xác định thời hạn', '2013-01-01', NULL, 21000000, N'Có hiệu lực'),
('HD091', 'NV078', N'Không xác định thời hạn', '2017-03-01', NULL, 18500000, N'Có hiệu lực'),
('HD092', 'NV079', N'Không xác định thời hạn', '2015-05-01', NULL, 19500000, N'Có hiệu lực'),
('HD093', 'NV080', N'Không xác định thời hạn', '2018-09-01', NULL, 17500000, N'Có hiệu lực'),
('HD094', 'NV081', N'Không xác định thời hạn', '2019-11-01', NULL, 17000000, N'Có hiệu lực'),
('HD095', 'NV082', N'Hợp đồng 36 tháng', '2021-02-01', '2024-02-01', 16500000, N'Đã tái ký'),
('HD096', 'NV082', N'Không xác định thời hạn', '2024-02-02', NULL, 18500000, N'Có hiệu lực'),
('HD097', 'NV083', N'Không xác định thời hạn', '2015-07-01', NULL, 20500000, N'Có hiệu lực'),
('HD098', 'NV084', N'Không xác định thời hạn', '2016-10-01', NULL, 19200000, N'Có hiệu lực'),
('HD099', 'NV085', N'Không xác định thời hạn', '2017-11-01', NULL, 18800000, N'Có hiệu lực'),

-- 1.3. Chính thức Đang làm việc (Công nhân NV086 - NV100)
('HD100', 'NV086', N'Không xác định thời hạn', '2004-06-01', NULL, 10000000, N'Có hiệu lực'),
('HD101', 'NV087', N'Không xác định thời hạn', '2005-06-01', NULL, 9800000, N'Có hiệu lực'),
('HD102', 'NV088', N'Không xác định thời hạn', '2006-06-01', NULL, 10200000, N'Có hiệu lực'),
('HD103', 'NV089', N'Không xác định thời hạn', '2007-06-01', NULL, 9700000, N'Có hiệu lực'),
('HD104', 'NV090', N'Không xác định thời hạn', '2008-06-01', NULL, 10100000, N'Có hiệu lực'),
('HD105', 'NV091', N'Không xác định thời hạn', '2009-06-01', NULL, 9600000, N'Có hiệu lực'),
('HD106', 'NV092', N'Không xác định thời hạn', '2010-06-01', NULL, 10000000, N'Có hiệu lực'),
('HD107', 'NV093', N'Không xác định thời hạn', '2011-06-01', NULL, 9500000, N'Có hiệu lực'),
('HD108', 'NV094', N'Không xác định thời hạn', '2012-06-01', NULL, 9900000, N'Có hiệu lực'),
('HD109', 'NV095', N'Không xác định thời hạn', '2013-06-01', NULL, 9800000, N'Có hiệu lực'),
('HD110', 'NV096', N'Không xác định thời hạn', '2014-06-01', NULL, 9700000, N'Có hiệu lực'),
('HD111', 'NV097', N'Không xác định thời hạn', '2004-06-01', NULL, 10100000, N'Có hiệu lực'),
('HD112', 'NV098', N'Không xác định thời hạn', '2005-06-01', NULL, 9600000, N'Có hiệu lực'),
('HD113', 'NV099', N'Không xác định thời hạn', '2006-06-01', NULL, 10000000, N'Có hiệu lực'),
('HD114', 'NV100', N'Không xác định thời hạn', '2007-06-01', NULL, 9500000, N'Có hiệu lực'),

-- 2. Hợp đồng Nhân viên Bán thời gian (NV101 - NV120)
-- 2.1. Bán thời gian (TTS/Chuyên gia) Đang làm việc
('HD115', 'NV101', N'Hợp đồng thực tập 12 tháng', '2023-01-01', '2024-01-01', 5000000, N'Đã hết hạn'),
('HD116', 'NV101', N'Hợp đồng bán thời gian 12 tháng', '2024-01-02', '2025-01-02', 6000000, N'Có hiệu lực'),
('HD117', 'NV102', N'Hợp đồng thực tập 12 tháng', '2023-03-03', '2024-03-03', 4800000, N'Đã hết hạn'),
('HD118', 'NV102', N'Hợp đồng bán thời gian 12 tháng', '2024-03-04', '2025-03-04', 5800000, N'Có hiệu lực'),
('HD119', 'NV103', N'Hợp đồng bán thời gian 12 tháng', '2023-05-05', '2024-05-05', 4500000, N'Đã hết hạn'),
('HD120', 'NV103', N'Hợp đồng bán thời gian 12 tháng', '2024-05-06', '2025-05-06', 5500000, N'Có hiệu lực'),
('HD121', 'NV104', N'Hợp đồng bán thời gian 12 tháng', '2023-07-07', '2024-07-07', 4300000, N'Đã hết hạn'),
('HD122', 'NV104', N'Hợp đồng bán thời gian 12 tháng', '2024-07-08', '2025-07-08', 5300000, N'Có hiệu lực'),
('HD123', 'NV105', N'Hợp đồng bán thời gian 12 tháng', '2023-09-09', '2024-09-09', 5200000, N'Đã hết hạn'),
('HD124', 'NV105', N'Hợp đồng bán thời gian 12 tháng', '2024-09-10', '2025-09-10', 6200000, N'Có hiệu lực'),
('HD125', 'NV106', N'Hợp đồng Dịch vụ/Chuyên gia', '2024-01-01', '2025-12-31', 30000000, N'Có hiệu lực'),
('HD126', 'NV107', N'Hợp đồng Dịch vụ/Chuyên gia', '2024-01-01', '2026-12-31', 35000000, N'Có hiệu lực'),
('HD127', 'NV108', N'Hợp đồng Dịch vụ/Chuyên gia', '2024-01-01', '2025-12-31', 25000000, N'Có hiệu lực'),
('HD128', 'NV109', N'Hợp đồng bán thời gian 12 tháng', '2023-05-17', '2024-05-17', 5000000, N'Đã hết hạn'),
('HD129', 'NV109', N'Hợp đồng bán thời gian 12 tháng', '2024-05-18', '2025-05-18', 6000000, N'Có hiệu lực'),
('HD130', 'NV110', N'Hợp đồng bán thời gian 12 tháng', '2023-07-19', '2024-07-19', 4800000, N'Đã hết hạn'),
('HD131', 'NV110', N'Hợp đồng bán thời gian 12 tháng', '2024-07-20', '2025-07-20', 5800000, N'Có hiệu lực'),
('HD132', 'NV111', N'Hợp đồng bán thời gian 12 tháng', '2023-09-21', '2024-09-21', 4500000, N'Đã hết hạn'),
('HD133', 'NV111', N'Hợp đồng bán thời gian 12 tháng', '2024-09-22', '2025-09-22', 5500000, N'Có hiệu lực'),
('HD134', 'NV112', N'Hợp đồng bán thời gian 12 tháng', '2023-11-23', '2024-11-23', 4300000, N'Đã hết hạn'),
('HD135', 'NV112', N'Hợp đồng bán thời gian 12 tháng', '2024-11-24', '2025-11-24', 5300000, N'Có hiệu lực'),
('HD136', 'NV113', N'Hợp đồng bán thời gian 12 tháng', '2024-01-25', '2025-01-25', 5200000, N'Có hiệu lực'),
('HD137', 'NV114', N'Hợp đồng Dịch vụ/Chuyên gia', '2024-01-01', '2025-12-31', 31000000, N'Có hiệu lực'),
('HD138', 'NV115', N'Hợp đồng Dịch vụ/Chuyên gia', '2024-01-01', '2026-12-31', 36000000, N'Có hiệu lực'),
('HD139', 'NV116', N'Hợp đồng Dịch vụ/Chuyên gia', '2024-01-01', '2025-12-31', 26000000, N'Có hiệu lực'),
('HD140', 'NV117', N'Hợp đồng bán thời gian 12 tháng', '2024-09-02', '2025-09-02', 5000000, N'Có hiệu lực'),
('HD141', 'NV118', N'Hợp đồng bán thời gian 12 tháng', '2023-11-04', '2024-11-04', 4800000, N'Đã hết hạn'),
('HD142', 'NV119', N'Hợp đồng bán thời gian 12 tháng', '2024-12-06', '2025-12-06', 4500000, N'Có hiệu lực'),
('HD143', 'NV120', N'Hợp đồng bán thời gian 12 tháng', '2023-02-08', '2024-02-08', 4300000, N'Đã hết hạn'),
('HD144', 'NV120', N'Hợp đồng bán thời gian 12 tháng', '2024-02-09', '2025-02-09', 5300000, N'Có hiệu lực'),


-- 3. Hợp đồng Nhân viên Đã nghỉ việc (NV121 - NV140)
('HD145', 'NV121', N'Không xác định thời hạn', '2009-01-01', NULL, 15000000, N'Đã chấm dứt'),
('HD146', 'NV122', N'Không xác định thời hạn', '2010-01-01', NULL, 14500000, N'Đã chấm dứt'),
('HD147', 'NV123', N'Không xác định thời hạn', '2011-05-01', NULL, 14000000, N'Đã chấm dứt'),
('HD148', 'NV124', N'Không xác định thời hạn', '2012-07-01', NULL, 13500000, N'Đã chấm dứt'),
('HD149', 'NV125', N'Không xác định thời hạn', '2013-09-01', NULL, 13000000, N'Đã chấm dứt'),
('HD150', 'NV126', N'Không xác định thời hạn', '2014-11-01', NULL, 12500000, N'Đã chấm dứt'),
('HD151', 'NV127', N'Hợp đồng 36 tháng', '2015-01-01', '2018-01-01', 15000000, N'Đã chấm dứt'),
('HD152', 'NV128', N'Không xác định thời hạn', '2005-01-01', NULL, 8000000, N'Đã chấm dứt'),
('HD153', 'NV129', N'Hợp đồng 36 tháng', '2017-05-01', '2020-05-01', 13000000, N'Đã chấm dứt'),
('HD154', 'NV130', N'Hợp đồng 36 tháng', '2018-07-01', '2021-07-01', 12500000, N'Đã chấm dứt'),
('HD155', 'NV131', N'Hợp đồng bán thời gian 12 tháng', '2020-01-01', '2021-01-01', 10000000, N'Đã chấm dứt'),
('HD156', 'NV132', N'Hợp đồng bán thời gian 12 tháng', '2021-03-01', '2022-03-01', 4000000, N'Đã chấm dứt'),
('HD157', 'NV133', N'Hợp đồng bán thời gian 12 tháng', '2021-05-01', '2022-05-01', 4000000, N'Đã chấm dứt'),
('HD158', 'NV134', N'Hợp đồng bán thời gian 12 tháng', '2021-07-01', '2022-07-01', 4000000, N'Đã chấm dứt'),
('HD159', 'NV135', N'Không xác định thời hạn', '2020-01-01', NULL, 8500000, N'Đã chấm dứt'),
('HD160', 'NV136', N'Hợp đồng bán thời gian 12 tháng', '2021-10-01', '2022-10-01', 4000000, N'Đã chấm dứt'),
('HD161', 'NV137', N'Hợp đồng bán thời gian 12 tháng', '2022-01-01', '2023-01-01', 4000000, N'Đã chấm dứt'),
('HD162', 'NV138', N'Hợp đồng bán thời gian 12 tháng', '2022-03-01', '2023-03-01', 4000000, N'Đã chấm dứt'),
('HD163', 'NV139', N'Hợp đồng bán thời gian 12 tháng', '2022-05-01', '2023-05-01', 4000000, N'Đã chấm dứt'),
('HD164', 'NV140', N'Hợp đồng bán thời gian 12 tháng', '2022-07-01', '2023-07-01', 4000000, N'Đã chấm dứt');

--- Thông tin sức khỏe  ---
INSERT INTO THONGTINSUCKHOE 
    (MANV, CHIEUCAO, CANNANG, TIENSUBENH, THILUCTREN10, NGAYCAPNHAT)
VALUES 
    -- Lãnh đạo
    ('NV001', 178, 80, N'Không', 10, '2025-11-30'),
    ('NV002', 165, 58, N'Mắt cận nhẹ', 9, '2025-11-30'),
    ('NV003', 180, 85, N'Huyết áp cao', 8, '2025-11-30'),
    
    -- Quản lý dự án & Kỹ sư hiện trường (QLDA & TSMT)
    ('NV004', 175, 75, N'Không', 10, '2025-11-30'),
    ('NV005', 160, 50, N'Viêm khớp', 7, '2025-11-30'),
    ('NV006', 172, 68, N'Không', 9, '2025-11-30'),
    ('NV007', 164, 52, N'Tiểu đường', 8, '2025-11-30'),
    ('NV008', 176, 73, N'Không', 10, '2025-11-30'),
    ('NV009', 182, 81, N'Đau dạ dày', 7, '2025-11-30'),
    ('NV010', 161, 51, N'Không', 9, '2025-11-30'),
    ('NV011', 179, 77, N'Không', 10, '2025-11-30'),
    ('NV012', 174, 70, N'Thoát vị đĩa đệm', 8, '2025-11-30'),
    ('NV013', 163, 54, N'Không', 9, '2025-11-30'),
    ('NV014', 185, 85, N'Huyết áp cao', 8, '2025-11-30'),
    ('NV015', 166, 56, N'Không', 10, '2025-11-30'),
    ('NV016', 173, 71, N'Viêm xoang', 7, '2025-11-30'),
    ('NV017', 177, 74, N'Không', 9, '2025-11-30'),
    ('NV018', 159, 49, N'Không', 10, '2025-11-30'),
    ('NV019', 181, 83, N'Tiểu đường', 8, '2025-11-30'),
    ('NV020', 170, 65, N'Không', 9, '2025-11-30'),
    ('NV021', 167, 57, N'Huyết áp thấp', 10, '2025-11-30'),
    ('NV022', 175, 72, N'Không', 7, '2025-11-30'),
    ('NV023', 183, 84, N'Đau khớp gối', 8, '2025-11-30'),
    ('NV024', 162, 53, N'Không', 9, '2025-11-30'),
    ('NV025', 176, 76, N'Không', 10, '2025-11-30'),
    ('NV026', 171, 67, N'Mắt cận nhẹ', 7, '2025-11-30'),
    ('NV027', 160, 49, N'Không', 9, '2025-11-30'),
    ('NV028', 178, 79, N'Viêm xoang', 8, '2025-11-30'),
    ('NV029', 165, 55, N'Không', 10, '2025-11-30'),
    ('NV030', 184, 82, N'Đau lưng', 7, '2025-11-30'),
    ('NV031', 175, 74, N'Không', 9, '2025-11-30'),
    ('NV032', 170, 66, N'Huyết áp cao', 8, '2025-11-30'),
    ('NV033', 180, 78, N'Không', 10, '2025-11-30'),
    ('NV034', 177, 75, N'Thoát vị đĩa đệm', 7, '2025-11-30'),
    ('NV035', 164, 56, N'Không', 9, '2025-11-30'),
    ('NV036', 172, 69, N'Viêm dạ dày', 8, '2025-11-30'),
    ('NV037', 168, 60, N'Không', 10, '2025-11-30'),
    ('NV038', 175, 72, N'Không', 7, '2025-11-30'),
    ('NV039', 180, 78, N'Mắt cận nhẹ', 9, '2025-11-30'),
    ('NV040', 161, 51, N'Không', 8, '2025-11-30'),
    
    -- Kỹ thuật và nghiên cứu (KT01 & NCPT)
    ('NV041', 178, 77, N'Không', 10, '2025-11-30'),
    ('NV042', 182, 81, N'Huyết áp cao', 7, '2025-11-30'),
    ('NV043', 165, 55, N'Không', 9, '2025-11-30'),
    ('NV044', 170, 65, N'Đau cổ vai gáy', 8, '2025-11-30'),
    ('NV045', 163, 54, N'Không', 10, '2025-11-30'),
    ('NV046', 180, 80, N'Không', 9, '2025-11-30'),
    ('NV047', 175, 75, N'Viêm xoang', 7, '2025-11-30'),
    ('NV048', 168, 60, N'Không', 10, '2025-11-30'),
    ('NV049', 174, 70, N'Mắt cận nhẹ', 8, '2025-11-30'),
    ('NV050', 179, 76, N'Không', 9, '2025-11-30'),
    ('NV051', 173, 68, N'Đau lưng', 7, '2025-11-30'),
    ('NV052', 160, 50, N'Không', 10, '2025-11-30'),
    ('NV053', 177, 74, N'Không', 8, '2025-11-30'),
    ('NV054', 164, 53, N'Tiểu đường', 9, '2025-11-30'),
    ('NV055', 185, 85, N'Không', 10, '2025-11-30'),
    
    -- Hành chính, Tài chính, Pháp chế, Kiểm toán
    ('NV056', 162, 51, N'Không', 8, '2025-11-30'),
    ('NV057', 170, 65, N'Mắt cận nhẹ', 9, '2025-11-30'),
    ('NV058', 165, 55, N'Không', 10, '2025-11-30'),
    ('NV059', 175, 72, N'Đau vai gáy', 7, '2025-11-30'),
    ('NV060', 161, 50, N'Không', 8, '2025-11-30'),
    ('NV061', 180, 78, N'Huyết áp cao', 9, '2025-11-30'),
    ('NV062', 167, 57, N'Không', 10, '2025-11-30'),
    ('NV063', 176, 75, N'Viêm xoang', 7, '2025-11-30'),
    ('NV064', 163, 53, N'Không', 8, '2025-11-30'),
    ('NV065', 174, 70, N'Mắt cận nặng', 9, '2025-11-30'),
    ('NV066', 160, 48, N'Không', 10, '2025-11-30'),
    ('NV067', 178, 77, N'Không', 7, '2025-11-30'),
    ('NV068', 166, 56, N'Tiểu đường', 8, '2025-11-30'),
    ('NV069', 175, 73, N'Không', 9, '2025-11-30'),
    ('NV070', 162, 51, N'Không', 10, '2025-11-30'),
    
    -- Kinh doanh, Marketing & Hậu mãi
    ('NV071', 179, 78, N'Không', 7, '2025-11-30'),
    ('NV072', 181, 80, N'Đau dạ dày', 8, '2025-11-30'),
    ('NV073', 160, 49, N'Không', 9, '2025-11-30'),
    ('NV074', 175, 73, N'Mắt cận nhẹ', 10, '2025-11-30'),
    ('NV075', 165, 54, N'Không', 7, '2025-11-30'),
    ('NV076', 170, 65, N'Thoát vị đĩa đệm', 8, '2025-11-30'),
    ('NV077', 183, 85, N'Không', 9, '2025-11-30'),
    ('NV078', 168, 58, N'Không', 10, '2025-11-30'),
    ('NV079', 177, 75, N'Viêm xoang', 7, '2025-11-30'),
    ('NV080', 163, 52, N'Không', 8, '2025-11-30'),
    ('NV081', 172, 69, N'Không', 9, '2025-11-30'),
    ('NV082', 176, 74, N'Mắt cận nhẹ', 10, '2025-11-30'),
    ('NV083', 161, 51, N'Không', 7, '2025-11-30'),
    ('NV084', 180, 79, N'Đau lưng', 8, '2025-11-30'),
    ('NV085', 164, 55, N'Không', 9, '2025-11-30'),
    
    -- Công nhân Lành nghề (CNLT) 
    ('NV086', 175, 75, N'Đau khớp', 7, '2025-11-30'),
    ('NV087', 170, 68, N'Không', 8, '2025-11-30'),
    ('NV088', 178, 77, N'Huyết áp cao', 7, '2025-11-30'),
    ('NV089', 182, 80, N'Không', 9, '2025-11-30'),
    ('NV090', 174, 72, N'Viêm xoang', 8, '2025-11-30'),
    ('NV091', 176, 75, N'Không', 7, '2025-11-30'),
    ('NV092', 180, 79, N'Đau lưng', 9, '2025-11-30'),
    ('NV093', 173, 70, N'Không', 8, '2025-11-30'),
    ('NV094', 177, 76, N'Thoát vị đĩa đệm', 7, '2025-11-30'),
    ('NV095', 169, 64, N'Không', 9, '2025-11-30'),
    ('NV096', 175, 73, N'Không', 8, '2025-11-30'),
    ('NV097', 181, 82, N'Tiểu đường', 7, '2025-11-30'),
    ('NV098', 171, 66, N'Không', 9, '2025-11-30'),
    ('NV099', 180, 78, N'Đau khớp gối', 8, '2025-11-30'),
    ('NV100', 174, 71, N'Không', 7, '2025-11-30'),

    -- 20 Part-time đang làm việc 
    ('NV101', 165, 50, N'Không', 10, '2025-11-30'),
    ('NV102', 178, 68, N'Không', 10, '2025-11-30'),
    ('NV103', 162, 48, N'Mắt cận nhẹ', 9, '2025-11-30'),
    ('NV104', 175, 65, N'Không', 10, '2025-11-30'),
    ('NV105', 160, 47, N'Không', 9, '2025-11-30'),
    ('NV106', 170, 60, N'Đau lưng', 8, '2025-11-30'),
    ('NV107', 168, 55, N'Huyết áp thấp', 10, '2025-11-30'),
    ('NV108', 179, 75, N'Không', 7, '2025-11-30'), 
    ('NV109', 180, 70, N'Không', 10, '2025-11-30'),
    ('NV110', 163, 51, N'Không', 9, '2025-11-30'),
    ('NV111', 177, 69, N'Viêm xoang', 8, '2025-11-30'),
    ('NV112', 174, 66, N'Không', 10, '2025-11-30'),
    ('NV113', 158, 49, N'Không', 9, '2025-11-30'),
    ('NV114', 182, 78, N'Huyết áp cao', 7, '2025-11-30'), 
    ('NV115', 176, 72, N'Không', 8, '2025-11-30'),
    ('NV116', 165, 55, N'Mắt cận nhẹ', 9, '2025-11-30'), 
    ('NV117', 171, 62, N'Không', 10, '2025-11-30'),
    ('NV118', 164, 53, N'Không', 9, '2025-11-30'),
    ('NV119', 173, 64, N'Không', 8, '2025-11-30'),
    ('NV120', 175, 67, N'Không', 10, '2025-11-30'),

    -- 20 Đã nghỉ việc (Dữ liệu lịch sử)
    ('NV121', 170, 65, N'Không', 10, '2020-01-01'),
    ('NV122', 160, 50, N'Mắt cận nhẹ', 9, '2020-03-01'),
    ('NV123', 180, 78, N'Viêm xoang', 8, '2020-05-01'),
    ('NV124', 175, 70, N'Không', 10, '2020-07-01'),
    ('NV125', 165, 55, N'Huyết áp thấp', 7, '2020-09-01'),
    ('NV126', 185, 85, N'Không', 9, '2020-11-01'),
    ('NV127', 162, 51, N'Đau lưng', 8, '2021-01-01'),
    ('NV128', 174, 72, N'Không', 10, '2021-03-01'),
    ('NV129', 177, 75, N'Mắt cận nhẹ', 7, '2021-05-01'),
    ('NV130', 163, 52, N'Không', 9, '2021-07-01'),
    ('NV131', 171, 66, N'Không', 8, '2021-09-01'),
    ('NV132', 160, 49, N'Không', 10, '2021-11-01'),
    ('NV133', 179, 77, N'Không', 7, '2022-01-01'),
    ('NV134', 168, 58, N'Không', 9, '2022-03-01'),
    ('NV135', 176, 74, N'Đau khớp', 8, '2022-05-01'), 
    ('NV136', 164, 53, N'Không', 10, '2022-07-01'),
    ('NV137', 175, 71, N'Không', 7, '2022-09-01'),
    ('NV138', 161, 50, N'Không', 9, '2022-11-01'),
    ('NV139', 178, 76, N'Mắt cận nhẹ', 8, '2023-01-01'),
    ('NV140', 166, 55, N'Không', 10, '2023-03-01');

---Thông tin bảo hiểm ---
INSERT INTO THONGTINBAOHIEM (MANV, LOAIBAOHIEM, SOBAOHIEM, THOIHAN, TRANGTHAI) VALUES
-- Nhân viên Chính thức (NV001 - NV100)
('NV001', N'BHXH/BHYT/BHTN', '0001', '2030-12-31', N'Có hiệu lực'),
('NV002', N'BHXH/BHYT/BHTN', '0002', '2030-12-31', N'Có hiệu lực'),
('NV003', N'BHXH/BHYT/BHTN', '0003', '2030-12-31', N'Có hiệu lực'),
('NV004', N'BHXH/BHYT/BHTN', '0004', '2030-12-31', N'Có hiệu lực'),
('NV005', N'BHXH/BHYT/BHTN', '0005', '2030-12-31', N'Có hiệu lực'),
('NV006', N'BHXH/BHYT/BHTN', '0006', '2030-12-31', N'Có hiệu lực'),
('NV007', N'BHXH/BHYT/BHTN', '0007', '2030-12-31', N'Có hiệu lực'),
('NV008', N'BHXH/BHYT/BHTN', '0008', '2030-12-31', N'Có hiệu lực'),
('NV009', N'BHXH/BHYT/BHTN', '0009', '2030-12-31', N'Có hiệu lực'),
('NV010', N'BHXH/BHYT/BHTN', '0010', '2030-12-31', N'Có hiệu lực'),
('NV011', N'BHXH/BHYT/BHTN', '0011', '2030-12-31', N'Có hiệu lực'),
('NV012', N'BHXH/BHYT/BHTN', '0012', '2030-12-31', N'Có hiệu lực'),
('NV013', N'BHXH/BHYT/BHTN', '0013', '2030-12-31', N'Có hiệu lực'),
('NV014', N'BHXH/BHYT/BHTN', '0014', '2030-12-31', N'Có hiệu lực'),
('NV015', N'BHXH/BHYT/BHTN', '0015', '2030-12-31', N'Có hiệu lực'),
('NV016', N'BHXH/BHYT/BHTN', '0016', '2030-12-31', N'Có hiệu lực'),
('NV017', N'BHXH/BHYT/BHTN', '0017', '2030-12-31', N'Có hiệu lực'),
('NV018', N'BHXH/BHYT/BHTN', '0018', '2030-12-31', N'Có hiệu lực'),
('NV019', N'BHXH/BHYT/BHTN', '0019', '2030-12-31', N'Có hiệu lực'),
('NV020', N'BHXH/BHYT/BHTN', '0020', '2030-12-31', N'Có hiệu lực'),
('NV021', N'BHXH/BHYT/BHTN', '0021', '2030-12-31', N'Có hiệu lực'),
('NV022', N'BHXH/BHYT/BHTN', '0022', '2030-12-31', N'Có hiệu lực'),
('NV023', N'BHXH/BHYT/BHTN', '0023', '2030-12-31', N'Có hiệu lực'),
('NV024', N'BHXH/BHYT/BHTN', '0024', '2030-12-31', N'Có hiệu lực'),
('NV025', N'BHXH/BHYT/BHTN', '0025', '2030-12-31', N'Có hiệu lực'),
('NV026', N'BHXH/BHYT/BHTN', '0026', '2030-12-31', N'Có hiệu lực'),
('NV027', N'BHXH/BHYT/BHTN', '0027', '2030-12-31', N'Có hiệu lực'),
('NV028', N'BHXH/BHYT/BHTN', '0028', '2030-12-31', N'Có hiệu lực'),
('NV029', N'BHXH/BHYT/BHTN', '0029', '2030-12-31', N'Có hiệu lực'),
('NV030', N'BHXH/BHYT/BHTN', '0030', '2030-12-31', N'Có hiệu lực'),
('NV031', N'BHXH/BHYT/BHTN', '0031', '2030-12-31', N'Có hiệu lực'),
('NV032', N'BHXH/BHYT/BHTN', '0032', '2030-12-31', N'Có hiệu lực'),
('NV033', N'BHXH/BHYT/BHTN', '0033', '2030-12-31', N'Có hiệu lực'),
('NV034', N'BHXH/BHYT/BHTN', '0034', '2030-12-31', N'Có hiệu lực'),
('NV035', N'BHXH/BHYT/BHTN', '0035', '2030-12-31', N'Có hiệu lực'),
('NV036', N'BHXH/BHYT/BHTN', '0036', '2030-12-31', N'Có hiệu lực'),
('NV037', N'BHXH/BHYT/BHTN', '0037', '2030-12-31', N'Có hiệu lực'),
('NV038', N'BHXH/BHYT/BHTN', '0038', '2030-12-31', N'Có hiệu lực'),
('NV039', N'BHXH/BHYT/BHTN', '0039', '2030-12-31', N'Có hiệu lực'),
('NV040', N'BHXH/BHYT/BHTN', '0040', '2030-12-31', N'Có hiệu lực'),
('NV041', N'BHXH/BHYT/BHTN', '0041', '2030-12-31', N'Có hiệu lực'),
('NV042', N'BHXH/BHYT/BHTN', '0042', '2030-12-31', N'Có hiệu lực'),
('NV043', N'BHXH/BHYT/BHTN', '0043', '2030-12-31', N'Có hiệu lực'),
('NV044', N'BHXH/BHYT/BHTN', '0044', '2030-12-31', N'Có hiệu lực'),
('NV045', N'BHXH/BHYT/BHTN', '0045', '2030-12-31', N'Có hiệu lực'),
('NV046', N'BHXH/BHYT/BHTN', '0046', '2030-12-31', N'Có hiệu lực'),
('NV047', N'BHXH/BHYT/BHTN', '0047', '2030-12-31', N'Có hiệu lực'),
('NV048', N'BHXH/BHYT/BHTN', '0048', '2030-12-31', N'Có hiệu lực'),
('NV049', N'BHXH/BHYT/BHTN', '0049', '2030-12-31', N'Có hiệu lực'),
('NV050', N'BHXH/BHYT/BHTN', '0050', '2030-12-31', N'Có hiệu lực'),
('NV051', N'BHXH/BHYT/BHTN', '0051', '2030-12-31', N'Có hiệu lực'),
('NV052', N'BHXH/BHYT/BHTN', '0052', '2030-12-31', N'Có hiệu lực'),
('NV053', N'BHXH/BHYT/BHTN', '0053', '2030-12-31', N'Có hiệu lực'),
('NV054', N'BHXH/BHYT/BHTN', '0054', '2030-12-31', N'Có hiệu lực'),
('NV055', N'BHXH/BHYT/BHTN', '0055', '2030-12-31', N'Có hiệu lực'),
('NV056', N'BHXH/BHYT/BHTN', '0056', '2030-12-31', N'Có hiệu lực'),
('NV057', N'BHXH/BHYT/BHTN', '0057', '2030-12-31', N'Có hiệu lực'),
('NV058', N'BHXH/BHYT/BHTN', '0058', '2030-12-31', N'Có hiệu lực'),
('NV059', N'BHXH/BHYT/BHTN', '0059', '2030-12-31', N'Có hiệu lực'),
('NV060', N'BHXH/BHYT/BHTN', '0060', '2030-12-31', N'Có hiệu lực'),
('NV061', N'BHXH/BHYT/BHTN', '0061', '2030-12-31', N'Có hiệu lực'),
('NV062', N'BHXH/BHYT/BHTN', '0062', '2030-12-31', N'Có hiệu lực'),
('NV063', N'BHXH/BHYT/BHTN', '0063', '2030-12-31', N'Có hiệu lực'),
('NV064', N'BHXH/BHYT/BHTN', '0064', '2030-12-31', N'Có hiệu lực'),
('NV065', N'BHXH/BHYT/BHTN', '0065', '2030-12-31', N'Có hiệu lực'),
('NV066', N'BHXH/BHYT/BHTN', '0066', '2030-12-31', N'Có hiệu lực'),
('NV067', N'BHXH/BHYT/BHTN', '0067', '2030-12-31', N'Có hiệu lực'),
('NV068', N'BHXH/BHYT/BHTN', '0068', '2030-12-31', N'Có hiệu lực'),
('NV069', N'BHXH/BHYT/BHTN', '0069', '2030-12-31', N'Có hiệu lực'),
('NV070', N'BHXH/BHYT/BHTN', '0070', '2030-12-31', N'Có hiệu lực'),
('NV071', N'BHXH/BHYT/BHTN', '0071', '2030-12-31', N'Có hiệu lực'),
('NV072', N'BHXH/BHYT/BHTN', '0072', '2030-12-31', N'Có hiệu lực'),
('NV073', N'BHXH/BHYT/BHTN', '0073', '2030-12-31', N'Có hiệu lực'),
('NV074', N'BHXH/BHYT/BHTN', '0074', '2030-12-31', N'Có hiệu lực'),
('NV075', N'BHXH/BHYT/BHTN', '0075', '2030-12-31', N'Có hiệu lực'),
('NV076', N'BHXH/BHYT/BHTN', '0076', '2030-12-31', N'Có hiệu lực'),
('NV077', N'BHXH/BHYT/BHTN', '0077', '2030-12-31', N'Có hiệu lực'),
('NV078', N'BHXH/BHYT/BHTN', '0078', '2030-12-31', N'Có hiệu lực'),
('NV079', N'BHXH/BHYT/BHTN', '0079', '2030-12-31', N'Có hiệu lực'),
('NV080', N'BHXH/BHYT/BHTN', '0080', '2030-12-31', N'Có hiệu lực'),
('NV081', N'BHXH/BHYT/BHTN', '0081', '2030-12-31', N'Có hiệu lực'),
('NV082', N'BHXH/BHYT/BHTN', '0082', '2030-12-31', N'Có hiệu lực'),
('NV083', N'BHXH/BHYT/BHTN', '0083', '2030-12-31', N'Có hiệu lực'),
('NV084', N'BHXH/BHYT/BHTN', '0084', '2030-12-31', N'Có hiệu lực'),
('NV085', N'BHXH/BHYT/BHTN', '0085', '2030-12-31', N'Có hiệu lực'),
('NV086', N'BHXH/BHYT/BHTN', '0086', '2030-12-31', N'Có hiệu lực'),
('NV087', N'BHXH/BHYT/BHTN', '0087', '2030-12-31', N'Có hiệu lực'),
('NV088', N'BHXH/BHYT/BHTN', '0088', '2030-12-31', N'Có hiệu lực'),
('NV089', N'BHXH/BHYT/BHTN', '0089', '2030-12-31', N'Có hiệu lực'),
('NV090', N'BHXH/BHYT/BHTN', '0090', '2030-12-31', N'Có hiệu lực'),
('NV091', N'BHXH/BHYT/BHTN', '0091', '2030-12-31', N'Có hiệu lực'),
('NV092', N'BHXH/BHYT/BHTN', '0092', '2030-12-31', N'Có hiệu lực'),
('NV093', N'BHXH/BHYT/BHTN', '0093', '2030-12-31', N'Có hiệu lực'),
('NV094', N'BHXH/BHYT/BHTN', '0094', '2030-12-31', N'Có hiệu lực'),
('NV095', N'BHXH/BHYT/BHTN', '0095', '2030-12-31', N'Có hiệu lực'),
('NV096', N'BHXH/BHYT/BHTN', '0096', '2030-12-31', N'Có hiệu lực'),
('NV097', N'BHXH/BHYT/BHTN', '0097', '2030-12-31', N'Có hiệu lực'),
('NV098', N'BHXH/BHYT/BHTN', '0098', '2030-12-31', N'Có hiệu lực'),
('NV099', N'BHXH/BHYT/BHTN', '0099', '2030-12-31', N'Có hiệu lực'),
('NV100', N'BHXH/BHYT/BHTN', '0100', '2030-12-31', N'Có hiệu lực'),

-- Nhân viên Bán thời gian/Chuyên gia (NV101 - NV120)
-- Bán thời gian/TTS thường chỉ tham gia BHYT bắt buộc hoặc BHXH tự nguyện nếu có nhu cầu.
('NV101', N'Chưa tham gia', NULL, NULL, N'Chưa tham gia'),
('NV102', N'BHYT', '102A', '2025-03-03', N'Có hiệu lực'),
('NV103', N'BHYT', '103A', '2025-05-05', N'Có hiệu lực'),
('NV104', N'BHYT', '104A', '2025-07-07', N'Có hiệu lực'),
('NV105', N'BHYT', '105A', '2025-09-09', N'Có hiệu lực'),
('NV106', N'Bảo hiểm Tư nhân', '106P', '2026-12-31', N'Có hiệu lực'), 
('NV107', N'Bảo hiểm Tư nhân', '107P', '2026-12-31', N'Có hiệu lực'),
('NV108', N'Bảo hiểm Tư nhân', '108P', '2026-12-31', N'Có hiệu lực'),
('NV109', N'BHYT', '109A', '2025-05-18', N'Có hiệu lực'),
('NV110', N'BHYT', '110A', '2025-07-20', N'Có hiệu lực'),
('NV111', N'Chưa tham gia', NULL, NULL, N'Chưa tham gia'),
('NV112', N'BHYT', '112A', '2025-11-24', N'Có hiệu lực'),
('NV113', N'BHYT', '113A', '2026-01-25', N'Có hiệu lực'),
('NV114', N'Bảo hiểm Tư nhân', '114P', '2026-12-31', N'Có hiệu lực'),
('NV115', N'Bảo hiểm Tư nhân', '115P', '2026-12-31', N'Có hiệu lực'),
('NV116', N'Bảo hiểm Tư nhân', '116P', '2026-12-31', N'Có hiệu lực'),
('NV117', N'BHYT', '117A', '2025-09-02', N'Có hiệu lực'),
('NV118', N'BHYT', '118A', '2025-11-04', N'Có hiệu lực'),
('NV119', N'Chưa tham gia', NULL, NULL, N'Chưa tham gia'),
('NV120', N'BHYT', '120A', '2025-02-09', N'Có hiệu lực'),

-- Nhân viên Đã nghỉ việc (NV121 - NV140)
-- Trạng thái sẽ là "Đã chấm dứt" hoặc thời hạn hết hạn từ trước.
('NV121', N'BHXH/BHYT/BHTN', '0121', '2022-01-01', N'Đã chấm dứt'),
('NV122', N'BHXH/BHYT/BHTN', '0122', '2022-01-01', N'Đã chấm dứt'),
('NV123', N'BHXH/BHYT/BHTN', '0123', '2022-05-01', N'Đã chấm dứt'),
('NV124', N'BHXH/BHYT/BHTN', '0124', '2022-07-01', N'Đã chấm dứt'),
('NV125', N'BHXH/BHYT/BHTN', '0125', '2022-09-01', N'Đã chấm dứt'),
('NV126', N'BHXH/BHYT/BHTN', '0126', '2022-11-01', N'Đã chấm dứt'),
('NV127', N'BHXH/BHYT/BHTN', '0127', '2023-01-01', N'Đã chấm dứt'),
('NV128', N'BHXH/BHYT/BHTN', '0128', '2023-01-01', N'Đã chấm dứt'),
('NV129', N'BHXH/BHYT/BHTN', '0129', '2023-05-01', N'Đã chấm dứt'),
('NV130', N'BHXH/BHYT/BHTN', '0130', '2023-07-01', N'Đã chấm dứt'),
('NV131', N'BHYT', '131A', '2021-01-01', N'Đã chấm dứt'),
('NV132', N'BHYT', '132A', '2022-03-01', N'Đã chấm dứt'),
('NV133', N'BHYT', '133A', '2022-05-01', N'Đã chấm dứt'),
('NV134', N'BHYT', '134A', '2022-07-01', N'Đã chấm dứt'),
('NV135', N'BHXH/BHYT/BHTN', '0135', '2023-01-01', N'Đã chấm dứt'),
('NV136', N'BHYT', '136A', '2022-10-01', N'Đã chấm dứt'),
('NV137', N'BHYT', '137A', '2023-01-01', N'Đã chấm dứt'),
('NV138', N'BHYT', '138A', '2023-03-01', N'Đã chấm dứt'),
('NV139', N'BHYT', '139A', '2023-05-01', N'Đã chấm dứt'),
('NV140', N'BHYT', '140A', '2023-07-01', N'Đã chấm dứt');

-- Chấm công tổng hợp -- 
INSERT INTO CHAMCONG_TONGHOP (MANV, NGAY, GHICHU, GIOVAO, GIORA, SOGIOCONG, GIOOT, LOAIBS, GIOVAO_BS, GIORA_BS, SOGIOCONG_BS, TRANGTHAI, MADD, TENDIADIEM, DIACHI) VALUES
-- 1. Làm việc bình thường & Tăng ca (OT): Khoảng 60%
('NV001', '2025-11-30', N'Làm việc tại VP Hội sở', '08:00:00', '17:00:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'25 Nguyễn Huệ'),
('NV002', '2025-11-30', N'Có cuộc họp với đối tác buổi chiều', '08:30:00', '17:30:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'12 Bến Vân Đồn'),
('NV003', '2025-11-30', NULL, '07:45:00', '16:45:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'55 Hai Bà Trưng'),
('NV004', '2025-11-30', N'Tăng ca giám sát hoàn thiện Dự án A', '07:30:00', '20:30:00', 8.0, 4.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'CT01', N'Công trường Q3', N'78 Lê Văn Sỹ'),
('NV005', '2025-11-30', N'Công tác tại Đà Nẵng', '08:00:00', '17:00:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPMT', N'VP Đà Nẵng', N'45 Hoàng Diệu'),
('NV006', '2025-11-30', NULL, '08:00:00', '17:00:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'10 Võ Thị Sáu'),
('NV008', '2025-11-30', N'Giám sát tại công trường, tăng ca nhẹ', '07:00:00', '17:00:00', 8.0, 1.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'CT02', N'Công trường Bình Thạnh', N'88 Phạm Ngọc Thạch'),
('NV009', '2025-11-30', NULL, '08:00:00', '17:00:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'99 Lý Tự Trọng'),
('NV011', '2025-11-30', N'Tăng ca xử lý hồ sơ thầu', '08:30:00', '19:30:00', 8.0, 2.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'213 Điện Biên Phủ'),
('NV012', '2025-11-30', NULL, '07:30:00', '16:30:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'CT03', N'Công trường Q3', N'54 Ngô Thời Nhiệm'),
('NV014', '2025-11-30', N'Giám sát công trường, có tăng ca', '07:30:00', '18:30:00', 8.0, 2.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'CT04', N'Công trường Thủ Đức', N'120 Nguyễn Đình Chiểu'),
('NV015', '2025-11-30', NULL, '07:45:00', '16:45:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'345 Lê Lợi'),
('NV016', '2025-11-30', NULL, '08:00:00', '17:00:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'66 Lý Thường Kiệt'),
('NV017', '2025-11-30', NULL, '08:00:00', '17:00:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'111 Trường Sơn'),
('NV018', '2025-11-30', NULL, '07:50:00', '16:50:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'222 Võ Văn Kiệt'),
('NV019', '2025-11-30', N'Tăng ca làm báo cáo tiến độ', '08:00:00', '19:00:00', 8.0, 2.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'333 Xô Viết Nghệ Tĩnh'),
('NV020', '2025-11-30', NULL, '07:30:00', '16:30:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'444 Cách Mạng Tháng 8'),
('NV021', '2025-11-30', NULL, '08:00:00', '17:00:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'555 Hùng Vương'),
('NV023', '2025-11-30', NULL, '07:00:00', '16:00:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'CT05', N'Công trường Tân Bình', N'777 Cộng Hòa'),
('NV025', '2025-11-30', NULL, '07:30:00', '16:30:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'CT06', N'Công trường Q1', N'100 Hai Bà Trưng'),
('NV026', '2025-11-30', NULL, '08:00:00', '17:00:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'101 Hai Bà Trưng'),
('NV027', '2025-11-30', NULL, '08:00:00', '17:00:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'CT06', N'Công trường Q1', N'102 Hai Bà Trưng'),
('NV028', '2025-11-30', NULL, '07:30:00', '16:30:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'CT07', N'Công trường Q1', N'103 Hai Bà Trưng'),
('NV029', '2025-11-30', NULL, '08:00:00', '17:00:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'104 Hai Bà Trưng'),
('NV030', '2025-11-30', N'Tăng ca gấp tại công trường', '07:00:00', '19:00:00', 8.0, 3.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'CT08', N'Công trường Q1', N'105 Hai Bà Trưng'),
('NV031', '2025-11-30', NULL, '08:00:00', '17:00:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'106 Hai Bà Trưng'),
('NV032', '2025-11-30', NULL, '07:30:00', '16:30:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'CT09', N'Công trường Q1', N'107 Hai Bà Trưng'),
('NV033', '2025-11-30', NULL, '08:00:00', '17:00:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'108 Hai Bà Trưng'),
('NV034', '2025-11-30', NULL, '07:00:00', '16:00:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'CT10', N'Công trường Q1', N'109 Hai Bà Trưng'),
('NV035', '2025-11-30', NULL, '08:00:00', '17:00:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'110 Hai Bà Trưng'),
('NV037', '2025-11-30', NULL, '08:00:00', '17:00:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'112 Hai Bà Trưng'),
('NV038', '2025-11-30', NULL, '07:30:00', '16:30:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'CT12', N'Công trường Q1', N'113 Hai Bà Trưng'),
('NV039', '2025-11-30', NULL, '08:00:00', '17:00:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'114 Hai Bà Trưng'),
('NV040', '2025-11-30', NULL, '07:30:00', '16:30:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'CT13', N'Công trường Q1', N'115 Hai Bà Trưng'),
('NV041', '2025-11-30', NULL, '08:00:00', '17:00:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'99 Phan Đăng Lưu'),
('NV042', '2025-11-30', NULL, '08:00:00', '17:00:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'100 Cao Thắng'),
('NV043', '2025-11-30', NULL, '08:30:00', '17:30:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'55 Vạn Kiếp'),
('NV044', '2025-11-30', N'Tăng ca xử lý bản vẽ kỹ thuật', '08:00:00', '20:00:00', 8.0, 3.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'30 Nguyễn Trãi'),
('NV045', '2025-11-30', NULL, '07:30:00', '16:30:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'40 Trần Hưng Đạo'),
('NV046', '2025-11-30', NULL, '09:00:00', '18:00:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'50 Đinh Tiên Hoàng'),
('NV047', '2025-11-30', N'Có buổi thí nghiệm buổi chiều', '08:00:00', '18:00:00', 8.0, 1.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPLT', N'Phòng Lab Kỹ thuật', N'60 Lê Duẩn'),
('NV048', '2025-11-30', NULL, '08:00:00', '17:00:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'70 Đồng Khởi'),
('NV049', '2025-11-30', NULL, '07:45:00', '16:45:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'80 Nguyễn Thị Minh Khai'),
('NV050', '2025-11-30', NULL, '08:00:00', '17:00:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'90 Cách Mạng Tháng 8'),
('NV052', '2025-11-30', NULL, '07:30:00', '16:30:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'222 Võ Văn Tần'),
('NV053', '2025-11-30', NULL, '08:00:00', '17:00:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'333 Nam Kỳ Khởi Nghĩa'),
('NV054', '2025-11-30', N'Thử nghiệm vật liệu mới', '08:00:00', '18:00:00', 8.0, 1.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPLT', N'Phòng Lab Kỹ thuật', N'444 Bà Huyện Thanh Quan'),
('NV055', '2025-11-30', NULL, '07:45:00', '16:45:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'555 Trần Quốc Thảo'),
('NV056', '2025-11-30', NULL, '08:00:00', '17:00:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'145 Tôn Đức Thắng'),
('NV057', '2025-11-30', NULL, '08:00:00', '17:00:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'150 Nguyễn Văn Cừ'),
('NV058', '2025-11-30', N'Tăng ca chốt sổ sách cuối tháng', '08:30:00', '21:00:00', 8.0, 4.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'155 Đinh Bộ Lĩnh'),
('NV059', '2025-11-30', NULL, '08:00:00', '17:00:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'160 Hoàng Văn Thụ'),
('NV060', '2025-11-30', NULL, '07:45:00', '16:45:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'165 Cộng Hòa'),
('NV061', '2025-11-30', NULL, '08:00:00', '17:00:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'170 Lý Thường Kiệt'),
('NV062', '2025-11-30', NULL, '08:00:00', '17:00:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'175 Hùng Vương'),
('NV064', '2025-11-30', NULL, '08:30:00', '17:30:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'185 Đinh Tiên Hoàng'),
('NV065', '2025-11-30', NULL, '08:00:00', '17:00:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'190 Hai Bà Trưng'),
('NV066', '2025-11-30', NULL, '08:00:00', '17:00:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'195 Lê Lợi'),
('NV068', '2025-11-30', NULL, '07:45:00', '16:45:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'205 Nguyễn Huệ'),
('NV069', '2025-11-30', NULL, '08:00:00', '17:00:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'210 Hàm Nghi'),
('NV070', '2025-11-30', NULL, '08:00:00', '17:00:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'215 Trần Hưng Đạo'),
('NV071', '2025-11-30', NULL, '08:00:00', '17:00:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'123 Nguyễn Văn Linh'),
('NV072', '2025-11-30', N'Gặp khách hàng sáng, về VP chiều', '08:30:00', '17:30:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'124 Lương Định Của'),
('NV074', '2025-11-30', NULL, '08:00:00', '17:00:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'126 Trần Não'),
('NV075', '2025-11-30', NULL, '08:00:00', '17:00:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'127 Nguyễn Cơ Thạch'),
('NV076', '2025-11-30', N'Tăng ca chạy sự kiện Marketing', '08:00:00', '20:00:00', 8.0, 3.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'128 Xuân Thủy'),
('NV077', '2025-11-30', NULL, '07:30:00', '16:30:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'129 Quốc Hương'),
('NV078', '2025-11-30', NULL, '08:00:00', '17:00:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'130 Thảo Điền'),
('NV079', '2025-11-30', NULL, '08:00:00', '17:00:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'131 Võ Nguyên Giáp'),
('NV081', '2025-11-30', NULL, '08:00:00', '17:00:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'133 Đỗ Xuân Hợp'),
('NV082', '2025-11-30', NULL, '08:30:00', '17:30:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'134 Lê Văn Việt'),
('NV083', '2025-11-30', NULL, '08:00:00', '17:00:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'135 Bưng Ông Thoàn'),
('NV084', '2025-11-30', N'Tăng ca chốt hợp đồng', '08:00:00', '20:00:00', 8.0, 3.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'136 Võ Chí Công'),
('NV085', '2025-11-30', NULL, '08:00:00', '17:00:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'137 Nguyễn Xiển'),
('NV086', '2025-11-30', NULL, '07:00:00', '16:00:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'CTCC', N'Công trường chính', N'Khu vực công trường 1'),
('NV087', '2025-11-30', NULL, '07:00:00', '17:00:00', 8.0, 1.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'CTCC', N'Công trường chính', N'Khu vực công trường 2'),
('NV088', '2025-11-30', NULL, '06:45:00', '15:45:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'CTCC', N'Công trường chính', N'Khu vực công trường 3'),
('NV089', '2025-11-30', NULL, '07:00:00', '16:00:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'CTCC', N'Công trường chính', N'Khu vực công trường 4'),
('NV090', '2025-11-30', NULL, '07:00:00', '17:00:00', 8.0, 1.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'CTCC', N'Công trường chính', N'Khu vực công trường 5'),
('NV091', '2025-11-30', NULL, '07:00:00', '16:00:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'CTCC', N'Công trường chính', N'Khu vực công trường 6'),
('NV092', '2025-11-30', NULL, '07:00:00', '17:00:00', 8.0, 1.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'CTCC', N'Công trường chính', N'Khu vực công trường 7'),
('NV093', '2025-11-30', NULL, '06:30:00', '15:30:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'CTCC', N'Công trường chính', N'Khu vực công trường 8'),
('NV094', '2025-11-30', NULL, '07:00:00', '16:00:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'CTCC', N'Công trường chính', N'Khu vực công trường 9'),
('NV095', '2025-11-30', NULL, '07:00:00', '17:00:00', 8.0, 1.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'CTCC', N'Công trường chính', N'Khu vực công trường 10'),
('NV096', '2025-11-30', NULL, '07:00:00', '16:00:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'CTCC', N'Công trường chính', N'Khu vực công trường 11'),
('NV097', '2025-11-30', NULL, '07:00:00', '17:00:00', 8.0, 1.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'CTCC', N'Công trường chính', N'Khu vực công trường 12'),
('NV098', '2025-11-30', NULL, '06:45:00', '15:45:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'CTCC', N'Công trường chính', N'Khu vực công trường 13'),
('NV099', '2025-11-30', NULL, '07:00:00', '16:00:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'CTCC', N'Công trường chính', N'Khu vực công trường 14'),
('NV100', '2025-11-30', NULL, '07:00:00', '17:00:00', 8.0, 1.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'CTCC', N'Công trường chính', N'Khu vực công trường 15'),

-- 2. Nghỉ có phép/Công tác/Làm việc nửa ngày (Chấm công không đủ 8h)
('NV007', '2025-11-30', N'Làm việc 4h, chiều xin nghỉ ốm', '08:00:00', '12:00:00', 4.0, 0.0, N'NghiPhep', NULL, '17:00:00', 4.0, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'33 Trương Định'), -- BS nghỉ phép được duyệt
('NV022', '2025-11-30', N'Xin nghỉ phép ốm nửa ngày chiều', '08:00:00', '12:00:00', 4.0, 0.0, N'NghiPhep', NULL, '17:00:00', 4.0, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'666 Lạc Long Quân'), -- BS nghỉ phép được duyệt
('NV073', '2025-11-30', N'Nghỉ phép bệnh (Có đơn)', NULL, NULL, 0.0, 0.0, N'NghiPhep', NULL, NULL, 8.0, N'ĐãDuyệt', NULL, NULL, NULL), -- Nghỉ cả ngày, không chấm công, có BS 8h
('NV080', '2025-11-30', N'Làm việc nửa ngày, chiều đi công tác', '08:00:00', '12:00:00', 4.0, 0.0, N'CongTac', NULL, '17:00:00', 4.0, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'132 Nguyễn Duy Trinh'), -- BS công tác được duyệt
('NV013', '2025-11-30', N'Đi trễ 30p do kẹt xe', '08:30:00', '17:00:00', 7.5, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'70 Pasteur'), -- Thiếu công
('NV024', '2025-11-30', N'Về sớm 1h do việc gia đình', '08:00:00', '16:00:00', 7.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'888 Quang Trung'), -- Thiếu công
('NV051', '2025-11-30', N'Đi trễ 30 phút, có báo cáo', '08:30:00', '17:00:00', 7.5, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'111 Hai Bà Trưng'), -- Thiếu công
('NV067', '2025-11-30', N'Về sớm 30p', '08:00:00', '16:30:00', 7.5, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'200 Đồng Khởi'), -- Thiếu công

-- 3. Yêu cầu Bổ sung (Quên/Thiếu chấm công) - Trạng thái: Chờ Duyệt
('NV010', '2025-11-30', N'Quên chấm công ra', '08:00:00', NULL, 4.0, 0.0, N'QuenChamCong', NULL, '17:00:00', 4.0, N'ChoDuyet', 'VPCH', N'Văn phòng Hội sở', N'40 Lý Thường Kiệt'),
('NV036', '2025-11-30', N'Quên chấm công ra', '07:30:00', NULL, 4.5, 0.0, N'QuenChamCong', NULL, '17:00:00', 3.5, N'ChoDuyet', 'CT11', N'Công trường Q1', N'111 Hai Bà Trưng'),
('NV063', '2025-11-30', N'Quên chấm công vào', NULL, '17:00:00', 4.0, 0.0, N'QuenChamCong', '08:00:00', NULL, 4.0, N'ChoDuyet', 'VPCH', N'Văn phòng Hội sở', N'180 Võ Văn Kiệt'),
('NV121', '2025-11-30', N'Xin sửa Giờ vào do máy lỗi', '08:30:00', '17:00:00', 7.5, 0.0, N'SuaChamCong', '08:00:00', NULL, 0.5, N'ChoDuyet', 'VPCH', N'Văn phòng Hội sở', N'200 Nguyễn Thị Định'), -- Chèn cho NV vắng mặt (có dữ liệu)

-- 4. Nhân viên Part-time (Giờ công ngắn hơn)
('NV101', '2025-11-30', N'Làm ca tối TCKT', '18:00:00', '22:00:00', 4.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'345 Lê Hồng Phong'),
('NV102', '2025-11-30', N'Làm ca sáng HCNS', '08:00:00', '12:00:00', 4.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'346 Lê Hồng Phong'),
('NV103', '2025-11-30', N'Làm ca chiều MKTG', '13:00:00', '16:00:00', 3.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'347 Lê Hồng Phong'),
('NV104', '2025-11-30', N'Làm ca sáng KD01', '08:00:00', '11:00:00', 3.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'348 Lê Hồng Phong'),
('NV105', '2025-11-30', N'Làm ca chiều KT01', '14:00:00', '18:00:00', 4.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'349 Lê Hồng Phong'),
('NV106', '2025-11-30', N'Tư vấn kỹ thuật (Part-time)', '08:00:00', '12:00:00', 4.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'350 Lê Hồng Phong'),
('NV107', '2025-11-30', N'Tư vấn pháp lý (Part-time)', '14:00:00', '17:00:00', 3.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'351 Lê Hồng Phong'),
('NV108', '2025-11-30', N'Giám sát (Part-time)', '07:00:00', '11:00:00', 4.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'CT01', N'Công trường Q3', N'352 Lê Hồng Phong'),
('NV109', '2025-11-30', N'Làm ca sáng QLDA', '09:00:00', '13:00:00', 4.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'353 Lê Hồng Phong'),
('NV110', '2025-11-30', N'Làm ca tối TCKT', '19:00:00', '22:00:00', 3.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'354 Lê Hồng Phong'),
('NV111', '2025-11-30', N'Làm ca sáng HCNS', '08:00:00', '11:00:00', 3.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'355 Lê Hồng Phong'),
('NV112', '2025-11-30', N'Làm ca chiều MKTG', '14:00:00', '18:00:00', 4.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'356 Lê Hồng Phong'),
('NV113', '2025-11-30', N'Làm ca sáng KD01', '07:30:00', '11:30:00', 4.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'357 Lê Hồng Phong'),
('NV114', '2025-11-30', N'Tư vấn kỹ thuật (Part-time)', '13:00:00', '17:00:00', 4.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'358 Lê Hồng Phong'),
('NV115', '2025-11-30', N'Tư vấn pháp lý (Part-time)', '09:00:00', '12:00:00', 3.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'359 Lê Hồng Phong'),
('NV116', '2025-11-30', N'Giám sát (Part-time)', '14:00:00', '18:00:00', 4.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'CT02', N'Công trường Bình Thạnh', N'360 Lê Hồng Phong'),
('NV117', '2025-11-30', N'Làm ca sáng QLDA', '08:00:00', '11:00:00', 3.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'361 Lê Hồng Phong'),
('NV118', '2025-11-30', N'Làm ca chiều TCKT', '13:00:00', '17:00:00', 4.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'362 Lê Hồng Phong'),
('NV119', '2025-11-30', N'Làm ca sáng HCNS', '09:00:00', '12:00:00', 3.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'363 Lê Hồng Phong'),
('NV120', '2025-11-30', N'Làm ca chiều MKTG', '14:30:00', '18:30:00', 4.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'364 Lê Hồng Phong'),

-- 5. Bổ sung cho đủ 140 nhân viên (Full-time) - Giả định làm việc bình thường
('NV122', '2025-11-30', NULL, '08:00:00', '17:00:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'123 Hai Bà Trưng'),
('NV123', '2025-11-30', NULL, '07:30:00', '16:30:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'124 Hai Bà Trưng'),
('NV124', '2025-11-30', NULL, '08:00:00', '17:00:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'125 Hai Bà Trưng'),
('NV125', '2025-11-30', NULL, '07:00:00', '16:00:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'CT01', N'Công trường Q3', N'126 Hai Bà Trưng'),
('NV126', '2025-11-30', NULL, '08:00:00', '17:00:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'127 Hai Bà Trưng'),
('NV127', '2025-11-30', NULL, '08:00:00', '17:00:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'128 Hai Bà Trưng'),
('NV128', '2025-11-30', NULL, '07:30:00', '16:30:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'129 Hai Bà Trưng'),
('NV129', '2025-11-30', NULL, '08:00:00', '17:00:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'CT02', N'Công trường Bình Thạnh', N'130 Hai Bà Trưng'),
('NV130', '2025-11-30', NULL, '07:00:00', '16:00:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'131 Hai Bà Trưng'),
('NV131', '2025-11-30', NULL, '08:00:00', '17:00:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'132 Hai Bà Trưng'),
('NV132', '2025-11-30', NULL, '08:00:00', '17:00:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'133 Hai Bà Trưng'),
('NV133', '2025-11-30', NULL, '07:30:00', '16:30:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'CT03', N'Công trường Q3', N'134 Hai Bà Trưng'),
('NV134', '2025-11-30', NULL, '08:00:00', '17:00:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'135 Hai Bà Trưng'),
('NV135', '2025-11-30', NULL, '07:00:00', '16:00:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'136 Hai Bà Trưng'),
('NV136', '2025-11-30', NULL, '08:00:00', '17:00:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'137 Hai Bà Trưng'),
('NV137', '2025-11-30', NULL, '08:00:00', '17:00:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'138 Hai Bà Trưng'),
('NV138', '2025-11-30', NULL, '07:30:00', '16:30:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'CT04', N'Công trường Thủ Đức', N'139 Hai Bà Trưng'),
('NV139', '2025-11-30', NULL, '08:00:00', '17:00:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'140 Hai Bà Trưng'),
('NV140', '2025-11-30', NULL, '07:00:00', '16:00:00', 8.0, 0.0, NULL, NULL, NULL, NULL, N'ĐãDuyệt', 'VPCH', N'Văn phòng Hội sở', N'141 Hai Bà Trưng');
-- lấy tên khóa chính trên sql để thao tác
SELECT name
FROM sys.key_constraints
WHERE type = 'PK'
  AND parent_object_id = OBJECT_ID('LUONG');
-- xóa khóa chính
ALTER TABLE LUONG
DROP CONSTRAINT PK__LUONG__D9BA4D000708C84A;
-- xóa cột mã lương
ALTER TABLE LUONG
DROP COLUMN MALUONG;
-- thêm lại để nó tự động cập nhập mã lương
ALTER TABLE LUONG
ADD MALUONG INT IDENTITY(1,1) PRIMARY KEY;

-- Luong --
INSERT INTO LUONG ( MANV,THANG, NAM, LUONGCB, PHUCAP, SOGIOLAMVIEC, TIENLUONG, KHAUTRU, THUONG, TONGLUONG) VALUES
-- Dữ liệu Tháng 7/2025 (30 bản ghi)
('NV001', 7, 2025, 50000000, 5000000, 175.0, 54687500, 5000000, 5000000, 59687500),
('NV002', 7, 2025, 40000000, 4500000, 170.0, 42500000, 4000000, 4000000, 47000000),
('NV003', 7, 2025, 25000000, 3000000, 160.0, 25000000, 2500000, 1500000, 27000000),
('NV004', 7, 2025, 30000000, 4000000, 180.0, 33750000, 3000000, 3500000, 38250000),
('NV005', 7, 2025, 20000000, 3000000, 168.0, 21000000, 2000000, 0, 22000000),
('NV006', 7, 2025, 22000000, 2500000, 160.0, 22000000, 2200000, 1000000, 23300000),
('NV007', 7, 2025, 18000000, 2000000, 160.0, 18000000, 1800000, 0, 18200000),
('NV008', 7, 2025, 15000000, 1500000, 176.0, 16500000, 1500000, 0, 16500000),
('NV009', 7, 2025, 15000000, 1500000, 160.0, 15000000, 1500000, 0, 15000000),
('NV010', 7, 2025, 13000000, 1500000, 160.0, 13000000, 1300000, 0, 13200000),
('NV011', 7, 2025, 20000000, 3000000, 172.0, 21500000, 2000000, 1000000, 23500000),
('NV012', 7, 2025, 15000000, 1500000, 160.0, 15000000, 1500000, 0, 15000000),
('NV013', 7, 2025, 13000000, 1500000, 160.0, 13000000, 1300000, 0, 13200000),
('NV014', 7, 2025, 30000000, 4000000, 178.0, 33375000, 3000000, 4000000, 38375000),
('NV015', 7, 2025, 14000000, 1500000, 160.0, 14000000, 1400000, 0, 14100000),
('NV016', 7, 2025, 21000000, 2500000, 160.0, 21000000, 2100000, 1000000, 22400000),
('NV017', 7, 2025, 13500000, 1500000, 160.0, 13500000, 1350000, 0, 13650000),
('NV018', 7, 2025, 14000000, 1500000, 160.0, 14000000, 1400000, 0, 14100000),
('NV019', 7, 2025, 19000000, 3000000, 174.0, 20662500, 1900000, 1000000, 22762500),
('NV020', 7, 2025, 13000000, 1500000, 160.0, 13000000, 1300000, 0, 13200000),
('NV021', 7, 2025, 14500000, 1500000, 160.0, 14500000, 1450000, 0, 14550000),
('NV022', 7, 2025, 20000000, 3000000, 160.0, 20000000, 2000000, 0, 21000000),
('NV023', 7, 2025, 16000000, 2000000, 160.0, 16000000, 1600000, 0, 16400000),
('NV024', 7, 2025, 13000000, 1500000, 160.0, 13000000, 1300000, 0, 13200000),
('NV025', 7, 2025, 15000000, 2000000, 170.0, 15937500, 1500000, 0, 16437500),
('NV026', 7, 2025, 13000000, 1500000, 160.0, 13000000, 1300000, 0, 13200000),
('NV027', 7, 2025, 14000000, 2000000, 160.0, 14000000, 1400000, 0, 14600000),
('NV028', 7, 2025, 15500000, 1500000, 172.0, 16681250, 1550000, 0, 16631250),
('NV029', 7, 2025, 13000000, 1500000, 160.0, 13000000, 1300000, 0, 13200000),
('NV030', 7, 2025, 16000000, 2000000, 178.0, 17800000, 1600000, 0, 18200000),
-- Dữ liệu Tháng 8/2025 (30 bản ghi)
('NV031', 8, 2025, 14000000, 2000000, 160.0, 14000000, 1400000, 0, 14600000),
('NV032', 8, 2025, 15000000, 1500000, 160.0, 15000000, 1500000, 0, 15000000),
('NV033', 8, 2025, 13000000, 1500000, 160.0, 13000000, 1300000, 0, 13200000),
('NV034', 8, 2025, 15500000, 1500000, 176.0, 17050000, 1550000, 0, 17000000),
('NV035', 8, 2025, 14000000, 2000000, 160.0, 14000000, 1400000, 0, 14600000),
('NV036', 8, 2025, 16000000, 2000000, 160.0, 16000000, 1600000, 0, 16400000),
('NV037', 8, 2025, 14000000, 2000000, 160.0, 14000000, 1400000, 0, 14600000),
('NV038', 8, 2025, 15000000, 1500000, 170.0, 15937500, 1500000, 0, 15937500),
('NV039', 8, 2025, 13000000, 1500000, 160.0, 13000000, 1300000, 0, 13200000),
('NV040', 8, 2025, 15500000, 1500000, 160.0, 15500000, 1550000, 0, 15450000),
('NV041', 8, 2025, 28000000, 3500000, 160.0, 28000000, 2800000, 2000000, 30700000),
('NV042', 8, 2025, 20000000, 2500000, 160.0, 20000000, 2000000, 1000000, 21500000),
('NV043', 8, 2025, 17000000, 2000000, 160.0, 17000000, 1700000, 0, 17300000),
('NV044', 8, 2025, 16000000, 1500000, 160.0, 16000000, 1600000, 0, 15900000),
('NV045', 8, 2025, 18000000, 2000000, 160.0, 18000000, 1800000, 0, 18200000),
('NV046', 8, 2025, 32000000, 4000000, 160.0, 32000000, 3200000, 3000000, 35800000),
('NV047', 8, 2025, 25000000, 3000000, 160.0, 25000000, 2500000, 1500000, 27000000),
('NV048', 8, 2025, 17500000, 2000000, 160.0, 17500000, 1750000, 0, 17750000),
('NV049', 8, 2025, 16000000, 1500000, 160.0, 16000000, 1600000, 0, 15900000),
('NV050', 8, 2025, 18500000, 2000000, 160.0, 18500000, 1850000, 0, 18650000),
('NV051', 8, 2025, 16000000, 1500000, 160.0, 16000000, 1600000, 0, 15900000),
('NV052', 8, 2025, 17000000, 2000000, 160.0, 17000000, 1700000, 0, 17300000),
('NV053', 8, 2025, 15500000, 1500000, 160.0, 15500000, 1550000, 0, 15450000),
('NV054', 8, 2025, 24000000, 3000000, 160.0, 24000000, 2400000, 1000000, 25600000),
('NV055', 8, 2025, 16500000, 1500000, 160.0, 16500000, 1650000, 0, 16350000),
('NV056', 8, 2025, 25000000, 3000000, 160.0, 25000000, 2500000, 2000000, 27500000),
('NV057', 8, 2025, 12000000, 1000000, 160.0, 12000000, 1200000, 0, 11800000),
('NV058', 8, 2025, 26000000, 3500000, 160.0, 26000000, 2600000, 2000000, 28900000),
('NV059', 8, 2025, 14000000, 1000000, 160.0, 14000000, 1400000, 0, 13600000),
('NV060', 8, 2025, 13500000, 1000000, 160.0, 13500000, 1350000, 0, 13150000),
-- Dữ liệu Tháng 9/2025 (30 bản ghi)
('NV061', 9, 2025, 27000000, 3500000, 160.0, 27000000, 2700000, 2000000, 29800000),
('NV062', 9, 2025, 18000000, 2000000, 160.0, 18000000, 1800000, 0, 18200000),
('NV063', 9, 2025, 12500000, 1000000, 160.0, 12500000, 1250000, 0, 12250000),
('NV064', 9, 2025, 28000000, 3500000, 160.0, 28000000, 2800000, 2000000, 30700000),
('NV065', 9, 2025, 17000000, 2000000, 160.0, 17000000, 1700000, 0, 17300000),
('NV066', 9, 2025, 14500000, 1000000, 160.0, 14500000, 1450000, 0, 14050000),
('NV067', 9, 2025, 12000000, 1000000, 160.0, 12000000, 1200000, 0, 11800000),
('NV068', 9, 2025, 14000000, 1000000, 160.0, 14000000, 1400000, 0, 13600000),
('NV069', 9, 2025, 12000000, 1000000, 160.0, 12000000, 1200000, 0, 11800000),
('NV070', 9, 2025, 13000000, 1000000, 160.0, 13000000, 1300000, 0, 12700000),
('NV071', 9, 2025, 26000000, 3000000, 170.0, 27625000, 2600000, 4000000, 32025000),
('NV072', 9, 2025, 18000000, 2000000, 160.0, 18000000, 1800000, 2500000, 20700000),
('NV073', 9, 2025, 15000000, 1500000, 160.0, 15000000, 1500000, 1000000, 16000000),
('NV074', 9, 2025, 15000000, 1500000, 160.0, 15000000, 1500000, 1000000, 16000000),
('NV075', 9, 2025, 24000000, 3000000, 160.0, 24000000, 2400000, 1500000, 26100000),
('NV076', 9, 2025, 13000000, 1000000, 160.0, 13000000, 1300000, 0, 12700000),
('NV077', 9, 2025, 20000000, 2500000, 160.0, 20000000, 2000000, 1000000, 21500000),
('NV078', 9, 2025, 12500000, 1000000, 160.0, 12500000, 1250000, 0, 12250000),
('NV079', 9, 2025, 15500000, 1500000, 172.0, 16681250, 1550000, 1000000, 17631250),
('NV080', 9, 2025, 14500000, 1500000, 160.0, 14500000, 1450000, 1000000, 15550000),
('NV081', 9, 2025, 12000000, 1000000, 160.0, 12000000, 1200000, 0, 11800000),
('NV082', 9, 2025, 14000000, 1500000, 160.0, 14000000, 1400000, 1000000, 15100000),
('NV083', 9, 2025, 13000000, 1000000, 160.0, 13000000, 1300000, 0, 12700000),
('NV084', 9, 2025, 15000000, 1500000, 160.0, 15000000, 1500000, 1000000, 16000000),
('NV085', 9, 2025, 12500000, 1000000, 160.0, 12500000, 1250000, 0, 12250000),
('NV086', 9, 2025, 8000000, 1000000, 168.0, 8400000, 800000, 0, 8600000),
('NV087', 9, 2025, 8200000, 1000000, 160.0, 8200000, 820000, 0, 8380000),
('NV088', 9, 2025, 8500000, 1000000, 160.0, 8500000, 850000, 0, 8650000),
('NV089', 9, 2025, 8000000, 1000000, 165.0, 8250000, 800000, 0, 8450000),
('NV090', 9, 2025, 8300000, 1000000, 160.0, 8300000, 830000, 0, 8470000),
-- Dữ liệu Tháng 10/2025 (30 bản ghi)
('NV091', 10, 2025, 8000000, 1000000, 170.0, 8500000, 800000, 0, 8700000),
('NV092', 10, 2025, 8500000, 1000000, 160.0, 8500000, 850000, 0, 8650000),
('NV093', 10, 2025, 8200000, 1000000, 160.0, 8200000, 820000, 0, 8380000),
('NV094', 10, 2025, 8000000, 1000000, 160.0, 8000000, 800000, 0, 8200000),
('NV095', 10, 2025, 8300000, 1000000, 175.0, 9059375, 830000, 0, 9229375),
('NV096', 10, 2025, 8000000, 1000000, 160.0, 8000000, 800000, 0, 8200000),
('NV097', 10, 2025, 8500000, 1000000, 160.0, 8500000, 850000, 0, 8650000),
('NV098', 10, 2025, 8200000, 1000000, 168.0, 8610000, 820000, 0, 8790000),
('NV099', 10, 2025, 8000000, 1000000, 160.0, 8000000, 800000, 0, 8200000),
('NV100', 10, 2025, 8500000, 1000000, 160.0, 8500000, 850000, 0, 8650000),
('NV101', 10, 2025, 3000000, 500000, 90.0, 1687500, 300000, 0, 1887500),
('NV102', 10, 2025, 3000000, 500000, 80.0, 1500000, 300000, 0, 1700000),
('NV103', 10, 2025, 3000000, 500000, 100.0, 1875000, 300000, 0, 2075000),
('NV104', 10, 2025, 3000000, 500000, 88.0, 1650000, 300000, 0, 1850000),
('NV105', 10, 2025, 3000000, 500000, 92.0, 1725000, 300000, 0, 1925000),
('NV106', 10, 2025, 20000000, 2000000, 120.0, 15000000, 2000000, 0, 15000000),
('NV107', 10, 2025, 25000000, 3000000, 80.0, 12500000, 2500000, 0, 13000000),
('NV108', 10, 2025, 18000000, 2000000, 100.0, 11250000, 1800000, 0, 11450000),
('NV109', 10, 2025, 3000000, 500000, 85.0, 1593750, 300000, 0, 1793750),
('NV110', 10, 2025, 3000000, 500000, 95.0, 1781250, 300000, 0, 1981250),
('NV111', 10, 2025, 3000000, 500000, 80.0, 1500000, 300000, 0, 1700000),
('NV112', 10, 2025, 3000000, 500000, 105.0, 1968750, 300000, 0, 2168750),
('NV113', 10, 2025, 3000000, 500000, 100.0, 1875000, 300000, 0, 2075000),
('NV114', 10, 2025, 21000000, 2000000, 110.0, 14437500, 2100000, 0, 14337500),
('NV115', 10, 2025, 26000000, 3000000, 90.0, 14625000, 2600000, 0, 15025000),
('NV116', 10, 2025, 19000000, 2000000, 100.0, 11875000, 1900000, 0, 11975000),
('NV117', 10, 2025, 3000000, 500000, 80.0, 1500000, 300000, 0, 1700000),
('NV118', 10, 2025, 3000000, 500000, 90.0, 1687500, 300000, 0, 1887500),
('NV119', 10, 2025, 3000000, 500000, 95.0, 1781250, 300000, 0, 1981250),
('NV120', 10, 2025, 3000000, 500000, 88.0, 1650000, 300000, 0, 1850000),
-- Dữ liệu Tháng 11/2025 (20 bản ghi)
('NV121', 11, 2025, 14000000, 0, 0.0, 0, 500000, 7000000, 6500000),
('NV122', 11, 2025, 13500000, 0, 0.0, 0, 500000, 6750000, 6250000),
('NV123', 11, 2025, 16000000, 0, 0.0, 0, 500000, 8000000, 7500000),
('NV124', 11, 2025, 13000000, 0, 0.0, 0, 500000, 6500000, 6000000),
('NV125', 11, 2025, 11500000, 0, 0.0, 0, 500000, 5750000, 5250000),
('NV126', 11, 2025, 15000000, 0, 0.0, 0, 500000, 7500000, 7000000),
('NV127', 11, 2025, 14500000, 0, 0.0, 0, 500000, 7250000, 6750000),
('NV128', 11, 2025, 8000000, 0, 0.0, 0, 500000, 4000000, 3500000),
('NV129', 11, 2025, 15500000, 0, 0.0, 0, 500000, 7750000, 7250000),
('NV130', 11, 2025, 13000000, 0, 0.0, 0, 500000, 6500000, 6000000),
('NV131', 11, 2025, 3000000, 0, 0.0, 0, 100000, 1500000, 1400000),
('NV132', 11, 2025, 3000000, 0, 0.0, 0, 100000, 1500000, 1400000),
('NV133', 11, 2025, 3000000, 0, 0.0, 0, 100000, 1500000, 1400000),
('NV134', 11, 2025, 3000000, 0, 0.0, 0, 100000, 1500000, 1400000),
('NV135', 11, 2025, 7500000, 0, 0.0, 0, 200000, 3750000, 3550000),
('NV136', 11, 2025, 3000000, 0, 0.0, 0, 100000, 1500000, 1400000),
('NV137', 11, 2025, 3000000, 0, 0.0, 0, 100000, 1500000, 1400000),
('NV138', 11, 2025, 3000000, 0, 0.0, 0, 100000, 1500000, 1400000),
('NV139', 11, 2025, 3000000, 0, 0.0, 0, 100000, 1500000, 1400000),
('NV140', 11, 2025, 3000000, 0, 0.0, 0, 100000, 1500000, 1400000);


INSERT INTO PHIEULUONG (MAPHIEU, MANV, THANG, NAM, LUONGCB, TONGPHUCAP, TONGTHUONG, TONGPHAT, KHAUTRU, TONGLUONG, TRANGTHAI) VALUES
-- Dữ liệu Tháng 7/2025 (30 bản ghi)
('PL202507001', 'NV001', 7, 2025, 50000000, 5000000, 5000000, 0, 5000000, 59687500, N'ĐÃ DUYỆT'),
('PL202507002', 'NV002', 7, 2025, 40000000, 4500000, 4000000, 0, 4000000, 47000000, N'ĐÃ DUYỆT'),
('PL202507003', 'NV003', 7, 2025, 25000000, 3000000, 1500000, 0, 2500000, 27000000, N'ĐÃ DUYỆT'),
('PL202507004', 'NV004', 7, 2025, 30000000, 4000000, 3500000, 0, 3000000, 38250000, N'ĐÃ DUYỆT'),
('PL202507005', 'NV005', 7, 2025, 20000000, 3000000, 0, 0, 2000000, 22000000, N'CHƯA DUYỆT'),
('PL202507006', 'NV006', 7, 2025, 22000000, 2500000, 1000000, 0, 2200000, 23300000, N'ĐÃ DUYỆT'),
('PL202507007', 'NV007', 7, 2025, 18000000, 2000000, 0, 0, 1800000, 18200000, N'CHƯA DUYỆT'),
('PL202507008', 'NV008', 7, 2025, 15000000, 1500000, 0, 0, 1500000, 16500000, N'ĐÃ DUYỆT'),
('PL202507009', 'NV009', 7, 2025, 15000000, 1500000, 0, 0, 1500000, 15000000, N'ĐÃ DUYỆT'),
('PL202507010', 'NV010', 7, 2025, 13000000, 1500000, 0, 0, 1300000, 13200000, N'ĐÃ DUYỆT'),
('PL202507011', 'NV011', 7, 2025, 20000000, 3000000, 1000000, 0, 2000000, 23500000, N'ĐÃ DUYỆT'),
('PL202507012', 'NV012', 7, 2025, 15000000, 1500000, 0, 0, 1500000, 15000000, N'CHƯA DUYỆT'),
('PL202507013', 'NV013', 7, 2025, 13000000, 1500000, 0, 0, 1300000, 13200000, N'ĐÃ DUYỆT'),
('PL202507014', 'NV014', 7, 2025, 30000000, 4000000, 4000000, 0, 3000000, 38375000, N'ĐÃ DUYỆT'),
('PL202507015', 'NV015', 7, 2025, 14000000, 1500000, 0, 0, 1400000, 14100000, N'ĐÃ DUYỆT'),
('PL202507016', 'NV016', 7, 2025, 21000000, 2500000, 1000000, 0, 2100000, 22400000, N'ĐÃ DUYỆT'),
('PL202507017', 'NV017', 7, 2025, 13500000, 1500000, 0, 0, 1350000, 13650000, N'CHƯA DUYỆT'),
('PL202507018', 'NV018', 7, 2025, 14000000, 1500000, 0, 0, 1400000, 14100000, N'ĐÃ DUYỆT'),
('PL202507019', 'NV019', 7, 2025, 19000000, 3000000, 1000000, 0, 1900000, 22762500, N'ĐÃ DUYỆT'),
('PL202507020', 'NV020', 7, 2025, 13000000, 1500000, 0, 0, 1300000, 13200000, N'ĐÃ DUYỆT'),
('PL202507021', 'NV021', 7, 2025, 14500000, 1500000, 0, 0, 1450000, 14550000, N'CHƯA DUYỆT'),
('PL202507022', 'NV022', 7, 2025, 20000000, 3000000, 0, 0, 2000000, 21000000, N'ĐÃ DUYỆT'),
('PL202507023', 'NV023', 7, 2025, 16000000, 2000000, 0, 0, 1600000, 16400000, N'ĐÃ DUYỆT'),
('PL202507024', 'NV024', 7, 2025, 13000000, 1500000, 0, 0, 1300000, 13200000, N'ĐÃ DUYỆT'),
('PL202507025', 'NV025', 7, 2025, 15000000, 2000000, 0, 0, 1500000, 16437500, N'CHƯA DUYỆT'),
('PL202507026', 'NV026', 7, 2025, 13000000, 1500000, 0, 0, 1300000, 13200000, N'ĐÃ DUYỆT'),
('PL202507027', 'NV027', 7, 2025, 14000000, 2000000, 0, 0, 1400000, 14600000, N'ĐÃ DUYỆT'),
('PL202507028', 'NV028', 7, 2025, 15500000, 1500000, 0, 0, 1550000, 16631250, N'ĐÃ DUYỆT'),
('PL202507029', 'NV029', 7, 2025, 13000000, 1500000, 0, 0, 1300000, 13200000, N'CHƯA DUYỆT'),
('PL202507030', 'NV030', 7, 2025, 16000000, 2000000, 0, 0, 1600000, 18200000, N'ĐÃ DUYỆT'),
-- Dữ liệu Tháng 8/2025 (30 bản ghi)
('PL202508031', 'NV031', 8, 2025, 14000000, 2000000, 0, 0, 1400000, 14600000, N'ĐÃ DUYỆT'),
('PL202508032', 'NV032', 8, 2025, 15000000, 1500000, 0, 0, 1500000, 15000000, N'ĐÃ DUYỆT'),
('PL202508033', 'NV033', 8, 2025, 13000000, 1500000, 0, 0, 1300000, 13200000, N'CHƯA DUYỆT'),
('PL202508034', 'NV034', 8, 2025, 15500000, 1500000, 0, 0, 1550000, 17000000, N'ĐÃ DUYỆT'),
('PL202508035', 'NV035', 8, 2025, 14000000, 2000000, 0, 0, 1400000, 14600000, N'ĐÃ DUYỆT'),
('PL202508036', 'NV036', 8, 2025, 16000000, 2000000, 0, 0, 1600000, 16400000, N'ĐÃ DUYỆT'),
('PL202508037', 'NV037', 8, 2025, 14000000, 2000000, 0, 0, 1400000, 14600000, N'CHƯA DUYỆT'),
('PL202508038', 'NV038', 8, 2025, 15000000, 1500000, 0, 0, 1500000, 15937500, N'ĐÃ DUYỆT'),
('PL202508039', 'NV039', 8, 2025, 13000000, 1500000, 0, 0, 1300000, 13200000, N'ĐÃ DUYỆT'),
('PL202508040', 'NV040', 8, 2025, 15500000, 1500000, 0, 0, 1550000, 15450000, N'ĐÃ DUYỆT'),
('PL202508041', 'NV041', 8, 2025, 28000000, 3500000, 2000000, 0, 2800000, 30700000, N'ĐÃ DUYỆT'),
('PL202508042', 'NV042', 8, 2025, 20000000, 2500000, 1000000, 0, 2000000, 21500000, N'ĐÃ DUYỆT'),
('PL202508043', 'NV043', 8, 2025, 17000000, 2000000, 0, 0, 1700000, 17300000, N'CHƯA DUYỆT'),
('PL202508044', 'NV044', 8, 2025, 16000000, 1500000, 0, 0, 1600000, 15900000, N'ĐÃ DUYỆT'),
('PL202508045', 'NV045', 8, 2025, 18000000, 2000000, 0, 0, 1800000, 18200000, N'ĐÃ DUYỆT'),
('PL202508046', 'NV046', 8, 2025, 32000000, 4000000, 3000000, 0, 3200000, 35800000, N'ĐÃ DUYỆT'),
('PL202508047', 'NV047', 8, 2025, 25000000, 3000000, 1500000, 0, 2500000, 27000000, N'ĐÃ DUYỆT'),
('PL202508048', 'NV048', 8, 2025, 17500000, 2000000, 0, 0, 1750000, 17750000, N'CHƯA DUYỆT'),
('PL202508049', 'NV049', 8, 2025, 16000000, 1500000, 0, 0, 1600000, 15900000, N'ĐÃ DUYỆT'),
('PL202508050', 'NV050', 8, 2025, 18500000, 2000000, 0, 0, 1850000, 18650000, N'ĐÃ DUYỆT'),
('PL202508051', 'NV051', 8, 2025, 16000000, 1500000, 0, 0, 1600000, 15900000, N'ĐÃ DUYỆT'),
('PL202508052', 'NV052', 8, 2025, 17000000, 2000000, 0, 0, 1700000, 17300000, N'CHƯA DUYỆT'),
('PL202508053', 'NV053', 8, 2025, 15500000, 1500000, 0, 0, 1550000, 15450000, N'ĐÃ DUYỆT'),
('PL202508054', 'NV054', 8, 2025, 24000000, 3000000, 1000000, 0, 2400000, 25600000, N'ĐÃ DUYỆT'),
('PL202508055', 'NV055', 8, 2025, 16500000, 1500000, 0, 0, 1650000, 16350000, N'ĐÃ DUYỆT'),
('PL202508056', 'NV056', 8, 2025, 25000000, 3000000, 2000000, 0, 2500000, 27500000, N'ĐÃ DUYỆT'),
('PL202508057', 'NV057', 8, 2025, 12000000, 1000000, 0, 0, 1200000, 11800000, N'CHƯA DUYỆT'),
('PL202508058', 'NV058', 8, 2025, 26000000, 3500000, 2000000, 0, 2600000, 28900000, N'ĐÃ DUYỆT'),
('PL202508059', 'NV059', 8, 2025, 14000000, 1000000, 0, 0, 1400000, 13600000, N'ĐÃ DUYỆT'),
('PL202508060', 'NV060', 8, 2025, 13500000, 1000000, 0, 0, 1350000, 13150000, N'ĐÃ DUYỆT'),
-- Dữ liệu Tháng 9/2025 (30 bản ghi)
('PL202509061', 'NV061', 9, 2025, 27000000, 3500000, 2000000, 0, 2700000, 29800000, N'ĐÃ DUYỆT'),
('PL202509062', 'NV062', 9, 2025, 18000000, 2000000, 0, 0, 1800000, 18200000, N'ĐÃ DUYỆT'),
('PL202509063', 'NV063', 9, 2025, 12500000, 1000000, 0, 0, 1250000, 12250000, N'CHƯA DUYỆT'),
('PL202509064', 'NV064', 9, 2025, 28000000, 3500000, 2000000, 0, 2800000, 30700000, N'ĐÃ DUYỆT'),
('PL202509065', 'NV065', 9, 2025, 17000000, 2000000, 0, 0, 1700000, 17300000, N'ĐÃ DUYỆT'),
('PL202509066', 'NV066', 9, 2025, 14500000, 1000000, 0, 0, 1450000, 14050000, N'ĐÃ DUYỆT'),
('PL202509067', 'NV067', 9, 2025, 12000000, 1000000, 0, 0, 1200000, 11800000, N'CHƯA DUYỆT'),
('PL202509068', 'NV068', 9, 2025, 14000000, 1000000, 0, 0, 1400000, 13600000, N'ĐÃ DUYỆT'),
('PL202509069', 'NV069', 9, 2025, 12000000, 1000000, 0, 0, 1200000, 11800000, N'ĐÃ DUYỆT'),
('PL202509070', 'NV070', 9, 2025, 13000000, 1000000, 0, 0, 1300000, 12700000, N'ĐÃ DUYỆT'),
('PL202509071', 'NV071', 9, 2025, 26000000, 3000000, 4000000, 0, 2600000, 32025000, N'ĐÃ DUYỆT'),
('PL202509072', 'NV072', 9, 2025, 18000000, 2000000, 2500000, 0, 1800000, 20700000, N'ĐÃ DUYỆT'),
('PL202509073', 'NV073', 9, 2025, 15000000, 1500000, 1000000, 0, 1500000, 16000000, N'CHƯA DUYỆT'),
('PL202509074', 'NV074', 9, 2025, 15000000, 1500000, 1000000, 0, 1500000, 16000000, N'ĐÃ DUYỆT'),
('PL202509075', 'NV075', 9, 2025, 24000000, 3000000, 1500000, 0, 2400000, 26100000, N'ĐÃ DUYỆT'),
('PL202509076', 'NV076', 9, 2025, 13000000, 1000000, 0, 0, 1300000, 12700000, N'CHƯA DUYỆT'),
('PL202509077', 'NV077', 9, 2025, 20000000, 2500000, 1000000, 0, 2000000, 21500000, N'ĐÃ DUYỆT'),
('PL202509078', 'NV078', 9, 2025, 12500000, 1000000, 0, 0, 1250000, 12250000, N'ĐÃ DUYỆT'),
('PL202509079', 'NV079', 9, 2025, 15500000, 1500000, 1000000, 0, 1550000, 17631250, N'ĐÃ DUYỆT'),
('PL202509080', 'NV080', 9, 2025, 14500000, 1500000, 1000000, 0, 1450000, 15550000, N'CHƯA DUYỆT'),
('PL202509081', 'NV081', 9, 2025, 12000000, 1000000, 0, 0, 1200000, 11800000, N'ĐÃ DUYỆT'),
('PL202509082', 'NV082', 9, 2025, 14000000, 1500000, 1000000, 0, 1400000, 15100000, N'ĐÃ DUYỆT'),
('PL202509083', 'NV083', 9, 2025, 13000000, 1000000, 0, 0, 1300000, 12700000, N'ĐÃ DUYỆT'),
('PL202509084', 'NV084', 9, 2025, 15000000, 1500000, 1000000, 0, 1500000, 16000000, N'CHƯA DUYỆT'),
('PL202509085', 'NV085', 9, 2025, 12500000, 1000000, 0, 0, 1250000, 12250000, N'ĐÃ DUYỆT'),
('PL202509086', 'NV086', 9, 2025, 8000000, 1000000, 0, 0, 800000, 8600000, N'ĐÃ DUYỆT'),
('PL202509087', 'NV087', 9, 2025, 8200000, 1000000, 0, 0, 820000, 8380000, N'ĐÃ DUYỆT'),
('PL202509088', 'NV088', 9, 2025, 8500000, 1000000, 0, 0, 850000, 8650000, N'CHƯA DUYỆT'),
('PL202509089', 'NV089', 9, 2025, 8000000, 1000000, 0, 0, 800000, 8450000, N'ĐÃ DUYỆT'),
('PL202509090', 'NV090', 9, 2025, 8300000, 1000000, 0, 0, 830000, 8470000, N'ĐÃ DUYỆT'),
-- Dữ liệu Tháng 10/2025 (30 bản ghi)
('PL202510091', 'NV091', 10, 2025, 8000000, 1000000, 0, 0, 800000, 8700000, N'ĐÃ DUYỆT'),
('PL202510092', 'NV092', 10, 2025, 8500000, 1000000, 0, 0, 850000, 8650000, N'ĐÃ DUYỆT'),
('PL202510093', 'NV093', 10, 2025, 8200000, 1000000, 0, 0, 820000, 8380000, N'CHƯA DUYỆT'),
('PL202510094', 'NV094', 10, 2025, 8000000, 1000000, 0, 0, 800000, 8200000, N'ĐÃ DUYỆT'),
('PL202510095', 'NV095', 10, 2025, 8300000, 1000000, 0, 0, 830000, 9229375, N'ĐÃ DUYỆT'),
('PL202510096', 'NV096', 10, 2025, 8000000, 1000000, 0, 0, 800000, 8200000, N'ĐÃ DUYỆT'),
('PL202510097', 'NV097', 10, 2025, 8500000, 1000000, 0, 0, 850000, 8650000, N'CHƯA DUYỆT'),
('PL202510098', 'NV098', 10, 2025, 8200000, 1000000, 0, 0, 820000, 8790000, N'ĐÃ DUYỆT'),
('PL202510099', 'NV099', 10, 2025, 8000000, 1000000, 0, 0, 800000, 8200000, N'ĐÃ DUYỆT'),
('PL202510100', 'NV100', 10, 2025, 8500000, 1000000, 0, 0, 850000, 8650000, N'ĐÃ DUYỆT'),
('PL202510101', 'NV101', 10, 2025, 3000000, 500000, 0, 0, 300000, 1887500, N'CHƯA DUYỆT'),
('PL202510102', 'NV102', 10, 2025, 3000000, 500000, 0, 0, 300000, 1700000, N'ĐÃ DUYỆT'),
('PL202510103', 'NV103', 10, 2025, 3000000, 500000, 0, 0, 300000, 2075000, N'ĐÃ DUYỆT'),
('PL202510104', 'NV104', 10, 2025, 3000000, 500000, 0, 0, 300000, 1850000, N'ĐÃ DUYỆT'),
('PL202510105', 'NV105', 10, 2025, 3000000, 500000, 0, 0, 300000, 1925000, N'CHƯA DUYỆT'),
('PL202510106', 'NV106', 10, 2025, 20000000, 2000000, 0, 0, 2000000, 15000000, N'ĐÃ DUYỆT'),
('PL202510107', 'NV107', 10, 2025, 25000000, 3000000, 0, 0, 2500000, 13000000, N'ĐÃ DUYỆT'),
('PL202510108', 'NV108', 10, 2025, 18000000, 2000000, 0, 0, 1800000, 11450000, N'CHƯA DUYỆT'),
('PL202510109', 'NV109', 10, 2025, 3000000, 500000, 0, 0, 300000, 1793750, N'ĐÃ DUYỆT'),
('PL202510110', 'NV110', 10, 2025, 3000000, 500000, 0, 0, 300000, 1981250, N'ĐÃ DUYỆT'),
('PL202510111', 'NV111', 10, 2025, 3000000, 500000, 0, 0, 300000, 1700000, N'CHƯA DUYỆT'),
('PL202510112', 'NV112', 10, 2025, 3000000, 500000, 0, 0, 300000, 2168750, N'ĐÃ DUYỆT'),
('PL202510113', 'NV113', 10, 2025, 3000000, 500000, 0, 0, 300000, 2075000, N'ĐÃ DUYỆT'),
('PL202510114', 'NV114', 10, 2025, 21000000, 2000000, 0, 0, 2100000, 14337500, N'CHƯA DUYỆT'),
('PL202510115', 'NV115', 10, 2025, 26000000, 3000000, 0, 0, 2600000, 15025000, N'ĐÃ DUYỆT'),
('PL202510116', 'NV116', 10, 2025, 19000000, 2000000, 0, 0, 1900000, 11975000, N'ĐÃ DUYỆT'),
('PL202510117', 'NV117', 10, 2025, 3000000, 500000, 0, 0, 300000, 1700000, N'CHƯA DUYỆT'),
('PL202510118', 'NV118', 10, 2025, 3000000, 500000, 0, 0, 300000, 1887500, N'ĐÃ DUYỆT'),
('PL202510119', 'NV119', 10, 2025, 3000000, 500000, 0, 0, 300000, 1981250, N'ĐÃ DUYỆT'),
('PL202510120', 'NV120', 10, 2025, 3000000, 500000, 0, 0, 300000, 1850000, N'CHƯA DUYỆT'),
-- Dữ liệu Tháng 11/2025 (20 bản ghi - Thanh toán thôi việc/thưởng)
('PL202511121', 'NV121', 11, 2025, 14000000, 0, 7000000, 0, 500000, 6500000, N'ĐÃ DUYỆT'),
('PL202511122', 'NV122', 11, 2025, 13500000, 0, 6750000, 0, 500000, 6250000, N'ĐÃ DUYỆT'),
('PL202511123', 'NV123', 11, 2025, 16000000, 0, 8000000, 0, 500000, 7500000, N'ĐÃ DUYỆT'),
('PL202511124', 'NV124', 11, 2025, 13000000, 0, 6500000, 0, 500000, 6000000, N'ĐÃ DUYỆT'),
('PL202511125', 'NV125', 11, 2025, 11500000, 0, 5750000, 0, 500000, 5250000, N'ĐÃ DUYỆT'),
('PL202511126', 'NV126', 11, 2025, 15000000, 0, 7500000, 0, 500000, 7000000, N'ĐÃ DUYỆT'),
('PL202511127', 'NV127', 11, 2025, 14500000, 0, 7250000, 0, 500000, 6750000, N'ĐÃ DUYỆT'),
('PL202511128', 'NV128', 11, 2025, 8000000, 0, 4000000, 0, 500000, 3500000, N'ĐÃ DUYỆT'),
('PL202511129', 'NV129', 11, 2025, 15500000, 0, 7750000, 0, 500000, 7250000, N'ĐÃ DUYỆT'),
('PL202511130', 'NV130', 11, 2025, 13000000, 0, 6500000, 0, 500000, 6000000, N'ĐÃ DUYỆT'),
('PL202511131', 'NV131', 11, 2025, 3000000, 0, 1500000, 0, 100000, 1400000, N'CHƯA DUYỆT'),
('PL202511132', 'NV132', 11, 2025, 3000000, 0, 1500000, 0, 100000, 1400000, N'ĐÃ DUYỆT'),
('PL202511133', 'NV133', 11, 2025, 3000000, 0, 1500000, 0, 100000, 1400000, N'ĐÃ DUYỆT'),
('PL202511134', 'NV134', 11, 2025, 3000000, 0, 1500000, 0, 100000, 1400000, N'ĐÃ DUYỆT'),
('PL202511135', 'NV135', 11, 2025, 7500000, 0, 3750000, 0, 200000, 3550000, N'ĐÃ DUYỆT'),
('PL202511136', 'NV136', 11, 2025, 3000000, 0, 1500000, 0, 100000, 1400000, N'ĐÃ DUYỆT'),
('PL202511137', 'NV137', 11, 2025, 3000000, 0, 1500000, 0, 100000, 1400000, N'CHƯA DUYỆT'),
('PL202511138', 'NV138', 11, 2025, 3000000, 0, 1500000, 0, 100000, 1400000, N'ĐÃ DUYỆT'),
('PL202511139', 'NV139', 11, 2025, 3000000, 0, 1500000, 0, 100000, 1400000, N'ĐÃ DUYỆT'),
('PL202511140', 'NV140', 11, 2025, 3000000, 0, 1500000, 0, 100000, 1400000, N'ĐÃ DUYỆT');

INSERT INTO THUONGPHAT_TONGHOP (MANV, LOAI, SOTIEN, HE_SO, LYDO, NGAY_APDUNG, GHICHU) VALUES
-- 5 Thưởng thông thường (LOAI = 'Thuong')
('NV004', N'Thuong', 4000000, NULL, N'Thưởng hoàn thành dự án sớm 1 tháng (Dự án A)', '2025-11-20', N'QLDA'),
('NV016', N'Thuong', 2500000, NULL, N'Thưởng thành tích tiết kiệm chi phí vật liệu', '2025-11-15', N'TSMT'),
('NV006', N'Thuong', 1500000, NULL, N'Thưởng sáng kiến cải tiến quy trình thi công', '2025-11-01', NULL),
('NV001', N'Thuong', 10000000, NULL, N'Thưởng đạt mục tiêu doanh thu cuối năm (TGĐ)', '2025-12-30', NULL),
('NV019', N'Thuong', 500000, NULL, N'Thưởng hỗ trợ kỹ thuật ngoài giờ', '2025-10-10', N'PQLDA'),

-- 3 Thưởng Lễ Tết (LOAI = 'ThuongLeTet')
('NV002', N'ThuongLeTet', NULL, 2.0, N'Thưởng Tết Dương Lịch 2026 - Hệ số 2.0 Lương CB', '2026-01-01', N'Áp dụng cho khối văn phòng'),
('NV008', N'ThuongLeTet', NULL, 1.0, N'Thưởng Giữa năm 2026 - Hệ số 1.0 Lương CB', '2026-06-30', N'KSGS'),
('NV014', N'ThuongLeTet', NULL, 2.5, N'Thưởng Tết Nguyên Đán - Hệ số 2.5 Lương CB', '2026-02-15', N'GĐDA'),

-- 2 Phạt (LOAI = 'Phat')
('NV007', N'Phat', 700000, NULL, N'Phạt lỗi sơ suất trong bản vẽ thiết kế', '2025-11-10', N'KSTCCT'),
('NV010', N'Phat', 300000, NULL, N'Phạt vi phạm quy định về an toàn lao động', '2025-11-25', NULL);

--Nghĩ phép --
INSERT INTO NGAY_PHEP (MANV, LOAI, NGAY_BATDAU, NGAY_KETTHUC, SOGIO, LYDO, TRANGTHAI) VALUES
-- 1. Nghỉ phép năm (Đã duyệt)
('NV001', N'Nghỉ phép năm', '2025-12-01', '2025-12-05', 40, N'Du lịch cá nhân', N'DA_DUYET'),
-- 2. Nghỉ ốm (Đã duyệt)
('NV003', N'Nghỉ ốm', '2025-11-25', '2025-11-26', 16, N'Bị cảm cúm nặng', N'DA_DUYET'),
-- 3. Nghỉ phép không lương (Chưa duyệt)
('NV005', N'Nghỉ không lương', '2026-01-10', '2026-01-15', 48, N'Giải quyết việc gia đình gấp', N'CHUA_DUYET'),
-- 4. Nghỉ việc riêng (Đã duyệt)
('NV002', N'Nghỉ việc riêng', '2025-12-15', '2025-12-15', 8, N'Tham dự lễ tốt nghiệp của con', N'DA_DUYET'),
-- 5. Nghỉ phép nửa ngày (Đã duyệt)
('NV004', N'Nghỉ phép năm', '2025-12-08', '2025-12-08', 4, N'Đi khám răng', N'DA_DUYET'),
-- 6. Nghỉ phép năm dài hạn (Chờ duyệt)
('NV006', N'Nghỉ phép năm', '2026-03-01', '2026-03-10', 80, N'Về quê thăm gia đình', N'CHUA_DUYET'),
-- 7. Nghỉ ốm (Đã hủy)
('NV007', N'Nghỉ ốm', '2025-11-05', '2025-11-05', 8, N'Sốt nhẹ, đã tự hủy yêu cầu', N'DA_HUY'),
-- 8. Nghỉ phép theo giờ (Đã duyệt)
('NV008', N'Nghỉ phép năm', '2025-12-19', '2025-12-19', 2, N'Xin về sớm 2 tiếng', N'DA_DUYET'),
-- 9. Nghỉ phép năm (Đã duyệt)
('NV009', N'Nghỉ phép năm', '2026-01-02', '2026-01-03', 16, N'Nghỉ bù Tết Dương Lịch', N'DA_DUYET'),
-- 10. Nghỉ thai sản (Đã duyệt)
('NV010', N'Nghỉ thai sản', '2026-04-01', '2026-09-30', 1304, N'Nghỉ theo chế độ thai sản', N'DA_DUYET'),
-- 11. Nghỉ không lương (Bị từ chối)
('NV011', N'Nghỉ không lương', '2025-12-24', '2025-12-24', 8, N'Lý do cá nhân, không thể sắp xếp công việc', N'BI_TU_CHOI'),
-- 12. Nghỉ phép năm (Đã duyệt)
('NV012', N'Nghỉ phép năm', '2025-12-16', '2025-12-17', 16, N'Việc riêng', N'DA_DUYET'),
-- 13. Nghỉ phép năm (Đã duyệt)
('NV013', N'Nghỉ phép năm', '2026-02-05', '2026-02-12', 64, N'Nghỉ Tết Nguyên Đán', N'DA_DUYET'),
-- 14. Nghỉ phép năm (Đã duyệt)
('NV014', N'Nghỉ phép năm', '2025-12-22', '2025-12-23', 16, N'Chăm sóc người thân', N'DA_DUYET'),
-- 15. Nghỉ phép theo giờ (Chưa duyệt)
('NV015', N'Nghỉ phép năm', '2025-12-10', '2025-12-10', 3, N'Có hẹn bác sĩ', N'CHUA_DUYET'),
-- 16. Nghỉ cưới (Đã duyệt)
('NV016', N'Nghỉ cưới', '2026-05-05', '2026-05-09', 40, N'Tổ chức hôn lễ', N'DA_DUYET'),
-- 17. Nghỉ ốm (Đã duyệt)
('NV017', N'Nghỉ ốm', '2025-11-20', '2025-11-20', 8, N'Ngộ độc thực phẩm', N'DA_DUYET'),
-- 18. Nghỉ phép năm (Chưa duyệt)
('NV018', N'Nghỉ phép năm', '2026-01-20', '2026-01-21', 16, N'Đi công tác đột xuất', N'CHUA_DUYET'),
-- 19. Nghỉ phép năm (Đã duyệt)
('NV019', N'Nghỉ phép năm', '2025-12-25', '2025-12-25', 8, N'Nghỉ lễ Giáng Sinh', N'DA_DUYET'),
-- 20. Nghỉ không lương (Chưa duyệt)
('NV020', N'Nghỉ không lương', '2026-03-20', '2026-03-22', 24, N'Giải quyết việc gia đình', N'CHUA_DUYET');

INSERT INTO VITRITUYENDUNG (MAVT, TENVT, MOTA, NGAYDANG, TRANGTHAI) VALUES
-- 10 Vị trí Lãnh đạo/Quản lý cấp cao và Chuyên viên cấp cao
('VT001', N'Tổng Giám đốc Chi nhánh Miền Nam', N'Chức vụ: TGĐ. Quản lý toàn bộ hoạt động của chi nhánh.', '2025-10-01', N'Đang tuyển'),
('VT002', N'Phó Tổng Giám đốc Kinh doanh', N'Chức vụ: PGD. Phụ trách chiến lược và phát triển kinh doanh.', '2025-10-15', N'Đang tuyển'),
('VT003', N'Trợ lý Tổng Giám đốc', N'Chức vụ: TDA. Hỗ trợ TGĐ điều phối công việc và đối ngoại.', '2025-11-01', N'Đang tuyển'),
('VT004', N'Trưởng Phòng Quản lý Dự án', N'Chức vụ: TP. Lãnh đạo phòng, giám sát danh mục dự án.', '2025-11-05', N'Đang tuyển'),
('VT005', N'Giám đốc Dự án Cấp I', N'Chức vụ: GĐDA. Quản lý dự án tổng thầu từ A-Z.', '2025-10-01', N'Ngừng tuyển'),
('VT006', N'Phó Giám đốc Dự án (Hạ tầng)', N'Chức vụ: PQLDA. Hỗ trợ GĐDA trong công tác kỹ thuật và tiến độ.', '2025-08-01', N'Ngừng tuyển'),
('VT007', N'Chỉ huy Trưởng Công trình (Nhà cao tầng)', N'Chức vụ: CHDA. Điều hành toàn bộ hoạt động thi công tại hiện trường.', '2025-09-10', N'Ngừng tuyển'),
('VT008', N'Kỹ sư Trưởng Công trình', N'Chức vụ: KSTCCT. Quản lý và chịu trách nhiệm kỹ thuật thi công.', '2025-10-25', N'Tạm dừng'),
('VT009', N'Trưởng nhóm Kiểm toán Nội bộ', N'Chức vụ: TD. Lãnh đạo nhóm kiểm toán nội bộ các dự án.', '2025-11-12', N'Tạm dừng'),
('VT010', N'Kỹ sư Chuyên viên Thiết kế (Kết cấu)', N'Chức vụ: KSCV. Thiết kế và tối ưu hóa kết cấu công trình phức tạp.', '2025-09-20', N'Tạm dừng'),
DELETE FROM VITRITUYENDUNG;
-- 20 Vị trí Kỹ sư và Chuyên viên
('VT011', N'Kỹ sư Giám sát (Hiện trường) Dân dụng', N'Chức vụ: KSGS. Giám sát chất lượng và an toàn thi công.', '2025-11-15', N'Đang tuyển'),
('VT012', N'Kỹ sư Thi công (Bê tông & Hoàn thiện)', N'Chức vụ: KSTC. Triển khai thi công tại công trường.', '2025-11-18', N'Đang tuyển'),
('VT013', N'Kỹ sư Kết cấu (Cầu đường)', N'Chức vụ: KSKT. Thiết kế và phân tích kết cấu công trình giao thông.', '2025-11-20', N'Đang tuyển'),
('VT014', N'Kỹ sư An toàn Lao động', N'Chức vụ: KSAT. Thực hiện công tác an toàn, vệ sinh lao động (HSE).', '2025-11-22', N'Đang tuyển'),
('VT015', N'Kỹ sư Cung ứng Vật tư', N'Chức vụ: KSCU. Tìm kiếm NCC, đàm phán và thực hiện mua hàng.', '2025-11-25', N'Đang tuyển'),
('VT016', N'Kỹ sư Chuyên viên (M&E)', N'Chức vụ: KSCV. Chuyên sâu về thiết kế và thi công hệ thống M&E.', '2025-11-28', N'Đang tuyển'),
('VT017', N'Nhân viên Tài chính/Kế toán (Công nợ)', N'Chức vụ: NVTC. Theo dõi và quản lý công nợ khách hàng.', '2025-12-01', N'Đang tuyển'),
('VT018', N'Nhân viên Hành chính/Nhân sự (Lương)', N'Chức vụ: NVHC. Thực hiện công tác chấm công, tính lương, BHXH.', '2025-12-05', N'Đang tuyển'),
('VT019', N'Nhân viên Kinh doanh (Dự án)', N'Chức vụ: NVKD. Tìm kiếm và chào bán dịch vụ thi công/vật liệu.', '2025-12-10', N'Đang tuyển'),
('VT020', N'Nhân viên Pháp lý/Hợp đồng', N'Chức vụ: NVPL. Soạn thảo, rà soát hợp đồng và các vấn đề pháp lý.', '2025-12-12', N'Đang tuyển'),
('VT021', N'Kỹ sư Giám sát (Hiện trường) Giao thông', N'Chức vụ: KSGS. Giám sát thi công các công trình giao thông.', '2025-11-03', N'Ngừng tuyển'),
('VT022', N'Kỹ sư Thi công (Cầu đường)', N'Chức vụ: KSTC. Trực tiếp triển khai thi công cầu, đường.', '2025-08-20', N'Ngừng tuyển'),
('VT023', N'Kỹ sư Kết cấu (Nhà công nghiệp)', N'Chức vụ: KSKT. Thiết kế kết cấu nhà xưởng, công nghiệp.', '2025-09-05', N'Ngừng tuyển'),
('VT024', N'Nhân viên Tài chính/Kế toán (Thuế)', N'Chức vụ: NVTC. Lập và nộp các báo cáo thuế định kỳ.', '2025-09-15', N'Ngừng tuyển'),
('VT025', N'Kỹ sư An toàn (HSE)', N'Chức vụ: KSAT. Giám sát việc tuân thủ các quy định an toàn.', '2025-10-05', N'Ngừng tuyển'),
('VT026', N'Kỹ sư Cung ứng (Mua hàng Quốc tế)', N'Chức vụ: KSCU. Tìm kiếm và nhập khẩu vật tư, thiết bị.', '2025-10-10', N'Tạm dừng'),
('VT027', N'Nhân viên Kinh doanh (Bất động sản)', N'Chức vụ: NVKD. Phụ trách bán các sản phẩm Bất động sản của Công ty.', '2025-11-02', N'Tạm dừng'),
('VT028', N'Nhân viên Kiểm toán Nội bộ (Hiện trường)', N'Chức vụ: NVKTNB. Kiểm tra, đánh giá tại các công trường.', '2025-11-08', N'Tạm dừng'),
('VT029', N'Kỹ sư Thi công (Trắc đạc)', N'Chức vụ: KSTC. Thực hiện công tác trắc đạc, định vị công trình.', '2025-11-14', N'Tạm dừng'),
('VT030', N'Nhân viên Hành chính/Nhân sự (Tuyển dụng)', N'Chức vụ: NVHC. Phụ trách tuyển dụng các vị trí kỹ thuật.', '2025-11-21', N'Tạm dừng'),

-- 20 Vị trí Hỗ trợ và Lao động
('VT031', N'Kỹ sư Giám sát (Nội thất)', N'Chức vụ: KSGS. Giám sát chất lượng và tiến độ thi công nội thất.', '2025-12-15', N'Đang tuyển'),
('VT032', N'Kỹ sư Thi công (Cơ Điện)', N'Chức vụ: KSTC. Triển khai thi công hệ thống Cơ Điện tại công trường.', '2025-12-18', N'Đang tuyển'),
('VT033', N'Thủ kho Vật tư Tổng hợp', N'Chức vụ: TKL. Quản lý kho, nhập xuất và kiểm kê vật tư.', '2025-12-20', N'Đang tuyển'),
('VT034', N'Công nhân Lành nghề (Thợ Sơn)', N'Chức vụ: CNLT. Thi công các công tác sơn hoàn thiện.', '2025-12-22', N'Đang tuyển'),
('VT035', N'Nhân viên Tập sự Kế toán', N'Chức vụ: NVTV. Hỗ trợ phòng Kế toán các nghiệp vụ cơ bản.', '2025-12-25', N'Đang tuyển'),
('VT036', N'Trưởng nhóm Công nhân Xây tô', N'Chức vụ: TD. Lãnh đạo nhóm công nhân, chịu trách nhiệm chất lượng Xây tô.', '2025-12-28', N'Đang tuyển'),
('VT037', N'Thực tập sinh Kỹ sư An toàn', N'Chức vụ: NVTV. Hỗ trợ Kỹ sư An toàn trong việc lập hồ sơ.', '2026-01-01', N'Đang tuyển'),
('VT038', N'Nhân viên Pháp lý (Hành chính)', N'Chức vụ: NVPL. Soạn thảo văn bản, quản lý hồ sơ pháp lý.', '2026-01-05', N'Đang tuyển'),
('VT039', N'Thủ quỹ Chi nhánh', N'Chức vụ: TKL. Quản lý quỹ tiền mặt và thu chi nội bộ.', '2026-01-08', N'Đang tuyển'),
('VT040', N'Công nhân Lành nghề (Thợ Điện Lạnh)', N'Chức vụ: CNLT. Lắp đặt và bảo trì hệ thống điều hòa.', '2026-01-10', N'Đang tuyển'),
('VT041', N'Kỹ sư Kết cấu (Thép)', N'Chức vụ: KSKT. Thiết kế và triển khai kết cấu thép.', '2025-07-15', N'Ngừng tuyển'),
('VT042', N'Nhân viên Tài chính (Kiểm soát chi phí)', N'Chức vụ: NVTC. Phân tích và kiểm soát chi phí dự án.', '2025-08-25', N'Ngừng tuyển'),
('VT043', N'Nhân viên Hành chính (Văn thư)', N'Chức vụ: NVHC. Quản lý công văn, lưu trữ hồ sơ.', '2025-09-02', N'Ngừng tuyển'),
('VT044', N'Công nhân Lành nghề (Thợ Ốp lát)', N'Chức vụ: CNLT. Thi công ốp lát gạch, đá.', '2025-09-25', N'Ngừng tuyển'),
('VT045', N'Nhân viên Tập sự Giám sát', N'Chức vụ: NVTV. Hỗ trợ giám sát thi công móng cọc.', '2025-10-12', N'Ngừng tuyển'),
('VT046', N'Kỹ sư Giám sát (Hoàn thiện)', N'Chức vụ: KSGS. Giám sát chất lượng các công tác hoàn thiện.', '2025-11-04', N'Tạm dừng'),
('VT047', N'Kỹ sư Thi công (Hệ thống nước)', N'Chức vụ: KSTC. Triển khai thi công hệ thống cấp thoát nước.', '2025-11-16', N'Tạm dừng'),
('VT048', N'Kỹ sư Kết cấu (Bảo trì)', N'Chức vụ: KSKT. Kiểm tra và đề xuất sửa chữa kết cấu công trình cũ.', '2025-11-26', N'Tạm dừng'),
('VT049', N'Kỹ sư Cung ứng (Dịch vụ)', N'Chức vụ: KSCU. Cung ứng các dịch vụ thuê ngoài cho công trình.', '2025-12-03', N'Tạm dừng'),
('VT050', N'Nhân viên Kiểm toán Nội bộ (Quy trình)', N'Chức vụ: NVKTNB. Kiểm tra và đánh giá quy trình làm việc.', '2025-12-08', N'Tạm dừng');
-- A. CẬP NHẬT RÀNG BUỘC TRẠNG THÁI (Chỉ cho phép 2 giá trị)
ALTER TABLE VITRITUYENDUNG DROP CONSTRAINT IF EXISTS CHK_TRANGTHAI; -- Xóa ràng buộc cũ nếu có
ALTER TABLE VITRITUYENDUNG ADD CONSTRAINT CHK_TRANGTHAI 
CHECK (TRANGTHAI IN (N'Đang tuyển', N'Ngừng tuyển'));

-- B. CẬP NHẬT DỮ LIỆU CHỈ TIÊU & YÊU CẦU (Lấy từ bảng KYNANG)
-- Nhóm Lãnh đạo (VT001 - VT004)
UPDATE VITRITUYENDUNG SET CHITIEU = 1, TRANGTHAI = N'Đang tuyển', YEUCAU = (SELECT TENKN FROM KYNANG WHERE MAKN = 'KN016') WHERE MAVT = 'VT001';
UPDATE VITRITUYENDUNG SET CHITIEU = 1, TRANGTHAI = N'Đang tuyển', YEUCAU = (SELECT TENKN FROM KYNANG WHERE MAKN = 'KN004') WHERE MAVT = 'VT002';
UPDATE VITRITUYENDUNG SET CHITIEU = 2, TRANGTHAI = N'Đang tuyển', YEUCAU = (SELECT TENKN FROM KYNANG WHERE MAKN = 'KN012') WHERE MAVT = 'VT003';
UPDATE VITRITUYENDUNG SET CHITIEU = 1, TRANGTHAI = N'Đang tuyển', YEUCAU = (SELECT TENKN FROM KYNANG WHERE MAKN = 'KN001') WHERE MAVT = 'VT004';

-- Nhóm đã đủ người (Ngừng tuyển)
UPDATE VITRITUYENDUNG SET CHITIEU = 1, TRANGTHAI = N'Ngừng tuyển', YEUCAU = (SELECT TENKN FROM KYNANG WHERE MAKN = 'KN002') WHERE MAVT = 'VT005';
UPDATE VITRITUYENDUNG SET CHITIEU = 2, TRANGTHAI = N'Ngừng tuyển', YEUCAU = (SELECT TENKN FROM KYNANG WHERE MAKN = 'KN006') WHERE MAVT = 'VT006';

-- Cập nhật mặc định cho tất cả các mã còn lại (VT007 -> VT050)
UPDATE VITRITUYENDUNG 
SET CHITIEU = 2, 
    TRANGTHAI = N'Đang tuyển',
    YEUCAU = N'Kỹ năng chuyên môn theo vị trí'
WHERE CHITIEU IS NULL OR TRANGTHAI NOT IN (N'Đang tuyển', N'Ngừng tuyển');
-- Ứng viên --
INSERT INTO UNGVIEN (MAUV, HOTEN, SDT, EMAIL, DIACHI, NGAYNOP, CV_FILE, MAVT, TRANGTHAI) VALUES
-- 8 Ứng viên Đang chờ phỏng vấn (Chưa phỏng vấn)
('UV016', N'Phan Đình Kiên', '0915111222', 'kienpd@career.vn', N'345 Lê Lợi, Q.1, TP.HCM', '2025-11-29', N'/cv/uv016_Kien_KSGS.pdf', 'VT011', N'Chưa phỏng vấn'),
('UV017', N'Đào Thị Mỹ', '0915333444', 'mmyydt@mail.com', N'66 Lý Thường Kiệt, Q.10', '2025-11-28', N'/cv/uv017_My_KSTC.docx', 'VT012', N'Chưa phỏng vấn'),
('UV018', N'Vũ Hoàng Nam', '0915555666', 'namvh@recruitment.vn', N'111 Trường Sơn, Q.Tân Bình', '2025-11-27', N'/cv/uv018_Nam_KSCV.pdf', 'VT016', N'Chưa phỏng vấn'),
('UV019', N'Hồ Thanh Mai', '0915777888', 'hmai@jobsite.com', N'222 Võ Văn Kiệt, Q.1', '2025-11-26', N'/cv/uv019_Mai_NVHC.pdf', 'VT018', N'Chưa phỏng vấn'),
('UV020', N'Trần Minh Luân', '0915999000', 'luantm@gmail.com', N'333 Xô Viết Nghệ Tĩnh, Q. Bình Thạnh', '2025-11-25', N'/cv/uv020_Luan_NVKD.pdf', 'VT019', N'Chưa phỏng vấn'),
('UV021', N'Nguyễn Hồng Ân', '0916123456', 'annh@apply.com', N'444 Cách Mạng Tháng 8, Q.3', '2025-11-24', N'/cv/uv021_An_NVPL.pdf', 'VT020', N'Chưa phỏng vấn'),
('UV022', N'Lê Quang Vinh', '0916345678', 'vinhlq@newjob.vn', N'25 Nguyễn Huệ, TP.HCM', '2025-11-23', N'/cv/uv022_Vinh_KSTCCT.pdf', 'VT008', N'Chưa phỏng vấn'),
('UV023', N'Mai Cẩm Thúy', '0916567890', 'thuycm@search.net', N'12 Bến Vân Đồn, Q.4', '2025-11-22', N'/cv/uv023_Thuy_NVTC.pdf', 'VT017', N'Chưa phỏng vấn'),

-- 6 Ứng viên Đã phỏng vấn (Chờ kết quả)
('UV024', N'Trần Ngọc Hiền', '0916789012', 'hientn@cv.com', N'55 Hai Bà Trưng, Hà Nội', '2025-11-15', N'/cv/uv024_Hien_KSGS.pdf', 'VT021', N'Đã PV'),
('UV025', N'Bùi Văn Tùng', '0916901234', 'tungbv@job.vn', N'78 Lê Văn Sỹ, Q.3', '2025-11-10', N'/cv/uv025_Tung_KSTC.pdf', 'VT022', N'Đã PV'),
('UV026', N'Phạm Thu Nguyệt', '0917123456', 'nguyetpt@mail.com', N'45 Hoàng Diệu, Đà Nẵng', '2025-11-05', N'/cv/uv026_Nguyet_KSKT.pdf', 'VT023', N'Đã PV'),
('UV027', N'Đinh Tuấn Anh', '0917345678', 'anhdt@jobsite.vn', N'10 Võ Thị Sáu, Q.3', '2025-11-01', N'/cv/uv027_Anh_TP.pdf', 'VT004', N'Đã PV'),
('UV028', N'Nguyễn Thị Thu Hương', '0917567890', 'huongntt@gmail.com', N'33 Trương Định, Q.3', '2025-10-25', N'/cv/uv028_Huong_PGD.pdf', 'VT002', N'Đã PV'),
('UV029', N'Hoàng Văn Lực', '0917789012', 'luchv@apply.com', N'88 Phạm Ngọc Thạch, Q.3', '2025-10-20', N'/cv/uv029_Luc_TGĐ.pdf', 'VT001', N'Đã PV'),

-- 6 Ứng viên Đã có kết quả (Đậu/Rớt)
('UV030', N'Mai Văn Lộc', '0917901234', 'locmv@career.vn', N'99 Lý Tự Trọng, Q.1', '2025-10-15', N'/cv/uv030_Loc_TDA.pdf', 'VT003', N'Đậu'),
('UV031', N'Trần Hải Hà', '0918123456', 'hatran@mail.com', N'40 Lý Thường Kiệt, Q.10', '2025-10-10', N'/cv/uv031_Ha_PQLDA.pdf', 'VT006', N'Rớt'),
('UV032', N'Lê Đức Huy', '0918345678', 'huyld@jobsite.vn', N'213 Điện Biên Phủ, Q.3', '2025-10-05', N'/cv/uv032_Huy_CHDA.pdf', 'VT007', N'Đậu'),
('UV033', N'Phan Ngọc Ánh', '0918567890', 'anhpn@gmail.com', N'54 Ngô Thời Nhiệm, Q.3', '2025-09-30', N'/cv/uv033_Anh_TD.pdf', 'VT009', N'Rớt'),
('UV034', N'Đào Trung Hiếu', '0918789012', 'hieudt@apply.com', N'70 Pasteur, Q.1', '2025-09-25', N'/cv/uv034_Hieu_NVKTNB.pdf', 'VT028', N'Rớt'),
('UV035', N'Vũ Văn Minh', '0918901234', 'minhvv@career.vn', N'120 Nguyễn Đình Chiểu, Q.3', '2025-09-20', N'/cv/uv035_Minh_KSCV.pdf', 'VT010', N'Đậu');
UPDATE UNGVIEN 
SET TRANGTHAI = N'Đã phỏng vấn' 
WHERE TRANGTHAI = N'Đã PV' OR TRANGTHAI = N'Đã phỏng vấn';
--- Kết quả phỏng vấn ---
INSERT INTO KETQUA_PHONGVAN (MAUV, NGAYPV, DIEM, NHANXET, KETQUA) VALUES

('UV016', '2025-12-05', 8.5, N'Chuyên môn vững vàng về Giám sát Dân dụng, kinh nghiệm phù hợp. Đề nghị nhận.', N'Đậu'),    -- KSGS
('UV022', '2025-12-05', 8.2, N'Kỹ năng quản lý hiện trường tốt, có tố chất Kỹ sư Trưởng. Đề nghị nhận.', N'Đậu'),     -- KSTCCT
('UV021', '2025-12-05', 7.8, N'Nghiệp vụ Pháp lý tốt, kinh nghiệm xử lý tranh chấp hợp đồng. Đề nghị nhận.', N'Đậu'),     -- NVPL


('UV017', '2025-12-05', 7.0, N'Có kinh nghiệm thi công, nhưng cần cải thiện khả năng đọc bản vẽ M&E. Xếp Dự bị 1.', N'Dự Bị'), -- KSTC
('UV020', '2025-12-05', 7.4, N'Kỹ năng giao tiếp tốt, nhưng thiếu kinh nghiệm bán hàng dự án lớn. Xếp Dự bị 2.', N'Dự Bị'),  -- NVKD


('UV018', '2025-12-05', 5.5, N'Kiến thức chuyên sâu (M&E) còn hạn chế, chưa đáp ứng yêu cầu KSCV.', N'Rớt'),      -- KSCV
('UV019', '2025-12-05', 6.0, N'Thiếu kinh nghiệm tính toán Lương/BHXH thực tế theo yêu cầu.', N'Rớt'),            -- NVHC
('UV023', '2025-12-05', 4.9, N'Kiến thức Kế toán không vững, không trả lời được các vấn đề về thuế.', N'Rớt');       -- NVTC

DELETE FROM [dbo].[KETQUA_PHONGVAN]
WHERE [KETQUA] = N'Dự bị';
UPDATE [dbo].[KETQUA_PHONGVAN]
SET [KETQUA] = N'Rớt'
WHERE [KETQUA] NOT IN (N'Đậu');
---TUYENDUNGNHANVIEN--
INSERT INTO TUYEN_DUNG_NHANVIEN (MAUV, MANV, NGAYTUYEN, GHI_CHU) VALUES
('UV016', 'NV048', '2025-12-10', N'Nhận chính thức. Vị trí Kỹ sư Giám sát Dân dụng.'),
('UV022', 'NV049', '2025-12-10', N'Nhận chính thức. Vị trí Kỹ sư Trưởng Công trình.'),
('UV032', 'NV042', '2025-10-15', N'Nhận chính thức, ký HĐLĐ 2 năm. Vị trí Chỉ huy Trưởng Công trình.'),
('UV035', 'NV043', '2025-09-30', N'Nhận chính thức, ký HĐLĐ 3 năm. Vị trí Kỹ sư Chuyên viên Thiết kế (Kết cấu).'),
('UV021', 'NV050', '2025-12-15', N'Nhận chính thức. Vị trí Nhân viên Pháp lý/Hợp đồng.');

INSERT INTO PHONGBAN VALUES ('PB01', N'Hành chính', NULL, 0);
INSERT INTO CHUCVU VALUES ('CV01', N'Nhân viên', 500000);
GO

-----------------------------------------------------------------------------------------------------------------------------------------------------




-- TẠO VIEW
-- TẠO KHUNG NHÌN THỐNG KÊ NHÂN VIÊN THEO PHÒNG BAN --trung bình --

ALTER VIEW V_THONGKE_PHONGBAN AS 
SELECT 
    ISNULL(PB.MAPB, '') AS MAPB, -- Ép làm Key
    PB.TENPB,
    PB.TRUONGPHONG,
    ISNULL(COUNT(NV.MANV), 0) AS SoNhanVien
FROM PHONGBAN PB
LEFT JOIN NHANVIEN NV ON PB.MAPB = NV.MAPB
GROUP BY PB.MAPB, PB.TENPB, PB.TRUONGPHONG;
GO
--DEMO--
select *from V_THONGKE_PHONGBAN ;
GO

-- Tạo tạo một Khung nhìn (View) tổng hợp đặc biệt chỉ lấy hợp đồng làm việc mới nhất/hiện tại của mỗi người

ALTER VIEW V_NHANSU_TONGHOP AS
WITH LatestContract AS (
    SELECT 
        MAHD, MANV, LOAIHD, NGAYKY, NGAYHETHAN, LUONGTHOATHUAN,
        TRANGTHAI AS TRANGTHAI_HD,
        ROW_NUMBER() OVER (PARTITION BY MANV ORDER BY NGAYKY DESC, NGAYHETHAN DESC) AS rn
    FROM HOPDONG
)
SELECT 
    ISNULL(NV.MANV, '') AS MANV, -- Dùng ISNULL để EF hiểu đây là cột bắt buộc, dùng làm Key
    NV.HOTEN,
    NV.GIOITINH,
    NV.NGAYSINH,
    NV.DIACHI,
    NV.SDT,
    NV.EMAIL,
    NV.HINHANH,
    NV.TRINHDO,
    NV.NGAYVAOLAM,
    NV.TRANGTHAI AS TRANGTHAI_NV,
    NV.LoaiNV,
    PB.MAPB,
    PB.TENPB,
    CV.MACV,
    CV.TENCV,
    CV.PHUCAP,
    ISNULL(LC.MAHD, '') AS MAHD,
    LC.LOAIHD,
    LC.NGAYKY,
    LC.NGAYHETHAN,
    LC.LUONGTHOATHUAN,
    NV.LUONGCB AS LUONG_COBAN_HIENHANH,
    BH.LOAIBAOHIEM, 
    SK.TIENSUBENH,
    DATEDIFF(YEAR, NV.NGAYVAOLAM, GETDATE()) AS THAMNIEN_NAM
FROM NHANVIEN NV
INNER JOIN PHONGBAN PB ON NV.MAPB = PB.MAPB
INNER JOIN CHUCVU CV ON NV.MACV = CV.MACV
LEFT JOIN LatestContract LC ON NV.MANV = LC.MANV AND LC.rn = 1
LEFT JOIN THONGTINBAOHIEM BH ON NV.MANV = BH.MANV
LEFT JOIN THONGTINSUCKHOE SK ON NV.MANV = SK.MANV;
GO
UPDATE NHANVIEN
SET HINHANH = '~/Content/Images/' + MANV + '.jpg'
WHERE HINHANH IS NULL;
    --DEMO
SELECT * FROM V_NHANSU_TONGHOP;
GO





--Tạo thông tin nhân viên-- --đơn giản--
ALTER VIEW V_THONGTIN_NHANVIEN AS
SELECT 
    ISNULL(NV.MANV, '') AS MANV,
    NV.HOTEN,
    NV.GIOITINH,
    NV.NGAYSINH,
    NV.SDT,
    NV.EMAIL,
    NV.DIACHI,
    PB.TENPB,
    CV.TENCV,
    CV.PHUCAP,
    NV.NGAYVAOLAM,
    NV.LUONGCB,
    NV.TRANGTHAI
FROM NHANVIEN NV
LEFT JOIN PHONGBAN PB ON NV.MAPB = PB.MAPB
LEFT JOIN CHUCVU CV ON NV.MACV = CV.MACV;
GO
--DEMO--
Select*from V_THONGTIN_NHANVIEN;
GO

Create VIEW V_HOPDONG_TONGHOP AS
SELECT 
    ISNULL(HD.MAHD, '') AS MAHD,
    ISNULL(NV.MANV, '') AS MANV,
    NV.HOTEN,
    HD.LOAIHD,
    HD.NGAYKY,
    HD.NGAYHETHAN,
    HD.LUONGTHOATHUAN,
    HD.TRANGTHAI,
    -- Tính số ngày còn lại (Số dương là chưa hết hạn, số âm là đã quá hạn)
    DATEDIFF(DAY, GETDATE(), HD.NGAYHETHAN) AS SONGAYCONLAI,
    -- Gắn nhãn cảnh báo để dễ xử lý trên C#
    CASE 
        WHEN DATEDIFF(DAY, GETDATE(), HD.NGAYHETHAN) < 0 THEN N'Đã hết hạn'
        WHEN DATEDIFF(DAY, GETDATE(), HD.NGAYHETHAN) <= 30 THEN N'Sắp hết hạn'
        ELSE N'Còn hạn'
    END AS TINHTRANG_HIEULUC
FROM HOPDONG HD
JOIN NHANVIEN NV ON HD.MANV = NV.MANV;
GO
ALTER VIEW V_HOPDONG_TONGHOP AS
SELECT 
    ISNULL(HD.MAHD, '') AS MAHD,
    ISNULL(NV.MANV, '') AS MANV,
    NV.HOTEN,
    HD.LOAIHD,
    HD.NGAYKY,
    HD.NGAYHETHAN,
    HD.LUONGTHOATHUAN,
    HD.TRANGTHAI,
    DATEDIFF(DAY, GETDATE(), HD.NGAYHETHAN) AS SONGAYCONLAI,
    CASE 
        -- 1. Nếu người dùng đã chủ động nhập 'Hết hiệu lực' thì ưu tiên hiện Đã hết hạn luôn
        WHEN HD.TRANGTHAI = N'Hết hiệu lực' THEN N'Đã hết hạn'
        
        -- 2. Nếu là vô thời hạn thì mới tính là Còn hạn
        WHEN HD.NGAYHETHAN IS NULL THEN N'Còn hạn'
        
        -- 3. Các trường hợp còn lại tính theo ngày
        WHEN DATEDIFF(DAY, GETDATE(), HD.NGAYHETHAN) < 0 THEN N'Đã hết hạn'
        WHEN DATEDIFF(DAY, GETDATE(), HD.NGAYHETHAN) <= 30 THEN N'Sắp hết hạn'
        ELSE N'Còn hạn'
    END AS TINHTRANG_HIEULUC
FROM HOPDONG HD
JOIN NHANVIEN NV ON HD.MANV = NV.MANV;
--DEMO--
select *from V_HOPDONG_TONGHOP
GO
GO
GO
USE QLNSCTABC;
GO
SELECT SUM(SOTIEN) 
FROM THUONGPHAT_TONGHOP 
WHERE MANV = 'NV002' -- Mã của bà Hương
AND LOAI = N'thưởng' 
AND MONTH(NGAY_APDUNG) = 5 
AND YEAR(NGAY_APDUNG) = 2025
ALTER VIEW V_BANG_LUONG_TONG_HOP AS
SELECT 
    ISNULL(L.MALUONG, 0) AS MALUONG, 
    ISNULL(L.MANV, '') AS MANV,
    ISNULL(NV.HOTEN, N'Chưa rõ') AS HOTEN,
    ISNULL(L.THANG, 0) AS THANG,
    ISNULL(L.NAM, 0) AS NAM,
    ISNULL(PB.TENPB, N'Chưa có phòng') AS TENPB,
    ISNULL(L.LUONGCB, 0) AS LUONGCB,
    ISNULL(L.PHUCAP, 0) AS PHUCAP,

    -- 1. Tổng giờ làm thực tế (Giờ đi làm + Giờ nghỉ phép có lương)
    ISNULL((SELECT SUM(CASE 
                        WHEN TRANGTHAI = N'Nghỉ phép' THEN 8 -- Nếu nghỉ phép thì tính đủ 8 tiếng
                        ELSE SOGIOCONG 
                      END) 
            FROM CHAMCONG_TONGHOP CC 
            WHERE CC.MANV = L.MANV AND MONTH(CC.NGAY) = L.THANG AND YEAR(CC.NGAY) = L.NAM), 0) AS SOGIOLAMVIEC,

    -- 2. Thưởng đột xuất 
    ISNULL((SELECT SUM(SOTIEN) FROM THUONGPHAT_TONGHOP TP 
            WHERE TP.MANV = L.MANV 
            AND (TP.LOAI LIKE N'%Thưởng%' OR TP.LOAI LIKE N'%thuong%')
            AND MONTH(TP.NGAY_APDUNG) = L.THANG AND YEAR(TP.NGAY_APDUNG) = L.NAM), 0) AS THUONG_DOT_XUAT,

    -- 3. Khấu trừ phạt
    ISNULL((SELECT SUM(SOTIEN) FROM THUONGPHAT_TONGHOP TP 
            WHERE TP.MANV = L.MANV 
            AND (TP.LOAI LIKE N'%Phạt%' OR TP.LOAI LIKE N'%phat%')
            AND MONTH(TP.NGAY_APDUNG) = L.THANG AND YEAR(TP.NGAY_APDUNG) = L.NAM), 0) AS KHAUTRU_PHAT,

    -- 4. Tiền lương tự động (Tính trên giờ công thực tế + giờ nghỉ phép)
    CAST(ROUND((ISNULL(L.LUONGCB, 0) / 208.0) * ISNULL((SELECT SUM(CASE WHEN TRANGTHAI = N'Nghỉ phép' THEN 8 ELSE SOGIOCONG END) 
                FROM CHAMCONG_TONGHOP CC 
                WHERE CC.MANV = L.MANV AND MONTH(CC.NGAY) = L.THANG AND YEAR(CC.NGAY) = L.NAM), 0), 0) AS MONEY) AS TIENLUONG_AUTO,

    -- 5. Tổng lương thật nhận (Trước thuế)
    CAST(ROUND(
        ((ISNULL(L.LUONGCB, 0) / 208.0) * ISNULL((SELECT SUM(CASE WHEN TRANGTHAI = N'Nghỉ phép' THEN 8 ELSE SOGIOCONG END) 
                 FROM CHAMCONG_TONGHOP CC 
                 WHERE CC.MANV = L.MANV AND MONTH(CC.NGAY) = L.THANG AND YEAR(CC.NGAY) = L.NAM), 0)) 
        + ISNULL(L.PHUCAP, 0) 
        + ISNULL((SELECT SUM(SOTIEN) FROM THUONGPHAT_TONGHOP TP WHERE TP.MANV = L.MANV AND (TP.LOAI LIKE N'%Thưởng%' OR TP.LOAI LIKE N'%thuong%') AND MONTH(TP.NGAY_APDUNG) = L.THANG AND YEAR(TP.NGAY_APDUNG) = L.NAM), 0)
        - ISNULL((SELECT SUM(SOTIEN) FROM THUONGPHAT_TONGHOP TP WHERE TP.MANV = L.MANV AND (TP.LOAI LIKE N'%Phạt%' OR TP.LOAI LIKE N'%phat%') AND MONTH(TP.NGAY_APDUNG) = L.THANG AND YEAR(TP.NGAY_APDUNG) = L.NAM), 0), 0
    ) AS MONEY) AS TONGLUONG_THAT
FROM LUONG L
JOIN NHANVIEN NV ON L.MANV = NV.MANV
LEFT JOIN PHONGBAN PB ON NV.MAPB = PB.MAPB;
GO
--DEMO--
Select *from V_BANG_LUONG_TONG_HOP

-- SHOW KẾT QUẢ PHỎNG VẤN -- trung bình --
go
ALTER VIEW V_UNGVIEN_KQ AS 
SELECT 
    ISNULL(UV.MAUV, '') AS MAUV, 
    UV.HOTEN,
    UV.SDT,
    UV.EMAIL,
    VT.TENVT,
    KQ.NGAYPV,
    KQ.DIEM,
    KQ.KETQUA
FROM UNGVIEN UV
LEFT JOIN VITRITUYENDUNG VT ON UV.MAVT = VT.MAVT
LEFT JOIN KETQUA_PHONGVAN KQ ON UV.MAUV = KQ.MAUV;
GO

--DEMO--
select *from V_UNGVIEN_KQ;
GO





--Xếp loại nhân viên theo A B C
ALTER VIEW V_XEPLOAI_NV AS 
SELECT 
    ISNULL(NV.MANV, '') AS MANV,
    NV.HOTEN,
    ISNULL(SUM(CC.SOGIOCONG), 0) AS TongGio1ngay,
    CASE
        WHEN SUM(CC.SOGIOCONG) >= 8 THEN 'A'
        WHEN SUM(CC.SOGIOCONG) >= 6 THEN 'B'
        ELSE 'C'
    END AS XepLoai
FROM NHANVIEN NV
JOIN CHAMCONG_TONGHOP CC ON NV.MANV = CC.MANV
GROUP BY NV.MANV, NV.HOTEN;
GO
--DEMO--

select*from V_XEPLOAI_NV;
GO

-----------------------------------------------------------------------------------------------------------------------------------------------
-- STORED PRODUCEDỦRE
-- TỰ ĐỘNG TĂNG NHÂN VIÊN VÀ KIỂM TRA COI CÓ TRÙNG KHÔNG 
CREATE PROCEDURE SP_THEM_NHANVIEN  --phức tạp--
(
     @MANV VARCHAR(10),
    @HOTEN NVARCHAR(100),
    @GIOITINH NVARCHAR(5), 
    @NGAYSINH DATE, 
    @SDT VARCHAR(15), 
    @DIACHI NVARCHAR(255), 
    @TRINHDO NVARCHAR(50), 
    @LOAINV NVARCHAR(50), 
    @MAPB VARCHAR(10),
    @MACV VARCHAR(10),
    @LUONGCB MONEY,
    @NGAYVAOLAM DATE
)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRAN;
        IF EXISTS (SELECT 1 FROM NHANVIEN WHERE MANV = @MANV)
        BEGIN
            RAISERROR(N'Mã nhân viên đã tồn tại!', 16, 1);
            ROLLBACK TRAN;
            RETURN;
        END

       INSERT INTO NHANVIEN(MANV, HOTEN, GIOITINH, NGAYSINH, SDT, DIACHI, MAPB, MACV, TRINHDO, NGAYVAOLAM, LUONGCB, TRANGTHAI, LoaiNV)
        VALUES (@MANV, @HOTEN, @GIOITINH, @NGAYSINH, @SDT, @DIACHI, @MAPB, @MACV, @TRINHDO, @NGAYVAOLAM, @LUONGCB, N'Đang làm', @LOAINV);


        UPDATE PHONGBAN 
        SET SOLUONGNV = SOLUONGNV + 1
        WHERE MAPB = @MAPB;

        COMMIT TRAN;
    END TRY
    BEGIN CATCH
        ROLLBACK TRAN;
        RAISERROR(N'Lỗi thêm nhân viên!', 16, 1);
    END CATCH
END;
GO



--DEMO--
EXEC SP_THEM_NHANVIEN
    @MANV = 'NV142', 
    @HOTEN = N'Trương Tấn Thịnh ',
    @GIOITINH = N'Nữ',
    @NGAYSINH = '2000-01-01',
    @SDT = '0987112233',
    @DIACHI = N'Địa chỉ SP',
    @TRINHDO = N'Đại học',
    @LOAINV = N'Full-time',
    @MAPB = 'KD01', 
    @MACV = 'NVKD',
    @LUONGCB = 11000000.00,
    @NGAYVAOLAM = '2025-12-16';
    SELECT * FROM NHANVIEN WHERE MANV = 'NV142';
    SELECT MAPB, SOLUONGNV FROM PHONGBAN WHERE MAPB = 'KD01';
    GO

-- TỰ TÍNH LƯƠNG: SỐ GIỜ LÀM * LƯƠNG CƠ BẢN / 26 NGÀY + THƯỞNG / PHỤ CẤP / TRỪ
CREATE PROCEDURE SP_TINHLUONG --phức tạp--
(
    @MANV VARCHAR(10),
    @THANG INT,
    @NAM INT
)
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO LUONG(MANV, THANG, NAM, 
                      LUONGCB, PHUCAP, SOGIOLAMVIEC,
                      TIENLUONG, THUONG, KHAUTRU, TONGLUONG)
    SELECT 
        NV.MANV,
        @THANG,
        @NAM,
        NV.LUONGCB,
        CV.PHUCAP,
        SUM(CC.SOGIOCONG),
        SUM(CC.SOGIOCONG) * (NV.LUONGCB / 26 / 8),
        ISNULL(SUM(TP.SOTIEN),0),
        0,
        (SUM(CC.SOGIOCONG) * (NV.LUONGCB / 26 / 8)) 
        + ISNULL(SUM(TP.SOTIEN),0)
    FROM NHANVIEN NV
    JOIN CHUCVU CV ON NV.MACV = CV.MACV
    JOIN CHAMCONG_TONGHOP CC ON NV.MANV = CC.MANV 
         AND MONTH(CC.NGAY) = @THANG AND YEAR(CC.NGAY) = @NAM
    LEFT JOIN THUONGPHAT_TONGHOP TP ON NV.MANV = TP.MANV
         AND MONTH(TP.NGAY_APDUNG) = @THANG
         AND YEAR(TP.NGAY_APDUNG) = @NAM
    WHERE NV.MANV = @MANV
    GROUP BY NV.MANV, NV.LUONGCB, CV.PHUCAP;
END;
GO
--demo--
EXEC SP_TINHLUONG @MANV = 'NV001', @THANG = 7, @NAM = 2025;
SELECT * FROM LUONG 
WHERE MANV = 'NV001' AND THANG = 7 AND NAM = 2025;
GO
-- QUẢN LÝ NGHỈ VIEC
CREATE PROCEDURE SP_NGHIVIEC_NV -- trung bình --
@MANV VARCHAR(10)
AS
BEGIN
    BEGIN TRAN;
    UPDATE NHANVIEN
    SET TRANGTHAI = N'Đã nghỉ'
    WHERE MANV = @MANV;

    UPDATE HOPDONG
    SET TRANGTHAI = N'Hết hiệu lực'
    WHERE MANV = @MANV;

    COMMIT;
END;
GO
--DEMO--
SELECT MANV, TRANGTHAI FROM NHANVIEN WHERE MANV = 'NV002';
EXEC SP_NGHIVIEC_NV @MANV = 'NV002';
SELECT MANV, TRANGTHAI FROM NHANVIEN WHERE MANV = 'NV002';
SELECT MAHD, TRANGTHAI FROM HOPDONG WHERE MANV = 'NV002';
GO
--Chuyển phòng ban --phức tạp--
CREATE PROCEDURE SP_CHUYEN_PHONGBAN
    @MANV VARCHAR(10),
    @MAPB_MOI VARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @MAPB_CU VARCHAR(10);

    BEGIN TRY
        BEGIN TRAN;

      
        SELECT @MAPB_CU = MAPB FROM NHANVIEN WHERE MANV = @MANV;

        IF @MAPB_CU IS NULL
        BEGIN
            RAISERROR(N'Nhân viên không tồn tại!', 16, 1);
            ROLLBACK TRAN;
            RETURN;
        END

      
        IF @MAPB_CU = @MAPB_MOI
        BEGIN
            RAISERROR(N'Nhân viên đã ở phòng ban này rồi!', 16, 1);
            ROLLBACK TRAN;
            RETURN;
        END

        
        UPDATE NHANVIEN
        SET MAPB = @MAPB_MOI
        WHERE MANV = @MANV;

       
        UPDATE PHONGBAN
        SET SOLUONGNV = ISNULL(SOLUONGNV, 1) - 1
        WHERE MAPB = @MAPB_CU;

     
        UPDATE PHONGBAN
        SET SOLUONGNV = ISNULL(SOLUONGNV, 0) + 1
        WHERE MAPB = @MAPB_MOI;

        COMMIT TRAN;
        PRINT N'Chuyển phòng ban thành công!';
    END TRY
    BEGIN CATCH
        ROLLBACK TRAN;
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR(@ErrorMessage, 16, 1);
    END CATCH
END;
GO
---DEMO--
SELECT MAPB, TENPB, SOLUONGNV FROM PHONGBAN WHERE MAPB IN ('KD01', 'KT01'); --KD01 16-- --KT01 18 --
SELECT MANV, HOTEN, MAPB FROM NHANVIEN WHERE MANV = 'NV071'; --MA pb ban đầu MKTG-- 
EXEC SP_CHUYEN_PHONGBAN @MANV = 'NV071', @MAPB_MOI = 'KT01';
GO

------------------------------------------------------------------------------------------------------------------------
CREATE FUNCTION FN_THAMNIEN_NV (@MANV VARCHAR(10))
RETURNS INT
AS
BEGIN
    DECLARE @NAM INT;
    SELECT @NAM = DATEDIFF(YEAR, NGAYVAOLAM, GETDATE())
    FROM NHANVIEN WHERE MANV = @MANV;
    RETURN @NAM;
END;
GO
--DEMO--
SELECT dbo.FN_THAMNIEN_NV('NV004') AS SoNamThamNien;
GO
--Tinh luong OT -- trung bình --

CREATE FUNCTION FN_TINH_LUONG_OT (
    @MANV VARCHAR(10),
    @THANG INT,
    @NAM INT
)
RETURNS MONEY
AS
BEGIN
   
    DECLARE @LUONGCB MONEY;
    DECLARE @LUONG_GIO_CO_BAN MONEY;
    DECLARE @TONG_GIO_OT DECIMAL(18, 2);
    DECLARE @TONG_TIEN_OT MONEY;
   
    SELECT @LUONGCB = LUONGCB 
    FROM NHANVIEN 
    WHERE MANV = @MANV;
    IF @LUONGCB IS NULL OR @LUONGCB <= 0
    BEGIN
        RETURN 0;
    END

    
    SET @LUONG_GIO_CO_BAN = @LUONGCB / 26.0 / 8.0;

    SELECT @TONG_GIO_OT = ISNULL(SUM(CC.GIOOT), 0)
    FROM CHAMCONG_TONGHOP CC
    WHERE CC.MANV = @MANV
      AND MONTH(CC.NGAY) = @THANG 
      AND YEAR(CC.NGAY) = @NAM;

 
    SET @TONG_TIEN_OT = @TONG_GIO_OT * @LUONG_GIO_CO_BAN * 1.5;
    
    RETURN @TONG_TIEN_OT;
END;
GO
--DEMO--
INSERT INTO CHAMCONG_TONGHOP (
    MANV, NGAY, GHICHU, 
    GIOVAO, GIORA, SOGIOCONG, 
    GIOOT, 
    LOAIBS, GIOVAO_BS, GIORA_BS, SOGIOCONG_BS, 
    TRANGTHAI, MADD, TENDIADIEM, DIACHI
) 
VALUES
(
    'NV001', 
    '2025-12-16', 
    N'Làm việc tại Công trình A và tăng ca', 
    '08:00:00', 
    '17:00:00', 
    8.0,
    2.0, 
    NULL,           
    '17:00:00',     
    '19:00:00',    
    2.0,            

    N'ĐãDuyệt', 
    'CTRA', 
    N'Công trình A', 
    N'Đường ABC, Quận 2 Bà Trưng'
);
GO
--DEMO
SELECT dbo.FN_TINH_LUONG_OT('NV001', 12, 2025) AS TongTienOT;
GO
---MỤC KIỂM TRA XEM CÓ PHẢI NGÀY LỄ K-- --dễ--

CREATE FUNCTION FN_KIEMTRA_NGAY_LE (
    @NGAY_CHECK DATE
)
RETURNS BIT 
AS
BEGIN
    DECLARE @IS_HOLIDAY BIT;
    
    IF EXISTS (
        SELECT 1 
        FROM DANHMUC_NGAYLE 
        WHERE NGAY = @NGAY_CHECK
    )
    BEGIN
        SET @IS_HOLIDAY = 1; 
    END
    ELSE
    BEGIN
        SET @IS_HOLIDAY = 0; 
    END;
    RETURN @IS_HOLIDAY;
END;
GO
---DEMO--
SELECT dbo.FN_KIEMTRA_NGAY_LE('2025-04-30') AS LaNgayLe_30_04;

SELECT dbo.FN_KIEMTRA_NGAY_LE('2025-12-26') AS LaNgayLe_26_12;
GO
--Tạo 1 bảng có hướng --
CREATE FUNCTION FN_DANHSACH_NV_THEO_PHONG (
    @MAPB VARCHAR(10)
)
RETURNS TABLE
AS
RETURN (
    SELECT 
        NV.MANV, 
        NV.HOTEN, 
        CV.TENCV, 
        NV.TRANGTHAI
    FROM NHANVIEN NV
    JOIN CHUCVU CV ON NV.MACV = CV.MACV
    WHERE NV.MAPB = @MAPB
);
GO
--DEMO--
SELECT * FROM dbo.FN_DANHSACH_NV_THEO_PHONG('KD01');
GO



---------------------------------------------------------------------------------------------------------------------------------------


-- Không cho nhân viên nghỉ chấm công 
CREATE TRIGGER TRG_KHONG_CHAMCONG_NV_NGHIVIEC
ON CHAMCONG_TONGHOP
AFTER INSERT
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN NHANVIEN nv ON i.MANV = nv.MANV
        WHERE nv.TRANGTHAI = N'Đã nghỉ'
    )
    BEGIN
        RAISERROR(N'Nhân viên đã nghỉ việc, không được chấm công!',16,1);
        ROLLBACK;
    END
END;

--DEMO--

BEGIN TRY
    INSERT INTO CHAMCONG_TONGHOP (MANV, NGAY, GHICHU, GIOVAO, GIORA, SOGIOCONG, GIOOT, LOAIBS, GIOVAO_BS, GIORA_BS, SOGIOCONG_BS, TRANGTHAI, MADD, TENDIADIEM, DIACHI)
    VALUES 
    (
        'NV002', 
        '2025-11-30', 
        N'Có cuộc họp với đối tác buổi chiều', 
        '08:30:00', 
        '17:30:00', 
        8.0, 
        0.0, 
        NULL, NULL, NULL, NULL, 
        N'ĐãDuyệt', 
        'VPCH', 
        N'Văn phòng Hội sở', 
        N'12 Bến Văn Đồn'
    );
    
    PRINT N'LỖI! Dữ liệu đã được chèn. Trigger có thể chưa hoạt động.';

END TRY
BEGIN CATCH

    PRINT N'--- KẾT QUẢ CỦA TRIGGER: ---';
    PRINT ERROR_MESSAGE(); 
    PRINT N'Giao dịch INSERT đã bị ROLLBACK thành công!';
END CATCH

SELECT 
    COUNT(*) AS SoLuongDongDuocChen
FROM 
    CHAMCONG_TONGHOP 
WHERE 
    MANV = 'NV002' AND NGAY = '2025-11-30';
    GO
--Tự dộng khóa nhân viên hết hợp đồng
CREATE TRIGGER TRG_TU_DONG_KHOA_NV_HETHD
ON HOPDONG
AFTER UPDATE
AS
BEGIN
    UPDATE NV
    SET TRANGTHAI = N'Đã nghỉ'
    FROM NHANVIEN NV
    JOIN inserted i ON NV.MANV = i.MANV
    WHERE i.NGAYHETHAN < GETDATE()
      AND i.TRANGTHAI = N'Hết hiệu lực';
END;
GO
-- DEMO--
SELECT MANV, TRANGTHAI FROM NHANVIEN WHERE MANV = 'NV018';


UPDATE HOPDONG
SET NGAYHETHAN = '2023-04-01', 
    TRANGTHAI = N'Còn hiệu lực' 
WHERE MAHD = 'HD023' AND MANV = 'NV018';

UPDATE HOPDONG
SET TRANGTHAI = N'Hết hiệu lực'
WHERE MAHD = 'HD023' AND MANV = 'NV018';

SELECT MANV, TRANGTHAI 
FROM NHANVIEN 
WHERE MANV = 'NV018';
GO
-- Ghi vô log khi cập nhật lương
CREATE TRIGGER TRG_AUDIT_LUONG
ON LUONG
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    INSERT INTO AUDIT_LOG(TENBANG, HANHDONG, NGUOITHUCHIEN)
    VALUES
    (
        N'LUONG',
        CASE 
            WHEN EXISTS (SELECT 1 FROM inserted) 
                 AND EXISTS (SELECT 1 FROM deleted) THEN N'Cập nhật'
            WHEN EXISTS (SELECT 1 FROM inserted) THEN N'Thêm mới'
            ELSE N'Xóa'
        END,
        SYSTEM_USER
    );
END;




--Tối ưu hiệu năng
CREATE INDEX IDX_CC_MANV_NGAY
ON CHAMCONG_TONGHOP(MANV, NGAY);
GO
-----------------------------------------------------------------------------------------------------------------------------------------
-- TẠO USER VÀ PHÂN QUYỀN
CREATE LOGIN HR_ADMIN WITH PASSWORD = 'az123456789';
CREATE LOGIN HR_STAFF WITH PASSWORD = 'az12345678';
CREATE LOGIN HR_VIEWER WITH PASSWORD = 'az1234567';


CREATE USER HR_ADMIN FOR LOGIN HR_ADMIN;
CREATE USER HR_STAFF FOR LOGIN HR_STAFF;
CREATE USER HR_VIEWER FOR LOGIN HR_VIEWER;

CREATE ROLE ROLE_ADMIN;
CREATE ROLE ROLE_NHANVIEN;
CREATE ROLE ROLE_XEM;
ALTER ROLE ROLE_ADMIN ADD MEMBER HR_ADMIN;
ALTER ROLE ROLE_NHANVIEN ADD MEMBER HR_STAFF;
ALTER ROLE ROLE_XEM ADD MEMBER HR_VIEWER;
GRANT CONTROL ON DATABASE::QLNSCTABC TO ROLE_ADMIN;
GRANT SELECT, INSERT, UPDATE ON NHANVIEN TO ROLE_NHANVIEN;
GRANT SELECT, INSERT, UPDATE ON HOPDONG TO ROLE_NHANVIEN;
GRANT SELECT ON PHONGBAN TO ROLE_NHANVIEN;
GRANT EXECUTE ON SP_THEM_NHANVIEN TO ROLE_NHANVIEN;
GRANT EXECUTE ON SP_CHUYEN_PHONGBAN TO ROLE_NHANVIEN;
GRANT EXECUTE ON SP_NGHIVIEC_NV TO ROLE_NHANVIEN;
GRANT SELECT ON V_THONGKE_PHONGBAN TO ROLE_XEM;
GRANT SELECT ON V_BANG_LUONG TO ROLE_XEM;
GRANT SELECT ON V_LUONG_PHONGBAN TO ROLE_XEM;
DENY SELECT, INSERT, UPDATE, DELETE ON LUONG TO ROLE_NHANVIEN;
DENY SELECT, INSERT, UPDATE, DELETE ON LUONG TO ROLE_XEM;
GRANT SELECT ON V_LUONG_CANHAN TO ROLE_NHANVIEN;
DENY SELECT ON LUONG TO ROLE_NHANVIEN;


EXECUTE AS USER = 'HR_STAFF';
SELECT * FROM NHANVIEN; -- OK
SELECT * FROM LUONG;    -- BỊ CHẶN
REVERT;

-- Giả lập đăng nhập bằng tài khoản nhân viên (chỉ có quyền xem/thêm, không có quyền xóa)
EXECUTE AS USER = 'HR_STAFF';

-- Lệnh này sẽ CHẠY ĐƯỢC
SELECT * FROM NHANVIEN;

-- Lệnh này sẽ BỊ LỖI (do không có quyền DELETE)
DELETE FROM NHANVIEN WHERE MANV = 'NV001';

REVERT; -- Trở lại quyền Admin


-- Sau khi ứng viên UV030 (Mai Văn Lộc) trúng tuyển
-- Bạn thực hiện chèn vào bảng Tuyển dụng để lưu vết
INSERT INTO TUYEN_DUNG_NHANVIEN (MAUV, MANV, GHI_CHU) 
VALUES ('UV030', 'NV141', N'Ứng viên xuất sắc, chuyển thành nhân viên chính thức');

--Lưu ý: mỗi khi thực hiện EXEC, 
--hệ thống không chỉ thay đổi dữ liệu ở một bảng mà còn kích hoạt các Trigger 
--để ghi Log và cập nhật các bảng thống kê liên quan, đảm bảo dữ liệu luôn chính xác và an toàn.


