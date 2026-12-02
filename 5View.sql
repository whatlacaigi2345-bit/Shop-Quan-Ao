
/* =====================================================================
   FILE 05: TAO VIEWS
   Yeu cau: Da chay FILE 01, 02, 03.
   Nen chay sau FILE 04 de co du lieu mau.
   ===================================================================== */

USE ShopQuanAo;
GO

/* ---------------------------------------------------------------------
   1. DANH SACH SAN PHAM
   --------------------------------------------------------------------- */

CREATE OR ALTER VIEW dbo.vw_DanhSachSanPham
AS
SELECT
    SP.MaSanPham,
    SP.TenSanPham,
    SP.MoTa,
    SP.ChatLieu,
    SP.GiaBan,
    SP.MaDanhMuc,
    DM.TenDanhMuc,
    SP.TrangThai,
    SP.NgayTao,
    HA.DuongDan AS AnhChinh,
    ISNULL(TK.TongTonKho, 0) AS TongTonKho,
    ISNULL(DG.SoLuotDanhGia, 0) AS SoLuotDanhGia,
    ISNULL(DG.DiemTrungBinh, 0) AS DiemTrungBinh
FROM dbo.SanPham SP
INNER JOIN dbo.DanhMuc DM
    ON SP.MaDanhMuc = DM.MaDanhMuc
LEFT JOIN dbo.HinhAnhSanPham HA
    ON SP.MaSanPham = HA.MaSanPham
    AND HA.LaAnhChinh = 1
LEFT JOIN (
    SELECT
        MaSanPham,
        SUM(SoLuongTon) AS TongTonKho
    FROM dbo.BienTheSanPham
    WHERE TrangThai = 1
    GROUP BY MaSanPham
) TK ON SP.MaSanPham = TK.MaSanPham
LEFT JOIN (
    SELECT
        MaSanPham,
        COUNT(*) AS SoLuotDanhGia,
        CAST(AVG(CAST(SoSao AS DECIMAL(5,2))) AS DECIMAL(4,2))
            AS DiemTrungBinh
    FROM dbo.DanhGia
    WHERE TrangThai = 1
    GROUP BY MaSanPham
) DG ON SP.MaSanPham = DG.MaSanPham;
GO

/* ---------------------------------------------------------------------
   2. CHI TIET SAN PHAM VA BIEN THE
   --------------------------------------------------------------------- */

CREATE OR ALTER VIEW dbo.vw_ChiTietSanPham
AS
SELECT
    SP.MaSanPham,
    SP.TenSanPham,
    SP.MoTa,
    SP.ChatLieu,
    SP.GiaBan,
    SP.TrangThai AS TrangThaiSanPham,
    DM.MaDanhMuc,
    DM.TenDanhMuc,
    BT.MaBienThe,
    BT.MaSKU,
    KT.MaKichThuoc,
    KT.TenKichThuoc,
    MS.MaMauSac,
    MS.TenMauSac,
    MS.MaHex,
    BT.SoLuongTon,
    BT.TrangThai AS TrangThaiBienThe
FROM dbo.SanPham SP
INNER JOIN dbo.DanhMuc DM
    ON SP.MaDanhMuc = DM.MaDanhMuc
INNER JOIN dbo.BienTheSanPham BT
    ON SP.MaSanPham = BT.MaSanPham
INNER JOIN dbo.KichThuoc KT
    ON BT.MaKichThuoc = KT.MaKichThuoc
INNER JOIN dbo.MauSac MS
    ON BT.MaMauSac = MS.MaMauSac;
GO

/* ---------------------------------------------------------------------
   3. HINH ANH SAN PHAM
   --------------------------------------------------------------------- */

CREATE OR ALTER VIEW dbo.vw_HinhAnhSanPham
AS
SELECT
    HA.MaHinhAnh,
    HA.MaSanPham,
    SP.TenSanPham,
    HA.MaMauSac,
    MS.TenMauSac,
    HA.DuongDan,
    HA.LaAnhChinh,
    HA.ThuTu
FROM dbo.HinhAnhSanPham HA
INNER JOIN dbo.SanPham SP
    ON HA.MaSanPham = SP.MaSanPham
LEFT JOIN dbo.MauSac MS
    ON HA.MaMauSac = MS.MaMauSac;
GO

/* ---------------------------------------------------------------------
   4. GIO HANG CHI TIET
   --------------------------------------------------------------------- */

CREATE OR ALTER VIEW dbo.vw_GioHangChiTiet
AS
SELECT
    GH.MaGioHang,
    GH.MaTaiKhoan,
    TK.HoTen,
    CT.MaChiTietGioHang,
    CT.MaBienThe,
    SP.MaSanPham,
    SP.TenSanPham,
    SP.GiaBan,
    KT.TenKichThuoc,
    MS.TenMauSac,
    BT.MaSKU,
    BT.SoLuongTon,
    CT.SoLuong,
    SP.GiaBan * CT.SoLuong AS ThanhTien,
    CT.NgayThem
FROM dbo.GioHang GH
INNER JOIN dbo.TaiKhoan TK
    ON GH.MaTaiKhoan = TK.MaTaiKhoan
INNER JOIN dbo.ChiTietGioHang CT
    ON GH.MaGioHang = CT.MaGioHang
INNER JOIN dbo.BienTheSanPham BT
    ON CT.MaBienThe = BT.MaBienThe
INNER JOIN dbo.SanPham SP
    ON BT.MaSanPham = SP.MaSanPham
INNER JOIN dbo.KichThuoc KT
    ON BT.MaKichThuoc = KT.MaKichThuoc
INNER JOIN dbo.MauSac MS
    ON BT.MaMauSac = MS.MaMauSac
WHERE GH.TrangThai = N'HoatDong';
GO

/* ---------------------------------------------------------------------
   5. TONG QUAN DON HANG
   --------------------------------------------------------------------- */

CREATE OR ALTER VIEW dbo.vw_TongQuanDonHang
AS
SELECT
    DH.MaDonHang,
    DH.SoDonHang,
    DH.MaTaiKhoan,
    TK.HoTen AS TenKhachHang,
    TK.Email,
    DH.TenNguoiNhan,
    DH.SoDienThoaiNhan,
    DH.DiaChiGiaoHang,
    DH.TongTienHang,
    DH.TienGiamGia,
    DH.PhiVanChuyen,
    DH.TongThanhToan,
    DH.TrangThai,
    DH.NgayDat,
    TT.PhuongThuc,
    TT.TrangThai AS TrangThaiThanhToan,
    TT.NgayThanhToan
FROM dbo.DonHang DH
INNER JOIN dbo.TaiKhoan TK
    ON DH.MaTaiKhoan = TK.MaTaiKhoan
LEFT JOIN dbo.ThanhToan TT
    ON DH.MaDonHang = TT.MaDonHang;
GO

/* ---------------------------------------------------------------------
   6. CHI TIET DON HANG
   --------------------------------------------------------------------- */

CREATE OR ALTER VIEW dbo.vw_ChiTietDonHang
AS
SELECT
    CT.MaChiTietDonHang,
    CT.MaDonHang,
    DH.SoDonHang,
    DH.MaTaiKhoan,
    CT.MaSanPham,
    CT.MaBienThe,
    CT.TenSanPham,
    CT.TenKichThuoc,
    CT.TenMauSac,
    CT.MaSKU,
    CT.DonGia,
    CT.SoLuong,
    CT.ThanhTien
FROM dbo.ChiTietDonHang CT
INNER JOIN dbo.DonHang DH
    ON CT.MaDonHang = DH.MaDonHang;
GO

/* ---------------------------------------------------------------------
   7. LICH SU MUA HANG CUA KHACH
   --------------------------------------------------------------------- */

CREATE OR ALTER VIEW dbo.vw_LichSuMuaHang
AS
SELECT
    DH.MaTaiKhoan,
    DH.MaDonHang,
    DH.SoDonHang,
    DH.NgayDat,
    DH.TrangThai,
    DH.TongThanhToan,
    COUNT(CT.MaChiTietDonHang) AS SoLoaiSanPham,
    ISNULL(SUM(CT.SoLuong), 0) AS TongSoLuong
FROM dbo.DonHang DH
LEFT JOIN dbo.ChiTietDonHang CT
    ON DH.MaDonHang = CT.MaDonHang
GROUP BY
    DH.MaTaiKhoan,
    DH.MaDonHang,
    DH.SoDonHang,
    DH.NgayDat,
    DH.TrangThai,
    DH.TongThanhToan;
GO

/* ---------------------------------------------------------------------
   8. THONG KE TON KHO
   --------------------------------------------------------------------- */

CREATE OR ALTER VIEW dbo.vw_ThongKeTonKho
AS
SELECT
    SP.MaSanPham,
    SP.TenSanPham,
    BT.MaBienThe,
    BT.MaSKU,
    KT.TenKichThuoc,
    MS.TenMauSac,
    BT.SoLuongTon,
    BT.TrangThai
FROM dbo.BienTheSanPham BT
INNER JOIN dbo.SanPham SP
    ON BT.MaSanPham = SP.MaSanPham
INNER JOIN dbo.KichThuoc KT
    ON BT.MaKichThuoc = KT.MaKichThuoc
INNER JOIN dbo.MauSac MS
    ON BT.MaMauSac = MS.MaMauSac;
GO

/* ---------------------------------------------------------------------
   9. THONG KE DANH GIA
   --------------------------------------------------------------------- */

CREATE OR ALTER VIEW dbo.vw_ThongKeDanhGia
AS
SELECT
    SP.MaSanPham,
    SP.TenSanPham,
    COUNT(DG.MaDanhGia) AS SoLuotDanhGia,
    CAST(AVG(CAST(DG.SoSao AS DECIMAL(5,2)))
        AS DECIMAL(4,2)) AS DiemTrungBinh,
    SUM(CASE WHEN DG.SoSao = 5 THEN 1 ELSE 0 END) AS NamSao,
    SUM(CASE WHEN DG.SoSao = 4 THEN 1 ELSE 0 END) AS BonSao,
    SUM(CASE WHEN DG.SoSao = 3 THEN 1 ELSE 0 END) AS BaSao,
    SUM(CASE WHEN DG.SoSao = 2 THEN 1 ELSE 0 END) AS HaiSao,
    SUM(CASE WHEN DG.SoSao = 1 THEN 1 ELSE 0 END) AS MotSao
FROM dbo.SanPham SP
LEFT JOIN dbo.DanhGia DG
    ON SP.MaSanPham = DG.MaSanPham
    AND DG.TrangThai = 1
GROUP BY SP.MaSanPham, SP.TenSanPham;
GO

PRINT N'Da tao xong 9 Views.';
GO

/* KIEM TRA */

SELECT name AS TenView
FROM sys.views
WHERE schema_id = SCHEMA_ID(N'dbo')
ORDER BY name;
GO
