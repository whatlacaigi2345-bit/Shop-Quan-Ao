/* =====================================================================
   FILE 02: TAO BANG
   Noi dung: cot, kieu du lieu, NOT NULL, PRIMARY KEY, DEFAULT.
   FOREIGN KEY / UNIQUE / CHECK / INDEX nam o file 03.
   Yeu cau: da chay file 01.
   ===================================================================== */

USE ShopQuanAo;
GO

/* ---------------------------------------------------------------------
   NHOM TAI KHOAN
   --------------------------------------------------------------------- */

CREATE TABLE dbo.VaiTro (
    MaVaiTro        INT IDENTITY(1,1)   NOT NULL,
    TenVaiTro       NVARCHAR(50)        NOT NULL,
    MoTa            NVARCHAR(200)       NULL,
    CONSTRAINT PK_VaiTro PRIMARY KEY (MaVaiTro)
);
GO

CREATE TABLE dbo.TaiKhoan (
    MaTaiKhoan      INT IDENTITY(1,1)   NOT NULL,
    MaVaiTro        INT                 NOT NULL,
    HoTen           NVARCHAR(100)       NOT NULL,
    Email           NVARCHAR(150)       NOT NULL,
    MatKhauHash     NVARCHAR(255)       NOT NULL,   -- hash bcrypt do backend tao
    SoDienThoai     NVARCHAR(20)        NULL,
    GioiTinh        NVARCHAR(10)        NULL,       -- Nam / Nu / Khac
    NgaySinh        DATE                NULL,
    ChieuCao        DECIMAL(5,1)        NULL,       -- cm, phuc vu goi y size
    CanNang         DECIMAL(5,1)        NULL,       -- kg, phuc vu goi y size
    TrangThai       BIT                 NOT NULL CONSTRAINT DF_TaiKhoan_TrangThai DEFAULT (1), -- 1: hoat dong, 0: bi khoa
    NgayTao         DATETIME2(0)        NOT NULL CONSTRAINT DF_TaiKhoan_NgayTao DEFAULT (SYSDATETIME()),
    NgayCapNhat     DATETIME2(0)        NULL,
    CONSTRAINT PK_TaiKhoan PRIMARY KEY (MaTaiKhoan)
);
GO

CREATE TABLE dbo.DiaChi (
    MaDiaChi        INT IDENTITY(1,1)   NOT NULL,
    MaTaiKhoan      INT                 NOT NULL,
    TenNguoiNhan    NVARCHAR(100)       NOT NULL,
    SoDienThoai     NVARCHAR(20)        NOT NULL,
    TinhThanh       NVARCHAR(100)       NOT NULL,
    QuanHuyen       NVARCHAR(100)       NOT NULL,
    PhuongXa        NVARCHAR(100)       NOT NULL,
    DiaChiCuThe     NVARCHAR(255)       NOT NULL,
    MacDinh         BIT                 NOT NULL CONSTRAINT DF_DiaChi_MacDinh DEFAULT (0),
    NgayTao         DATETIME2(0)        NOT NULL CONSTRAINT DF_DiaChi_NgayTao DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_DiaChi PRIMARY KEY (MaDiaChi)
);
GO

/* ---------------------------------------------------------------------
   NHOM SAN PHAM
   --------------------------------------------------------------------- */

CREATE TABLE dbo.DanhMuc (
    MaDanhMuc       INT IDENTITY(1,1)   NOT NULL,
    MaDanhMucCha    INT                 NULL,       -- NULL = danh muc goc
    TenDanhMuc      NVARCHAR(100)       NOT NULL,
    MoTa            NVARCHAR(500)       NULL,
    TrangThai       BIT                 NOT NULL CONSTRAINT DF_DanhMuc_TrangThai DEFAULT (1),
    NgayTao         DATETIME2(0)        NOT NULL CONSTRAINT DF_DanhMuc_NgayTao DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_DanhMuc PRIMARY KEY (MaDanhMuc)
);
GO

CREATE TABLE dbo.SanPham (
    MaSanPham       INT IDENTITY(1,1)   NOT NULL,
    MaDanhMuc       INT                 NOT NULL,
    TenSanPham      NVARCHAR(200)       NOT NULL,
    MoTa            NVARCHAR(MAX)       NULL,
    ChatLieu        NVARCHAR(100)       NULL,
    GiaBan          DECIMAL(18,2)       NOT NULL,
    TrangThai       BIT                 NOT NULL CONSTRAINT DF_SanPham_TrangThai DEFAULT (1), -- 1: dang ban, 0: an
    NgayTao         DATETIME2(0)        NOT NULL CONSTRAINT DF_SanPham_NgayTao DEFAULT (SYSDATETIME()),
    NgayCapNhat     DATETIME2(0)        NULL,
    CONSTRAINT PK_SanPham PRIMARY KEY (MaSanPham)
);
GO

CREATE TABLE dbo.KichThuoc (
    MaKichThuoc     INT IDENTITY(1,1)   NOT NULL,
    TenKichThuoc    NVARCHAR(20)        NOT NULL,   -- S, M, L, XL, XXL, 29, 30...
    ThuTu           INT                 NOT NULL CONSTRAINT DF_KichThuoc_ThuTu DEFAULT (0),
    CONSTRAINT PK_KichThuoc PRIMARY KEY (MaKichThuoc)
);
GO

CREATE TABLE dbo.MauSac (
    MaMauSac        INT IDENTITY(1,1)   NOT NULL,
    TenMauSac       NVARCHAR(50)        NOT NULL,
    MaHex           CHAR(7)             NULL,       -- vi du #FFFFFF
    CONSTRAINT PK_MauSac PRIMARY KEY (MaMauSac)
);
GO

CREATE TABLE dbo.BienTheSanPham (
    MaBienThe       INT IDENTITY(1,1)   NOT NULL,
    MaSanPham       INT                 NOT NULL,
    MaKichThuoc     INT                 NOT NULL,
    MaMauSac        INT                 NOT NULL,
    MaSKU           NVARCHAR(50)        NOT NULL,
    SoLuongTon      INT                 NOT NULL CONSTRAINT DF_BienThe_SoLuongTon DEFAULT (0),
    TrangThai       BIT                 NOT NULL CONSTRAINT DF_BienThe_TrangThai DEFAULT (1),
    NgayTao         DATETIME2(0)        NOT NULL CONSTRAINT DF_BienThe_NgayTao DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_BienTheSanPham PRIMARY KEY (MaBienThe)
);
GO

CREATE TABLE dbo.HinhAnhSanPham (
    MaHinhAnh       INT IDENTITY(1,1)   NOT NULL,
    MaSanPham       INT                 NOT NULL,
    MaMauSac        INT                 NULL,       -- anh rieng cho 1 mau (neu co)
    DuongDan        NVARCHAR(500)       NOT NULL,
    LaAnhChinh      BIT                 NOT NULL CONSTRAINT DF_HinhAnh_LaAnhChinh DEFAULT (0),
    ThuTu           INT                 NOT NULL CONSTRAINT DF_HinhAnh_ThuTu DEFAULT (0),
    CONSTRAINT PK_HinhAnhSanPham PRIMARY KEY (MaHinhAnh)
);
GO

/* ---------------------------------------------------------------------
   NHOM GIOI THIEU KHUYEN MAI (tao truoc DonHang vi DonHang tham chieu)
   --------------------------------------------------------------------- */

CREATE TABLE dbo.MaGiamGia (
    MaGiamGia           INT IDENTITY(1,1)   NOT NULL,
    MaCode              NVARCHAR(50)        NOT NULL,   -- ma khach nhap, vi du GIAM10
    MoTa                NVARCHAR(300)       NULL,
    LoaiGiam            NVARCHAR(20)        NOT NULL,   -- PhanTram / SoTien
    GiaTriGiam          DECIMAL(18,2)       NOT NULL,
    GiaTriDonToiThieu   DECIMAL(18,2)       NOT NULL CONSTRAINT DF_MaGiamGia_DonToiThieu DEFAULT (0),
    SoTienGiamToiDa     DECIMAL(18,2)       NULL,       -- chi dung cho PhanTram
    NgayBatDau          DATETIME2(0)        NOT NULL,
    NgayKetThuc         DATETIME2(0)        NOT NULL,
    GioiHanSuDung       INT                 NULL,       -- NULL = khong gioi han
    GioiHanMoiTaiKhoan  INT                 NOT NULL CONSTRAINT DF_MaGiamGia_GioiHanTK DEFAULT (1),
    SoLuotDaDung        INT                 NOT NULL CONSTRAINT DF_MaGiamGia_DaDung DEFAULT (0),
    TrangThai           BIT                 NOT NULL CONSTRAINT DF_MaGiamGia_TrangThai DEFAULT (1),
    NgayTao             DATETIME2(0)        NOT NULL CONSTRAINT DF_MaGiamGia_NgayTao DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_MaGiamGia PRIMARY KEY (MaGiamGia)
);
GO

/* ---------------------------------------------------------------------
   NHOM GIO HANG
   --------------------------------------------------------------------- */

CREATE TABLE dbo.GioHang (
    MaGioHang       INT IDENTITY(1,1)   NOT NULL,
    MaTaiKhoan      INT                 NOT NULL,
    TrangThai       NVARCHAR(20)        NOT NULL CONSTRAINT DF_GioHang_TrangThai DEFAULT (N'HoatDong'), -- HoatDong / DaDatHang
    NgayTao         DATETIME2(0)        NOT NULL CONSTRAINT DF_GioHang_NgayTao DEFAULT (SYSDATETIME()),
    NgayCapNhat     DATETIME2(0)        NULL,
    CONSTRAINT PK_GioHang PRIMARY KEY (MaGioHang)
);
GO

CREATE TABLE dbo.ChiTietGioHang (
    MaChiTietGioHang    INT IDENTITY(1,1)   NOT NULL,
    MaGioHang           INT                 NOT NULL,
    MaBienThe           INT                 NOT NULL,
    SoLuong             INT                 NOT NULL,
    NgayThem            DATETIME2(0)        NOT NULL CONSTRAINT DF_ChiTietGioHang_NgayThem DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_ChiTietGioHang PRIMARY KEY (MaChiTietGioHang)
);
GO

/* ---------------------------------------------------------------------
   NHOM DON HANG
   --------------------------------------------------------------------- */

CREATE TABLE dbo.DonHang (
    MaDonHang           INT IDENTITY(1,1)   NOT NULL,
    SoDonHang           NVARCHAR(30)        NOT NULL,   -- ma hien thi cho khach, vi du DH20261202-0001
    MaTaiKhoan          INT                 NOT NULL,
    MaGiamGia           INT                 NULL,
    -- Thong tin nguoi nhan chup lai tai thoi diem dat hang
    TenNguoiNhan        NVARCHAR(100)       NOT NULL,
    SoDienThoaiNhan     NVARCHAR(20)        NOT NULL,
    DiaChiGiaoHang      NVARCHAR(500)       NOT NULL,
    -- Tien
    TongTienHang        DECIMAL(18,2)       NOT NULL,
    TienGiamGia         DECIMAL(18,2)       NOT NULL CONSTRAINT DF_DonHang_TienGiamGia DEFAULT (0),
    PhiVanChuyen        DECIMAL(18,2)       NOT NULL CONSTRAINT DF_DonHang_PhiVanChuyen DEFAULT (0),
    TongThanhToan       DECIMAL(18,2)       NOT NULL,
    -- Trang thai
    TrangThai           NVARCHAR(30)        NOT NULL CONSTRAINT DF_DonHang_TrangThai DEFAULT (N'ChoXacNhan'),
    GhiChu              NVARCHAR(500)       NULL,
    LyDoHuy             NVARCHAR(500)       NULL,
    NgayDat             DATETIME2(0)        NOT NULL CONSTRAINT DF_DonHang_NgayDat DEFAULT (SYSDATETIME()),
    NgayCapNhat         DATETIME2(0)        NULL,
    CONSTRAINT PK_DonHang PRIMARY KEY (MaDonHang)
);
GO

CREATE TABLE dbo.ChiTietDonHang (
    MaChiTietDonHang    INT IDENTITY(1,1)   NOT NULL,
    MaDonHang           INT                 NOT NULL,
    MaBienThe           INT                 NOT NULL,   -- de truy vet, thong tin mua da duoc chup ben duoi
    MaSanPham           INT                 NOT NULL,   -- de nguoi dung danh gia dung san pham
    -- Thong tin chup lai tai thoi diem mua
    TenSanPham          NVARCHAR(200)       NOT NULL,
    TenKichThuoc        NVARCHAR(20)        NOT NULL,
    TenMauSac           NVARCHAR(50)        NOT NULL,
    MaSKU               NVARCHAR(50)        NOT NULL,
    DonGia              DECIMAL(18,2)       NOT NULL,
    SoLuong             INT                 NOT NULL,
    ThanhTien           DECIMAL(18,2)       NOT NULL,
    CONSTRAINT PK_ChiTietDonHang PRIMARY KEY (MaChiTietDonHang)
);
GO

CREATE TABLE dbo.ThanhToan (
    MaThanhToan         INT IDENTITY(1,1)   NOT NULL,
    MaDonHang           INT                 NOT NULL,
    PhuongThuc          NVARCHAR(30)        NOT NULL,   -- COD / ChuyenKhoan / QRCode
    TrangThai           NVARCHAR(30)        NOT NULL CONSTRAINT DF_ThanhToan_TrangThai DEFAULT (N'ChuaThanhToan'),
    SoTien              DECIMAL(18,2)       NOT NULL,
    MaGiaoDich          NVARCHAR(100)       NULL,       -- ma tu ngan hang / cong thanh toan
    NoiDungChuyenKhoan  NVARCHAR(200)       NULL,       -- noi dung de doi soat
    DuLieuQR            NVARCHAR(MAX)       NULL,       -- chuoi payload QR do backend tao
    DuongDanQR          NVARCHAR(500)       NULL,       -- hoac URL anh QR
    HanThanhToan        DATETIME2(0)        NULL,
    NgayTao             DATETIME2(0)        NOT NULL CONSTRAINT DF_ThanhToan_NgayTao DEFAULT (SYSDATETIME()),
    NgayThanhToan       DATETIME2(0)        NULL,
    CONSTRAINT PK_ThanhToan PRIMARY KEY (MaThanhToan)
);
GO

CREATE TABLE dbo.LuotSuDungMaGiamGia (
    MaLuotSuDung        INT IDENTITY(1,1)   NOT NULL,
    MaGiamGia           INT                 NOT NULL,
    MaTaiKhoan          INT                 NOT NULL,
    MaDonHang           INT                 NOT NULL,
    NgaySuDung          DATETIME2(0)        NOT NULL CONSTRAINT DF_LuotSuDung_NgaySuDung DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_LuotSuDungMaGiamGia PRIMARY KEY (MaLuotSuDung)
);
GO

/* ---------------------------------------------------------------------
   NHOM KHO HANG
   --------------------------------------------------------------------- */

CREATE TABLE dbo.LichSuTonKho (
    MaLichSu            INT IDENTITY(1,1)   NOT NULL,
    MaBienThe           INT                 NOT NULL,
    LoaiBienDong        NVARCHAR(30)        NOT NULL,   -- NhapKho / BanHang / HuyDon / DieuChinh
    SoLuongThayDoi      INT                 NOT NULL,   -- am: giam, duong: tang
    SoLuongSau          INT                 NOT NULL,   -- ton kho sau khi thay doi
    MaDonHang           INT                 NULL,
    MaNguoiThucHien     INT                 NULL,       -- tai khoan admin/nhan vien
    GhiChu              NVARCHAR(300)       NULL,
    NgayTao             DATETIME2(0)        NOT NULL CONSTRAINT DF_LichSuTonKho_NgayTao DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_LichSuTonKho PRIMARY KEY (MaLichSu)
);
GO

/* ---------------------------------------------------------------------
   NHOM DANH GIA
   --------------------------------------------------------------------- */

CREATE TABLE dbo.DanhGia (
    MaDanhGia           INT IDENTITY(1,1)   NOT NULL,
    MaSanPham           INT                 NOT NULL,
    MaTaiKhoan          INT                 NOT NULL,
    MaChiTietDonHang    INT                 NULL,       -- danh gia gan voi lan mua that
    SoSao               TINYINT             NOT NULL,
    NoiDung             NVARCHAR(1000)      NULL,
    TrangThai           BIT                 NOT NULL CONSTRAINT DF_DanhGia_TrangThai DEFAULT (1), -- 1: hien thi, 0: admin an
    NgayTao             DATETIME2(0)        NOT NULL CONSTRAINT DF_DanhGia_NgayTao DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_DanhGia PRIMARY KEY (MaDanhGia)
);
GO

/* ---------------------------------------------------------------------
   NHOM GOI Y KICH THUOC
   --------------------------------------------------------------------- */

CREATE TABLE dbo.HuongDanKichThuoc (
    MaHuongDan          INT IDENTITY(1,1)   NOT NULL,
    MaDanhMuc           INT                 NOT NULL,   -- ap dung cho danh muc nao
    MaKichThuoc         INT                 NOT NULL,
    GioiTinh            NVARCHAR(10)        NULL,       -- Nam / Nu / NULL = chung
    ChieuCaoToiThieu    DECIMAL(5,1)        NOT NULL,
    ChieuCaoToiDa       DECIMAL(5,1)        NOT NULL,
    CanNangToiThieu     DECIMAL(5,1)        NOT NULL,
    CanNangToiDa        DECIMAL(5,1)        NOT NULL,
    VongNguc            DECIMAL(5,1)        NULL,       -- cm
    VongEo              DECIMAL(5,1)        NULL,       -- cm
    VongMong            DECIMAL(5,1)        NULL,       -- cm
    GhiChu              NVARCHAR(200)       NULL,
    CONSTRAINT PK_HuongDanKichThuoc PRIMARY KEY (MaHuongDan)
);
GO

PRINT N'Da tao xong 19 bang.';
GO

-- Kiem tra: phai tra ve 19 bang
SELECT COUNT(*) AS SoBang
FROM sys.tables
WHERE schema_id = SCHEMA_ID(N'dbo');

SELECT name AS TenBang FROM sys.tables ORDER BY name;
GO