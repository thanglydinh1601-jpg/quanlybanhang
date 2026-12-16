IF DB_ID('qlbanhang') IS NULL
BEGIN
    CREATE DATABASE qlbanhang;
END
GO

IF SUSER_ID('qlbanhang') IS NULL
BEGIN
    CREATE LOGIN qlbanhang WITH PASSWORD = '123456';
END
GO

USE qlbanhang;
GO

IF USER_ID('qlbanhang') IS NULL
BEGIN
    CREATE USER qlbanhang FOR LOGIN qlbanhang;
END
GO

ALTER ROLE db_owner ADD MEMBER qlbanhang;
GO

CREATE TABLE vai_tro (
    id INT IDENTITY(1,1) PRIMARY KEY,
    ma_vai_tro VARCHAR(50) NOT NULL UNIQUE,
    ten_vai_tro NVARCHAR(100) NOT NULL
);

CREATE TABLE nhan_vien (
    id INT IDENTITY(1,1) PRIMARY KEY,
    ma_nhan_vien VARCHAR(50) NOT NULL UNIQUE,
    ho_ten NVARCHAR(100) NOT NULL,
    gioi_tinh NVARCHAR(10),
    ngay_sinh DATE,
    so_dien_thoai VARCHAR(15),
    email VARCHAR(100),
    dia_chi NVARCHAR(MAX),
    tai_khoan VARCHAR(50) NOT NULL UNIQUE,
    mat_khau VARCHAR(255) NOT NULL,
    vai_tro_id INT FOREIGN KEY REFERENCES vai_tro(id),
    trang_thai TINYINT DEFAULT 1 CHECK (trang_thai IN (0, 1))
);

CREATE TABLE khach_hang (
    id INT IDENTITY(1,1) PRIMARY KEY,
    ma_khach_hang VARCHAR(50) NOT NULL UNIQUE,
    ho_ten NVARCHAR(100) NOT NULL,
    so_dien_thoai VARCHAR(15) NOT NULL,
    email VARCHAR(100),
    dia_chi NVARCHAR(MAX),
    diem_tich_luy INT DEFAULT 0 CHECK (diem_tich_luy >= 0),
    ngay_tao DATETIME DEFAULT GETDATE()
);

CREATE TABLE danh_muc (
    id INT IDENTITY(1,1) PRIMARY KEY,
    ma_danh_muc VARCHAR(50) NOT NULL UNIQUE,
    ten_danh_muc NVARCHAR(100) NOT NULL,
    mo_ta NVARCHAR(MAX)
);

CREATE TABLE nha_cung_cap (
    id INT IDENTITY(1,1) PRIMARY KEY,
    ma_ncc VARCHAR(50) NOT NULL UNIQUE,
    ten_ncc NVARCHAR(150) NOT NULL,
    so_dien_thoai VARCHAR(15),
    email VARCHAR(100),
    dia_chi NVARCHAR(MAX)
);

CREATE TABLE san_pham (
    id INT IDENTITY(1,1) PRIMARY KEY,
    ma_san_pham VARCHAR(50) NOT NULL UNIQUE,
    ten_san_pham NVARCHAR(150) NOT NULL,
    danh_muc_id INT FOREIGN KEY REFERENCES danh_muc(id),
    gia_nhap DECIMAL(18, 2) NOT NULL CHECK (gia_nhap >= 0),
    gia_ban DECIMAL(18, 2) NOT NULL CHECK (gia_ban >= 0),
    so_luong_ton INT DEFAULT 0 CHECK (so_luong_ton >= 0),
    don_vi_tinh NVARCHAR(20),
    hinh_anh VARCHAR(255),
    trang_thai TINYINT DEFAULT 1 CHECK (trang_thai IN (0, 1))
);

CREATE TABLE hoa_don (
    id INT IDENTITY(1,1) PRIMARY KEY,
    ma_hoa_don VARCHAR(50) NOT NULL UNIQUE,
    nhan_vien_id INT FOREIGN KEY REFERENCES nhan_vien(id),
    khach_hang_id INT FOREIGN KEY REFERENCES khach_hang(id),
    ngay_lap DATETIME DEFAULT GETDATE(),
    tong_tien DECIMAL(18, 2) NOT NULL CHECK (tong_tien >= 0),
    giam_gia DECIMAL(18, 2) DEFAULT 0 CHECK (giam_gia >= 0),
    thanh_toan DECIMAL(18, 2) NOT NULL CHECK (thanh_toan >= 0),
    ghi_chu NVARCHAR(MAX)
);

CREATE TABLE chi_tiet_hoa_don (
    id INT IDENTITY(1,1) PRIMARY KEY,
    hoa_don_id INT FOREIGN KEY REFERENCES hoa_don(id) ON DELETE CASCADE,
    san_pham_id INT FOREIGN KEY REFERENCES san_pham(id),
    so_luong INT NOT NULL CHECK (so_luong > 0),
    don_gia DECIMAL(18, 2) NOT NULL CHECK (don_gia >= 0),
    thanh_tien DECIMAL(18, 2) NOT NULL CHECK (thanh_tien >= 0)
);

CREATE TABLE phieu_nhap (
    id INT IDENTITY(1,1) PRIMARY KEY,
    ma_phieu_nhap VARCHAR(50) NOT NULL UNIQUE,
    nhan_vien_id INT FOREIGN KEY REFERENCES nhan_vien(id),
    nha_cung_cap_id INT FOREIGN KEY REFERENCES nha_cung_cap(id),
    ngay_nhap DATETIME DEFAULT GETDATE(),
    tong_tien DECIMAL(18, 2) NOT NULL CHECK (tong_tien >= 0)
);

CREATE TABLE chi_tiet_phieu_nhap (
    id INT IDENTITY(1,1) PRIMARY KEY,
    phieu_nhap_id INT FOREIGN KEY REFERENCES phieu_nhap(id) ON DELETE CASCADE,
    san_pham_id INT FOREIGN KEY REFERENCES san_pham(id),
    so_luong INT NOT NULL CHECK (so_luong > 0),
    gia_nhap DECIMAL(18, 2) NOT NULL CHECK (gia_nhap >= 0),
    thanh_tien DECIMAL(18, 2) NOT NULL CHECK (thanh_tien >= 0)
);
GO

INSERT INTO vai_tro(ma_vai_tro, ten_vai_tro) VALUES ('ADMIN', N'Quản trị viên');
INSERT INTO vai_tro(ma_vai_tro, ten_vai_tro) VALUES ('NHANVIEN', N'Nhân viên bán hàng');

INSERT INTO nhan_vien(ma_nhan_vien, ho_ten, gioi_tinh, tai_khoan, mat_khau, vai_tro_id, trang_thai)
VALUES ('NV001', N'Quản trị hệ thống', N'Nam', 'admin', '123456', (SELECT id FROM vai_tro WHERE ma_vai_tro = 'ADMIN'), 1);

INSERT INTO nhan_vien(ma_nhan_vien, ho_ten, gioi_tinh, ngay_sinh, so_dien_thoai, email, dia_chi, tai_khoan, mat_khau, vai_tro_id, trang_thai)
VALUES ('NV002', N'Trần Minh Hoàng', N'Nam', '2002-05-15', '0987654321', 'nv01@example.com', N'Hà Nội', 'nv01', '123456', (SELECT id FROM vai_tro WHERE ma_vai_tro = 'NHANVIEN'), 1);

INSERT INTO danh_muc(ma_danh_muc, ten_danh_muc, mo_ta) VALUES ('DM001', N'Đồ uống', N'Các loại nước giải khát');
INSERT INTO danh_muc(ma_danh_muc, ten_danh_muc, mo_ta) VALUES ('DM002', N'Bánh kẹo', N'Bánh và kẹo các loại');

INSERT INTO nha_cung_cap(ma_ncc, ten_ncc, so_dien_thoai, email, dia_chi)
VALUES ('NCC001', N'Công ty Phân phối Hà Nội', '0901234567', 'ncc@example.com', N'Hà Nội');
INSERT INTO nha_cung_cap(ma_ncc, ten_ncc, so_dien_thoai, email, dia_chi)
VALUES ('NCC002', N'Công ty TNHH Thực phẩm Minh Anh', '0909888777', 'minhanh@example.com', N'Cầu Giấy, Hà Nội');

INSERT INTO san_pham(ma_san_pham, ten_san_pham, danh_muc_id, gia_nhap, gia_ban, so_luong_ton, don_vi_tinh, trang_thai)
VALUES ('SP001', N'Nước suối', (SELECT id FROM danh_muc WHERE ma_danh_muc = 'DM001'), 4000, 6000, 100, N'Chai', 1);
INSERT INTO san_pham(ma_san_pham, ten_san_pham, danh_muc_id, gia_nhap, gia_ban, so_luong_ton, don_vi_tinh, trang_thai)
VALUES ('SP002', N'Bánh quy', (SELECT id FROM danh_muc WHERE ma_danh_muc = 'DM002'), 12000, 18000, 50, N'Gói', 1);
INSERT INTO san_pham(ma_san_pham, ten_san_pham, danh_muc_id, gia_nhap, gia_ban, so_luong_ton, don_vi_tinh, trang_thai)
VALUES ('SP003', N'Sting dâu', (SELECT id FROM danh_muc WHERE ma_danh_muc = 'DM001'), 8000, 12000, 120, N'Chai', 1);
INSERT INTO san_pham(ma_san_pham, ten_san_pham, danh_muc_id, gia_nhap, gia_ban, so_luong_ton, don_vi_tinh, trang_thai)
VALUES ('SP004', N'Kẹo mút', (SELECT id FROM danh_muc WHERE ma_danh_muc = 'DM002'), 15000, 22000, 80, N'Gói', 1);
INSERT INTO san_pham(ma_san_pham, ten_san_pham, danh_muc_id, gia_nhap, gia_ban, so_luong_ton, don_vi_tinh, trang_thai)
VALUES ('SP005', N'Trà xanh không độ', (SELECT id FROM danh_muc WHERE ma_danh_muc = 'DM001'), 7000, 10000, 90, N'Chai', 1);

INSERT INTO khach_hang(ma_khach_hang, ho_ten, so_dien_thoai, email, dia_chi, diem_tich_luy)
VALUES ('KH001', N'Nguyễn Văn A', '0912345678', 'nguyenvana@gmail.com', N'Hà Nội', 6);
INSERT INTO khach_hang(ma_khach_hang, ho_ten, so_dien_thoai, email, dia_chi, diem_tich_luy)
VALUES ('KH002', N'Nguyễn Văn B', '0385674546', 'nguyenvanb@gmail.com', N'Hà Đông, Hà Nội', 9);
INSERT INTO khach_hang(ma_khach_hang, ho_ten, so_dien_thoai, email, dia_chi, diem_tich_luy)
VALUES ('KH003', N'Nguyễn Văn C', '0912347891', 'nguyenvanc@gmail.com', N'Đống Đa, Hà Nội', 0);

INSERT INTO phieu_nhap(ma_phieu_nhap, nhan_vien_id, nha_cung_cap_id, tong_tien)
VALUES ('PN20261107083000',
        (SELECT id FROM nhan_vien WHERE ma_nhan_vien = 'NV001'),
        (SELECT id FROM nha_cung_cap WHERE ma_ncc = 'NCC001'),
        1200000);
INSERT INTO chi_tiet_phieu_nhap(phieu_nhap_id, san_pham_id, so_luong, gia_nhap, thanh_tien)
VALUES ((SELECT id FROM phieu_nhap WHERE ma_phieu_nhap = 'PN20261107083000'),
        (SELECT id FROM san_pham WHERE ma_san_pham = 'SP001'), 100, 4000, 400000);
INSERT INTO chi_tiet_phieu_nhap(phieu_nhap_id, san_pham_id, so_luong, gia_nhap, thanh_tien)
VALUES ((SELECT id FROM phieu_nhap WHERE ma_phieu_nhap = 'PN20261107083000'),
        (SELECT id FROM san_pham WHERE ma_san_pham = 'SP003'), 100, 8000, 800000);

INSERT INTO phieu_nhap(ma_phieu_nhap, nhan_vien_id, nha_cung_cap_id, tong_tien)
VALUES ('PN20261108080000',
        (SELECT id FROM nhan_vien WHERE ma_nhan_vien = 'NV001'),
        (SELECT id FROM nha_cung_cap WHERE ma_ncc = 'NCC002'),
        1350000);
INSERT INTO chi_tiet_phieu_nhap(phieu_nhap_id, san_pham_id, so_luong, gia_nhap, thanh_tien)
VALUES ((SELECT id FROM phieu_nhap WHERE ma_phieu_nhap = 'PN20261108080000'),
        (SELECT id FROM san_pham WHERE ma_san_pham = 'SP002'), 50, 12000, 600000);
INSERT INTO chi_tiet_phieu_nhap(phieu_nhap_id, san_pham_id, so_luong, gia_nhap, thanh_tien)
VALUES ((SELECT id FROM phieu_nhap WHERE ma_phieu_nhap = 'PN20261108080000'),
        (SELECT id FROM san_pham WHERE ma_san_pham = 'SP004'), 50, 15000, 750000);

INSERT INTO hoa_don(ma_hoa_don, nhan_vien_id, khach_hang_id, tong_tien, giam_gia, thanh_toan, ghi_chu)
VALUES ('HD20261108090000',
        (SELECT id FROM nhan_vien WHERE ma_nhan_vien = 'NV002'),
        (SELECT id FROM khach_hang WHERE ma_khach_hang = 'KH001'),
        66000, 6000, 60000, N'Khách quen giảm 6.000đ');
INSERT INTO chi_tiet_hoa_don(hoa_don_id, san_pham_id, so_luong, don_gia, thanh_tien)
VALUES ((SELECT id FROM hoa_don WHERE ma_hoa_don = 'HD20261108090000'),
        (SELECT id FROM san_pham WHERE ma_san_pham = 'SP001'), 5, 6000, 30000);
INSERT INTO chi_tiet_hoa_don(hoa_don_id, san_pham_id, so_luong, don_gia, thanh_tien)
VALUES ((SELECT id FROM hoa_don WHERE ma_hoa_don = 'HD20261108090000'),
        (SELECT id FROM san_pham WHERE ma_san_pham = 'SP002'), 2, 18000, 36000);

INSERT INTO hoa_don(ma_hoa_don, nhan_vien_id, khach_hang_id, tong_tien, giam_gia, thanh_toan, ghi_chu)
VALUES ('HD20261108103000',
        (SELECT id FROM nhan_vien WHERE ma_nhan_vien = 'NV001'),
        (SELECT id FROM khach_hang WHERE ma_khach_hang = 'KH002'),
        92000, 0, 92000, N'Thanh toán tiền mặt');
INSERT INTO chi_tiet_hoa_don(hoa_don_id, san_pham_id, so_luong, don_gia, thanh_tien)
VALUES ((SELECT id FROM hoa_don WHERE ma_hoa_don = 'HD20261108103000'),
        (SELECT id FROM san_pham WHERE ma_san_pham = 'SP003'), 4, 12000, 48000);
INSERT INTO chi_tiet_hoa_don(hoa_don_id, san_pham_id, so_luong, don_gia, thanh_tien)
VALUES ((SELECT id FROM hoa_don WHERE ma_hoa_don = 'HD20261108103000'),
        (SELECT id FROM san_pham WHERE ma_san_pham = 'SP004'), 2, 22000, 44000);
GO
