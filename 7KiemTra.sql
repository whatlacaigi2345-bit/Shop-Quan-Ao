
/* =====================================================================
   FILE 07: KIEM THU DATABASE
   Yeu cau: Da chay FILE 01 den FILE 06.
   Muc dich: Kiem tra cau truc va tinh toan ven du lieu.
   File nay khong tu y them / xoa du lieu.
   ===================================================================== */

USE ShopQuanAo;
GO

PRINT N'=============================================';
PRINT N'BAT DAU KIEM THU DATABASE SHOPQUANAO';
PRINT N'=============================================';
GO

/* =====================================================================
   1. KIEM TRA DATABASE
   ===================================================================== */

SELECT
    DB_NAME() AS TenDatabase,
    DATABASEPROPERTYEX(DB_NAME(), 'Collation') AS Collation,
    DATABASEPROPERTYEX(DB_NAME(), 'Status') AS TrangThai;
GO

/* =====================================================================
   2. KIEM TRA SO LUONG BANG
   ===================================================================== */

SELECT
    COUNT(*) AS SoBang,
    CASE
        WHEN COUNT(*) = 19 THEN N'DAT'
        ELSE N'KHONG DAT'
    END AS KetQua
FROM sys.tables
WHERE schema_id = SCHEMA_ID(N'dbo');
GO

SELECT
    name AS TenBang,
    create_date AS NgayTao
FROM sys.tables
WHERE schema_id = SCHEMA_ID(N'dbo')
ORDER BY name;
GO

/* =====================================================================
   3. KIEM TRA VIEWS
   ===================================================================== */

SELECT
    COUNT(*) AS SoViews,
    CASE
        WHEN COUNT(*) >= 9 THEN N'DAT'
        ELSE N'KHONG DAT'
    END AS KetQua
FROM sys.views
WHERE schema_id = SCHEMA_ID(N'dbo');
GO

SELECT name AS TenView
FROM sys.views
WHERE schema_id = SCHEMA_ID(N'dbo')
ORDER BY name;
GO

/* =====================================================================
   4. KIEM TRA STORED PROCEDURES
   ===================================================================== */

SELECT
    COUNT(*) AS SoStoredProcedures,
    CASE
        WHEN COUNT(*) >= 10 THEN N'DAT'
        ELSE N'KHONG DAT'
    END AS KetQua
FROM sys.procedures
WHERE schema_id = SCHEMA_ID(N'dbo')
  AND name LIKE N'sp[_]%';
GO

SELECT name AS TenStoredProcedure
FROM sys.procedures
WHERE schema_id = SCHEMA_ID(N'dbo')
  AND name LIKE N'sp[_]%'
ORDER BY name;
GO

/* =====================================================================
   5. KIEM TRA FOREIGN KEY
   ===================================================================== */

SELECT
    COUNT(*) AS SoKhoaNgoai
FROM sys.foreign_keys
WHERE is_disabled = 0;
GO

SELECT
    name AS TenKhoaNgoai,
    OBJECT_NAME(parent_object_id) AS BangNguon,
    OBJECT_NAME(referenced_object_id) AS BangDich,
    is_disabled AS DaVoHieuHoa
FROM sys.foreign_keys
ORDER BY BangNguon, TenKhoaNgoai;
GO

/* =====================================================================
   6. KIEM TRA UNIQUE, CHECK VA INDEX
   ===================================================================== */

SELECT
    (SELECT COUNT(*)
     FROM sys.key_constraints
     WHERE type = 'UQ') AS SoUnique,

    (SELECT COUNT(*)
     FROM sys.check_constraints
     WHERE is_disabled = 0) AS SoCheck,

    (SELECT COUNT(*)
     FROM sys.indexes
     WHERE name LIKE N'IX[_]%'
        OR name LIKE N'UX[_]%') AS SoIndexTuTao;
GO

/* =====================================================================
   7. KIEM TRA SO LUONG DU LIEU TUNG BANG
   ===================================================================== */

SELECT N'VaiTro' AS TenBang, COUNT(*) AS SoDong FROM dbo.VaiTro
UNION ALL
SELECT N'TaiKhoan', COUNT(*) FROM dbo.TaiKhoan
UNION ALL
SELECT N'DiaChi', COUNT(*) FROM dbo.DiaChi
UNION ALL
SELECT N'DanhMuc', COUNT(*) FROM dbo.DanhMuc
UNION ALL
SELECT N'SanPham', COUNT(*) FROM dbo.SanPham
UNION ALL
SELECT N'KichThuoc', COUNT(*) FROM dbo.KichThuoc
UNION ALL
SELECT N'MauSac', COUNT(*) FROM dbo.MauSac
UNION ALL
SELECT N'BienTheSanPham', COUNT(*) FROM dbo.BienTheSanPham
UNION ALL
SELECT N'HinhAnhSanPham', COUNT(*) FROM dbo.HinhAnhSanPham
UNION ALL
SELECT N'MaGiamGia', COUNT(*) FROM dbo.MaGiamGia
UNION ALL
SELECT N'GioHang', COUNT(*) FROM dbo.GioHang
UNION ALL
SELECT N'ChiTietGioHang', COUNT(*) FROM dbo.ChiTietGioHang
UNION ALL
SELECT N'DonHang', COUNT(*) FROM dbo.DonHang
UNION ALL
SELECT N'ChiTietDonHang', COUNT(*) FROM dbo.ChiTietDonHang
UNION ALL
SELECT N'ThanhToan', COUNT(*) FROM dbo.ThanhToan
UNION ALL
SELECT N'LuotSuDungMaGiamGia', COUNT(*) FROM dbo.LuotSuDungMaGiamGia
UNION ALL
SELECT N'LichSuTonKho', COUNT(*) FROM dbo.LichSuTonKho
UNION ALL
SELECT N'DanhGia', COUNT(*) FROM dbo.DanhGia
UNION ALL
SELECT N'HuongDanKichThuoc', COUNT(*) FROM dbo.HuongDanKichThuoc
ORDER BY TenBang;
GO

/* =====================================================================
   8. KIEM TRA TAI KHOAN
   ===================================================================== */

SELECT
    TK.MaTaiKhoan,
    TK.HoTen,
    TK.Email,
    VT.TenVaiTro,
    TK.TrangThai,
    TK.NgayTao
FROM dbo.TaiKhoan TK
INNER JOIN dbo.VaiTro VT
    ON TK.MaVaiTro = VT.MaVaiTro
ORDER BY TK.MaTaiKhoan;
GO

/* =====================================================================
   9. KIEM TRA SAN PHAM
   ===================================================================== */

SELECT *
FROM dbo.vw_DanhSachSanPham
ORDER BY MaSanPham;
GO

/* =====================================================================
   10. KIEM TRA DON HANG
   ===================================================================== */

SELECT *
FROM dbo.vw_TongQuanDonHang
ORDER BY NgayDat DESC;
GO

/* =====================================================================
   11. KIEM TRA TON KHO AM
   ===================================================================== */

SELECT *
FROM dbo.BienTheSanPham
WHERE SoLuongTon < 0;
GO

/* =====================================================================
   12. KIEM TRA DON HANG SAI TONG TIEN
   ===================================================================== */

SELECT
    MaDonHang,
    SoDonHang,
    TongTienHang,
    TienGiamGia,
    PhiVanChuyen,
    TongThanhToan,
    TongTienHang - TienGiamGia + PhiVanChuyen AS TongTienTinhLai
FROM dbo.DonHang
WHERE TongThanhToan <>
      TongTienHang - TienGiamGia + PhiVanChuyen;
GO

/* =====================================================================
   13. KIEM TRA CHI TIET DON HANG SAI THANH TIEN
   ===================================================================== */

SELECT *
FROM dbo.ChiTietDonHang
WHERE ThanhTien <> DonGia * SoLuong;
GO

/* =====================================================================
   14. KIEM TRA GIO HANG
   ===================================================================== */

SELECT *
FROM dbo.vw_GioHangChiTiet
ORDER BY MaGioHang;
GO

/* =====================================================================
   15. KIEM TRA MA GIAM GIA
   ===================================================================== */

SELECT
    MaCode,
    LoaiGiam,
    GiaTriGiam,
    NgayBatDau,
    NgayKetThuc,
    GioiHanSuDung,
    SoLuotDaDung,
    TrangThai
FROM dbo.MaGiamGia
ORDER BY MaGiamGia;
GO

/* =====================================================================
   16. KIEM TRA DANH GIA
   ===================================================================== */

SELECT *
FROM dbo.vw_ThongKeDanhGia
ORDER BY MaSanPham;
GO

/* =====================================================================
   17. KIEM TRA CAC KHOA NGOAI CO BAN
   ===================================================================== */

-- San pham khong co danh muc hop le
SELECT SP.*
FROM dbo.SanPham SP
LEFT JOIN dbo.DanhMuc DM
    ON SP.MaDanhMuc = DM.MaDanhMuc
WHERE DM.MaDanhMuc IS NULL;

-- Bien the khong co san pham hop le
SELECT BT.*
FROM dbo.BienTheSanPham BT
LEFT JOIN dbo.SanPham SP
    ON BT.MaSanPham = SP.MaSanPham
WHERE SP.MaSanPham IS NULL;

-- Don hang khong co tai khoan hop le
SELECT DH.*
FROM dbo.DonHang DH
LEFT JOIN dbo.TaiKhoan TK
    ON DH.MaTaiKhoan = TK.MaTaiKhoan
WHERE TK.MaTaiKhoan IS NULL;
GO

/* =====================================================================
   18. KIEM TRA TRANG THAI DON HANG
   ===================================================================== */

SELECT
    TrangThai,
    COUNT(*) AS SoDonHang,
    SUM(TongThanhToan) AS TongDoanhThuDonHang
FROM dbo.DonHang
GROUP BY TrangThai
ORDER BY TrangThai;
GO

/* =====================================================================
   19. KIEM TRA CHUONG TRINH CO THE GOI STORED PROCEDURE
   ===================================================================== */

SELECT
    OBJECT_ID(N'dbo.sp_TimKiemSanPham', N'P') AS TimKiemSanPham,
    OBJECT_ID(N'dbo.sp_LayChiTietSanPham', N'P') AS ChiTietSanPham,
    OBJECT_ID(N'dbo.sp_ThemVaoGioHang', N'P') AS ThemVaoGioHang,
    OBJECT_ID(N'dbo.sp_CapNhatGioHang', N'P') AS CapNhatGioHang,
    OBJECT_ID(N'dbo.sp_XoaKhoiGioHang', N'P') AS XoaKhoiGioHang,
    OBJECT_ID(N'dbo.sp_LayGioHang', N'P') AS LayGioHang,
    OBJECT_ID(N'dbo.sp_TaoDonHang', N'P') AS TaoDonHang,
    OBJECT_ID(N'dbo.sp_LayDonHangKhachHang', N'P') AS LayDonHang,
    OBJECT_ID(N'dbo.sp_LayChiTietDonHang', N'P') AS ChiTietDonHang,
    OBJECT_ID(N'dbo.sp_CapNhatTrangThaiDonHang', N'P') AS CapNhatTrangThai;
GO

/* =====================================================================
   20. KET THUC
   ===================================================================== */

PRINT N'=============================================';
PRINT N'HOAN THANH KIEM TRA DATABASE SHOPQUANAO';
PRINT N'=============================================';
GO
