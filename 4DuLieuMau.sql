
/* =====================================================================
   FILE 04: DU LIEU MAU CHO WEBSITE SHOPQUANAO
   Yeu cau: Da chay thanh cong FILE 01, 02, 03.

   Luu y:
   - Chi chay file nay 1 lan tren database moi.
   - Script su dung TRANSACTION de tranh chen du lieu nua chung.
   - Mat khau demo cua 4 tai khoan: Demo@123
   - Mat khau da duoc ma hoa bang BCrypt, khong luu dang van ban thuong.
   ===================================================================== */

USE ShopQuanAo;
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;
GO

-- Khong cho phep chen du lieu mau trung lap
IF EXISTS (SELECT 1 FROM dbo.VaiTro)
BEGIN
    ;THROW 51000,
        N'Du lieu mau da ton tai. Khong chay lai FILE 04 de tranh trung lap.',
        1;
END;
GO

BEGIN TRY
    BEGIN TRANSACTION;

    DECLARE @NgayHienTai DATETIME2(0) = SYSDATETIME();

    DECLARE
        @MaVaiTroAdmin INT,
        @MaVaiTroNhanVien INT,
        @MaVaiTroKhachHang INT,
        @MaTaiKhoanAdmin INT,
        @MaNhanVien INT,
        @MaKhach1 INT,
        @MaKhach2 INT,
        @MaDanhMucGoc INT,
        @MaCHAO10 INT,
        @MaGIAM50000 INT,
        @MaMember5 INT,
        @MaGioHang1 INT,
        @MaGioHang2 INT,
        @MaDonHang1 INT,
        @MaDonHang2 INT,
        @MaDonHang3 INT;

    /* ================================================================
       A. TAO VAI TRO
       ================================================================ */

    DECLARE @DSVaiTro TABLE (
        MaVaiTro INT,
        TenVaiTro NVARCHAR(50)
    );

    INSERT INTO dbo.VaiTro (TenVaiTro, MoTa)
    OUTPUT inserted.MaVaiTro, inserted.TenVaiTro
        INTO @DSVaiTro (MaVaiTro, TenVaiTro)
    VALUES
        (N'Admin', N'Quan tri toan bo he thong'),
        (N'NhanVien', N'Nhan vien quan ly cua hang'),
        (N'KhachHang', N'Khach hang mua sam');

    SELECT @MaVaiTroAdmin = MaVaiTro
    FROM @DSVaiTro WHERE TenVaiTro = N'Admin';

    SELECT @MaVaiTroNhanVien = MaVaiTro
    FROM @DSVaiTro WHERE TenVaiTro = N'NhanVien';

    SELECT @MaVaiTroKhachHang = MaVaiTro
    FROM @DSVaiTro WHERE TenVaiTro = N'KhachHang';


    /* ================================================================
       B. TAO TAI KHOAN MAU

       Mat khau demo: Demo@123
       Cac gia tri MatKhauHash la BCrypt cost 12.
       ================================================================ */

    INSERT INTO dbo.TaiKhoan (
        MaVaiTro,
        HoTen,
        Email,
        MatKhauHash,
        SoDienThoai,
        GioiTinh,
        NgaySinh,
        ChieuCao,
        CanNang
    )
    VALUES
    (
        @MaVaiTroAdmin,
        N'Nguyen Minh Quan Tri',
        N'admin@shopquanao.vn',
        N'$2b$12$TEJXGm2U5Bvr35fTxs1DwOy3SVwHXJp1W6BvS4lwaermBjFtBxBNm',
        N'0900000001',
        N'Nam',
        '19900101',
        170, 65
    ),
    (
        @MaVaiTroNhanVien,
        N'Tran Van Nhan Vien',
        N'nhanvien@shopquanao.vn',
        N'$2b$12$rK2omZyLtvSJvRgijnTXe.PyW9imTcWKdELpGQ2Ey3Lv5iGICMGhi',
        N'0900000002',
        N'Nam',
        '20000101',
        168, 60
    ),
    (
        @MaVaiTroKhachHang,
        N'Nguyen Van An',
        N'an@gmail.com',
        N'$2b$12$4Rrxy3M5/.qhj3DbhiMUPe5IzwWoAsfLtswrZ6upYAAIVAx3fo.4e',
        N'0912345678',
        N'Nam',
        '20020115',
        172, 65
    ),
    (
        @MaVaiTroKhachHang,
        N'Tran Thi Binh',
        N'binh@gmail.com',
        N'$2b$12$3lsq.LP7nAdZOmRMAM4WKu3Bwf4KtT9vonNg4Gj8pFD2Bj1y3uEEW',
        N'0987654321',
        N'Nu',
        '20030520',
        158, 48
    );

    SELECT @MaTaiKhoanAdmin = MaTaiKhoan
    FROM dbo.TaiKhoan WHERE Email = N'admin@shopquanao.vn';

    SELECT @MaNhanVien = MaTaiKhoan
    FROM dbo.TaiKhoan WHERE Email = N'nhanvien@shopquanao.vn';

    SELECT @MaKhach1 = MaTaiKhoan
    FROM dbo.TaiKhoan WHERE Email = N'an@gmail.com';

    SELECT @MaKhach2 = MaTaiKhoan
    FROM dbo.TaiKhoan WHERE Email = N'binh@gmail.com';


    /* ================================================================
       C. DIA CHI KHACH HANG
       ================================================================ */

    INSERT INTO dbo.DiaChi (
        MaTaiKhoan,
        TenNguoiNhan,
        SoDienThoai,
        TinhThanh,
        QuanHuyen,
        PhuongXa,
        DiaChiCuThe,
        MacDinh
    )
    VALUES
    (
        @MaKhach1,
        N'Nguyen Van An',
        N'0912345678',
        N'Ha Noi',
        N'Ba Dinh',
        N'Dien Bien',
        N'10 Nguyen Thai Hoc',
        1
    ),
    (
        @MaKhach2,
        N'Tran Thi Binh',
        N'0987654321',
        N'TP Ho Chi Minh',
        N'Quan 1',
        N'Ben Nghe',
        N'123 Nguyen Hue',
        1
    );


    /* ================================================================
       D. DANH MUC SAN PHAM

       1 danh muc goc:
       Thoi Trang

       6 danh muc con:
       Ao Nam, Ao Nu, Quan Nam, Quan Nu, Vay Dam, Phu Kien.
       ================================================================ */

    DECLARE @DanhMuc TABLE (
        MaDanhMuc INT,
        TenDanhMuc NVARCHAR(100)
    );

    INSERT INTO dbo.DanhMuc (
        MaDanhMucCha,
        TenDanhMuc,
        MoTa
    )
    OUTPUT inserted.MaDanhMuc, inserted.TenDanhMuc
        INTO @DanhMuc (MaDanhMuc, TenDanhMuc)
    VALUES (
        NULL,
        N'Thoi Trang',
        N'Danh muc goc cua cua hang'
    );

    SELECT @MaDanhMucGoc = MaDanhMuc
    FROM @DanhMuc;

    INSERT INTO dbo.DanhMuc (
        MaDanhMucCha,
        TenDanhMuc,
        MoTa
    )
    OUTPUT inserted.MaDanhMuc, inserted.TenDanhMuc
        INTO @DanhMuc (MaDanhMuc, TenDanhMuc)
    VALUES
    (@MaDanhMucGoc, N'Ao Nam', N'Cac loai ao danh cho nam'),
    (@MaDanhMucGoc, N'Ao Nu', N'Cac loai ao danh cho nu'),
    (@MaDanhMucGoc, N'Quan Nam', N'Cac loai quan danh cho nam'),
    (@MaDanhMucGoc, N'Quan Nu', N'Cac loai quan danh cho nu'),
    (@MaDanhMucGoc, N'Vay Dam', N'Vay va dam thoi trang'),
    (@MaDanhMucGoc, N'Phu Kien', N'Phu kien thoi trang');


    /* ================================================================
       E. SAN PHAM
       ================================================================ */

    DECLARE @SanPham TABLE (
        MaSanPham INT,
        TenSanPham NVARCHAR(200)
    );

    INSERT INTO dbo.SanPham (
        MaDanhMuc,
        TenSanPham,
        MoTa,
        ChatLieu,
        GiaBan
    )
    OUTPUT inserted.MaSanPham, inserted.TenSanPham
        INTO @SanPham (MaSanPham, TenSanPham)
    SELECT
        dm.MaDanhMuc,
        ds.TenSanPham,
        ds.MoTa,
        ds.ChatLieu,
        ds.GiaBan
    FROM (VALUES
        (N'Ao Nam', N'Áo thun basic nam',
            N'Ao thun nam co ban, de phoi do',
            N'Cotton', 199000.00),

        (N'Ao Nam', N'Áo polo nam',
            N'Ao polo nam phong cach thanh lich',
            N'Cotton', 279000.00),

        (N'Ao Nam', N'Áo sơ mi nam công sở',
            N'Ao so mi phu hop di hoc va di lam',
            N'Cotton', 329000.00),

        (N'Ao Nam', N'Áo hoodie nam',
            N'Ao hoodie phong cach tre trung',
            N'Ni bong', 459000.00),

        (N'Quan Nam', N'Quần jean nam slim fit',
            N'Quan jean nam dang slim fit',
            N'Denim', 399000.00),

        (N'Ao Nu', N'Áo thun nữ oversize',
            N'Ao thun nu form rong',
            N'Cotton', 189000.00),

        (N'Ao Nu', N'Áo sơ mi nữ',
            N'Ao so mi nu phong cach thanh lich',
            N'Lua', 299000.00),

        (N'Vay Dam', N'Váy chữ A nữ',
            N'Vay chu A phu hop di choi va du tiec',
            N'Voan', 549000.00),

        (N'Ao Nu', N'Áo cardigan nữ',
            N'Ao cardigan mac ngoai',
            N'Len', 359000.00),

        (N'Quan Nu', N'Quần jean nữ ống rộng',
            N'Quan jean nu dang ong rong',
            N'Denim', 429000.00),

        (N'Ao Nam', N'Áo hoodie unisex',
            N'Ao hoodie phu hop ca nam va nu',
            N'Ni bong', 499000.00),

        (N'Quan Nam', N'Quần short nam',
            N'Quan short nam mac hang ngay',
            N'Cotton', 229000.00),

        (N'Quan Nu', N'Chân váy nữ',
            N'Chan vay nu dang chu A',
            N'Kaki', 319000.00),

        (N'Phu Kien', N'Nón lưỡi trai',
            N'Non luoi trai thoi trang',
            N'Cotton', 159000.00),

        (N'Phu Kien', N'Thắt lưng da',
            N'That lung da phong cach hien dai',
            N'Da tong hop', 249000.00)
    ) AS ds (TenDanhMuc, TenSanPham, MoTa, ChatLieu, GiaBan)
    INNER JOIN @DanhMuc dm
        ON dm.TenDanhMuc = ds.TenDanhMuc;


    /* ================================================================
       F. KICH THUOC
       ================================================================ */

    DECLARE @KichThuoc TABLE (
        MaKichThuoc INT,
        TenKichThuoc NVARCHAR(20)
    );

    INSERT INTO dbo.KichThuoc (TenKichThuoc, ThuTu)
    OUTPUT inserted.MaKichThuoc, inserted.TenKichThuoc
        INTO @KichThuoc (MaKichThuoc, TenKichThuoc)
    VALUES
        (N'S', 1),
        (N'M', 2),
        (N'L', 3),
        (N'XL', 4),
        (N'XXL', 5),
        (N'26', 6),
        (N'27', 7),
        (N'28', 8),
        (N'29', 9),
        (N'30', 10),
        (N'31', 11),
        (N'32', 12),
        (N'Freesize', 13);


    /* ================================================================
       G. MAU SAC
       ================================================================ */

    DECLARE @MauSac TABLE (
        MaMauSac INT,
        TenMauSac NVARCHAR(50)
    );

    INSERT INTO dbo.MauSac (TenMauSac, MaHex)
    OUTPUT inserted.MaMauSac, inserted.TenMauSac
        INTO @MauSac (MaMauSac, TenMauSac)
    VALUES
        (N'Den', N'#000000'),
        (N'Trang', N'#FFFFFF'),
        (N'Xanh Navy', N'#1F3A5F'),
        (N'Be', N'#D8C3A5'),
        (N'Xam', N'#808080'),
        (N'Do', N'#D62828'),
        (N'Hong', N'#F4A7BB'),
        (N'Xanh Denim', N'#315C85'),
        (N'Nau', N'#6B4423');


    /* ================================================================
       H. BIEN THE SAN PHAM

       Moi bien the co:
       - San pham
       - Kich thuoc
       - Mau sac
       - SKU rieng
       - So luong ton kho rieng
       ================================================================ */

    DECLARE @BienThe TABLE (
        MaBienThe INT,
        MaSKU NVARCHAR(50),
        MaSanPham INT
    );

    INSERT INTO dbo.BienTheSanPham (
        MaSanPham,
        MaKichThuoc,
        MaMauSac,
        MaSKU,
        SoLuongTon
    )
    OUTPUT inserted.MaBienThe, inserted.MaSKU, inserted.MaSanPham
        INTO @BienThe (MaBienThe, MaSKU, MaSanPham)
    SELECT
        sp.MaSanPham,
        kt.MaKichThuoc,
        ms.MaMauSac,
        ds.MaSKU,
        ds.SoLuongTon
    FROM (VALUES
        -- Ao thun basic nam
        (N'Áo thun basic nam', N'S', N'Den', N'ATN001-DEN-S', 25),
        (N'Áo thun basic nam', N'M', N'Den', N'ATN001-DEN-M', 25),
        (N'Áo thun basic nam', N'M', N'Trang', N'ATN001-TRANG-M', 20),
        (N'Áo thun basic nam', N'L', N'Trang', N'ATN001-TRANG-L', 20),
        (N'Áo thun basic nam', N'XL', N'Den', N'ATN001-DEN-XL', 15),

        -- Ao polo nam
        (N'Áo polo nam', N'M', N'Xanh Navy', N'AOP001-NAVY-M', 20),
        (N'Áo polo nam', N'L', N'Xanh Navy', N'AOP001-NAVY-L', 20),
        (N'Áo polo nam', N'XL', N'Xanh Navy', N'AOP001-NAVY-XL', 15),
        (N'Áo polo nam', N'M', N'Trang', N'AOP001-TRANG-M', 20),

        -- Ao so mi nam
        (N'Áo sơ mi nam công sở', N'M', N'Trang', N'ASM001-TRANG-M', 20),
        (N'Áo sơ mi nam công sở', N'L', N'Trang', N'ASM001-TRANG-L', 20),
        (N'Áo sơ mi nam công sở', N'M', N'Xanh Navy', N'ASM001-NAVY-M', 15),
        (N'Áo sơ mi nam công sở', N'L', N'Xanh Navy', N'ASM001-NAVY-L', 15),
        (N'Áo sơ mi nam công sở', N'XL', N'Trang', N'ASM001-TRANG-XL', 12),

        -- Hoodie nam
        (N'Áo hoodie nam', N'M', N'Den', N'HDN001-DEN-M', 20),
        (N'Áo hoodie nam', N'L', N'Den', N'HDN001-DEN-L', 20),
        (N'Áo hoodie nam', N'XL', N'Den', N'HDN001-DEN-XL', 15),
        (N'Áo hoodie nam', N'M', N'Xam', N'HDN001-XAM-M', 15),
        (N'Áo hoodie nam', N'L', N'Xam', N'HDN001-XAM-L', 15),

        -- Quan jean nam
        (N'Quần jean nam slim fit', N'29', N'Xanh Denim', N'QJN001-XD-29', 20),
        (N'Quần jean nam slim fit', N'30', N'Xanh Denim', N'QJN001-XD-30', 25),
        (N'Quần jean nam slim fit', N'31', N'Xanh Denim', N'QJN001-XD-31', 20),
        (N'Quần jean nam slim fit', N'32', N'Xanh Denim', N'QJN001-XD-32', 15),

        -- Ao thun nu
        (N'Áo thun nữ oversize', N'S', N'Trang', N'ATU001-TRANG-S', 20),
        (N'Áo thun nữ oversize', N'M', N'Trang', N'ATU001-TRANG-M', 20),
        (N'Áo thun nữ oversize', N'L', N'Trang', N'ATU001-TRANG-L', 15),
        (N'Áo thun nữ oversize', N'S', N'Den', N'ATU001-DEN-S', 20),
        (N'Áo thun nữ oversize', N'M', N'Den', N'ATU001-DEN-M', 20),

        -- Ao so mi nu
        (N'Áo sơ mi nữ', N'S', N'Trang', N'ASU001-TRANG-S', 15),
        (N'Áo sơ mi nữ', N'M', N'Trang', N'ASU001-TRANG-M', 20),
        (N'Áo sơ mi nữ', N'L', N'Trang', N'ASU001-TRANG-L', 15),
        (N'Áo sơ mi nữ', N'S', N'Hong', N'ASU001-HONG-S', 15),
        (N'Áo sơ mi nữ', N'L', N'Hong', N'ASU001-HONG-L', 10),

        -- Vay chu A nu
        (N'Váy chữ A nữ', N'S', N'Den', N'VAY001-DEN-S', 15),
        (N'Váy chữ A nữ', N'M', N'Den', N'VAY001-DEN-M', 20),
        (N'Váy chữ A nữ', N'L', N'Den', N'VAY001-DEN-L', 15),
        (N'Váy chữ A nữ', N'S', N'Do', N'VAY001-DO-S', 10),
        (N'Váy chữ A nữ', N'M', N'Do', N'VAY001-DO-M', 10),

        -- Cardigan nu
        (N'Áo cardigan nữ', N'S', N'Be', N'CDN001-BE-S', 15),
        (N'Áo cardigan nữ', N'M', N'Be', N'CDN001-BE-M', 20),
        (N'Áo cardigan nữ', N'L', N'Be', N'CDN001-BE-L', 15),
        (N'Áo cardigan nữ', N'S', N'Xam', N'CDN001-XAM-S', 12),
        (N'Áo cardigan nữ', N'M', N'Xam', N'CDN001-XAM-M', 12),

        -- Quan jean nu
        (N'Quần jean nữ ống rộng', N'26', N'Xanh Denim', N'QJU001-XD-26', 15),
        (N'Quần jean nữ ống rộng', N'27', N'Xanh Denim', N'QJU001-XD-27', 20),
        (N'Quần jean nữ ống rộng', N'28', N'Xanh Denim', N'QJU001-XD-28', 20),
        (N'Quần jean nữ ống rộng', N'29', N'Xanh Denim', N'QJU001-XD-29', 15),

        -- Hoodie unisex
        (N'Áo hoodie unisex', N'M', N'Den', N'HDU001-DEN-M', 20),
        (N'Áo hoodie unisex', N'L', N'Den', N'HDU001-DEN-L', 20),
        (N'Áo hoodie unisex', N'XL', N'Den', N'HDU001-DEN-XL', 15),
        (N'Áo hoodie unisex', N'M', N'Xam', N'HDU001-XAM-M', 15),
        (N'Áo hoodie unisex', N'L', N'Xam', N'HDU001-XAM-L', 15),

        -- Quan short nam
        (N'Quần short nam', N'M', N'Den', N'QSN001-DEN-M', 20),
        (N'Quần short nam', N'L', N'Den', N'QSN001-DEN-L', 20),
        (N'Quần short nam', N'XL', N'Den', N'QSN001-DEN-XL', 15),
        (N'Quần short nam', N'M', N'Xanh Navy', N'QSN001-NAVY-M', 15),

        -- Chan vay nu
        (N'Chân váy nữ', N'S', N'Den', N'CVU001-DEN-S', 15),
        (N'Chân váy nữ', N'M', N'Den', N'CVU001-DEN-M', 20),
        (N'Chân váy nữ', N'L', N'Den', N'CVU001-DEN-L', 15),
        (N'Chân váy nữ', N'S', N'Be', N'CVU001-BE-S', 12),

        -- Non luoi trai
        (N'Nón lưỡi trai', N'Freesize', N'Den', N'NLT001-DEN-F', 25),
        (N'Nón lưỡi trai', N'Freesize', N'Trang', N'NLT001-TRANG-F', 20),

        -- That lung da
        (N'Thắt lưng da', N'Freesize', N'Den', N'TLD001-DEN-F', 20),
        (N'Thắt lưng da', N'Freesize', N'Nau', N'TLD001-NAU-F', 15)

    ) AS ds (TenSanPham, TenKichThuoc, TenMauSac, MaSKU, SoLuongTon)
    INNER JOIN @SanPham sp
        ON sp.TenSanPham = ds.TenSanPham
    INNER JOIN @KichThuoc kt
        ON kt.TenKichThuoc = ds.TenKichThuoc
    INNER JOIN @MauSac ms
        ON ms.TenMauSac = ds.TenMauSac;


    /* ================================================================
       I. HINH ANH SAN PHAM

       Su dung anh placeholder de kiem tra database.
       Sau nay thay bang URL anh that cua cua hang.
       ================================================================ */

    INSERT INTO dbo.HinhAnhSanPham (
        MaSanPham,
        MaMauSac,
        DuongDan,
        LaAnhChinh,
        ThuTu
    )
    SELECT
        sp.MaSanPham,
        NULL,
        ds.DuongDan,
        1,
        1
    FROM (VALUES
        (N'Áo thun basic nam', N'https://placehold.co/600x800?text=Ao+thun+basic+nam'),
        (N'Áo polo nam', N'https://placehold.co/600x800?text=Ao+polo+nam'),
        (N'Áo sơ mi nam công sở', N'https://placehold.co/600x800?text=So+mi+nam'),
        (N'Áo hoodie nam', N'https://placehold.co/600x800?text=Hoodie+nam'),
        (N'Quần jean nam slim fit', N'https://placehold.co/600x800?text=Jean+nam'),
        (N'Áo thun nữ oversize', N'https://placehold.co/600x800?text=Ao+thun+nu'),
        (N'Áo sơ mi nữ', N'https://placehold.co/600x800?text=So+mi+nu'),
        (N'Váy chữ A nữ', N'https://placehold.co/600x800?text=Vay+chu+A'),
        (N'Áo cardigan nữ', N'https://placehold.co/600x800?text=Cardigan+nu'),
        (N'Quần jean nữ ống rộng', N'https://placehold.co/600x800?text=Jean+nu'),
        (N'Áo hoodie unisex', N'https://placehold.co/600x800?text=Hoodie+unisex'),
        (N'Quần short nam', N'https://placehold.co/600x800?text=Short+nam'),
        (N'Chân váy nữ', N'https://placehold.co/600x800?text=Chan+vay'),
        (N'Nón lưỡi trai', N'https://placehold.co/600x800?text=Non+luoi+trai'),
        (N'Thắt lưng da', N'https://placehold.co/600x800?text=That+lung+da')
    ) AS ds (TenSanPham, DuongDan)
    INNER JOIN @SanPham sp
        ON sp.TenSanPham = ds.TenSanPham;


    /* ================================================================
       J. MA GIAM GIA
       ================================================================ */

    INSERT INTO dbo.MaGiamGia (
        MaCode,
        MoTa,
        LoaiGiam,
        GiaTriGiam,
        GiaTriDonToiThieu,
        SoTienGiamToiDa,
        NgayBatDau,
        NgayKetThuc,
        GioiHanSuDung,
        GioiHanMoiTaiKhoan
    )
    VALUES
    (
        N'CHAO10',
        N'Giam 10% cho don hang tu 300.000 dong',
        N'PhanTram',
        10,
        300000,
        100000,
        DATEADD(DAY, -1, @NgayHienTai),
        DATEADD(DAY, 90, @NgayHienTai),
        100,
        1
    ),
    (
        N'GIAM50000',
        N'Giam 50.000 dong cho don hang tu 400.000 dong',
        N'SoTien',
        50000,
        400000,
        NULL,
        DATEADD(DAY, -1, @NgayHienTai),
        DATEADD(DAY, 90, @NgayHienTai),
        50,
        1
    ),
    (
        N'THANHVIEN5',
        N'Giam 5% cho thanh vien',
        N'PhanTram',
        5,
        200000,
        50000,
        DATEADD(DAY, -1, @NgayHienTai),
        DATEADD(DAY, 90, @NgayHienTai),
        NULL,
        3
    );

    SELECT @MaCHAO10 = MaGiamGia
    FROM dbo.MaGiamGia WHERE MaCode = N'CHAO10';

    SELECT @MaGIAM50000 = MaGiamGia
    FROM dbo.MaGiamGia WHERE MaCode = N'GIAM50000';

    SELECT @MaMember5 = MaGiamGia
    FROM dbo.MaGiamGia WHERE MaCode = N'THANHVIEN5';


    /* ================================================================
       K. HUONG DAN KICH THUOC
       ================================================================ */

    INSERT INTO dbo.HuongDanKichThuoc (
        MaDanhMuc,
        MaKichThuoc,
        GioiTinh,
        ChieuCaoToiThieu,
        ChieuCaoToiDa,
        CanNangToiThieu,
        CanNangToiDa,
        GhiChu
    )
    SELECT
        dm.MaDanhMuc,
        kt.MaKichThuoc,
        ds.GioiTinh,
        ds.ChieuCaoMin,
        ds.ChieuCaoMax,
        ds.CanNangMin,
        ds.CanNangMax,
        ds.GhiChu
    FROM (VALUES
        (N'Ao Nam', N'S', N'Nam', 155.0, 165.0, 45.0, 55.0, N'Size S tham khao'),
        (N'Ao Nam', N'M', N'Nam', 160.0, 170.0, 50.0, 65.0, N'Size M tham khao'),
        (N'Ao Nam', N'L', N'Nam', 165.0, 178.0, 60.0, 75.0, N'Size L tham khao'),
        (N'Ao Nam', N'XL', N'Nam', 170.0, 185.0, 70.0, 85.0, N'Size XL tham khao'),

        (N'Ao Nu', N'S', N'Nu', 150.0, 158.0, 40.0, 48.0, N'Size S tham khao'),
        (N'Ao Nu', N'M', N'Nu', 155.0, 165.0, 45.0, 55.0, N'Size M tham khao'),
        (N'Ao Nu', N'L', N'Nu', 160.0, 170.0, 50.0, 62.0, N'Size L tham khao'),

        (N'Vay Dam', N'S', N'Nu', 150.0, 158.0, 40.0, 48.0, N'Size S tham khao'),
        (N'Vay Dam', N'M', N'Nu', 155.0, 165.0, 45.0, 55.0, N'Size M tham khao'),
        (N'Vay Dam', N'L', N'Nu', 160.0, 170.0, 50.0, 62.0, N'Size L tham khao'),

        (N'Quan Nam', N'29', N'Nam', 160.0, 170.0, 50.0, 65.0, N'Quan size 29'),
        (N'Quan Nam', N'30', N'Nam', 165.0, 175.0, 55.0, 70.0, N'Quan size 30'),
        (N'Quan Nam', N'31', N'Nam', 170.0, 180.0, 60.0, 75.0, N'Quan size 31'),
        (N'Quan Nam', N'32', N'Nam', 175.0, 185.0, 70.0, 85.0, N'Quan size 32'),

        (N'Quan Nu', N'26', N'Nu', 150.0, 158.0, 40.0, 48.0, N'Quan size 26'),
        (N'Quan Nu', N'27', N'Nu', 155.0, 163.0, 45.0, 53.0, N'Quan size 27'),
        (N'Quan Nu', N'28', N'Nu', 160.0, 168.0, 48.0, 58.0, N'Quan size 28'),
        (N'Quan Nu', N'29', N'Nu', 165.0, 175.0, 55.0, 65.0, N'Quan size 29'),

        (N'Phu Kien', N'Freesize', NULL, 140.0, 200.0, 35.0, 120.0, N'Kich thuoc tu do')
    ) AS ds (
        TenDanhMuc,
        TenKichThuoc,
        GioiTinh,
        ChieuCaoMin,
        ChieuCaoMax,
        CanNangMin,
        CanNangMax,
        GhiChu
    )
    INNER JOIN @DanhMuc dm
        ON dm.TenDanhMuc = ds.TenDanhMuc
    INNER JOIN @KichThuoc kt
        ON kt.TenKichThuoc = ds.TenKichThuoc;


    /* ================================================================
       L. GHI NHAN TON KHO BAN DAU
       ================================================================ */

    INSERT INTO dbo.LichSuTonKho (
        MaBienThe,
        LoaiBienDong,
        SoLuongThayDoi,
        SoLuongSau,
        MaDonHang,
        MaNguoiThucHien,
        GhiChu
    )
    SELECT
        bt.MaBienThe,
        N'NhapKho',
        btp.SoLuongTon,
        btp.SoLuongTon,
        NULL,
        @MaTaiKhoanAdmin,
        N'Ton kho ban dau khi tao du lieu mau'
    FROM @BienThe bt
    INNER JOIN dbo.BienTheSanPham btp
        ON btp.MaBienThe = bt.MaBienThe;


    /* ================================================================
       M. TAO DON HANG MAU

       Don 1: Hoan thanh, da thanh toan.
       Don 2: Dang giao hang, COD chua thanh toan.
       Don 3: Cho xac nhan, thanh toan QR chua thanh toan.
       ================================================================ */

    -- Don hang 1
    INSERT INTO dbo.DonHang (
        SoDonHang,
        MaTaiKhoan,
        MaGiamGia,
        TenNguoiNhan,
        SoDienThoaiNhan,
        DiaChiGiaoHang,
        TongTienHang,
        TienGiamGia,
        PhiVanChuyen,
        TongThanhToan,
        TrangThai,
        GhiChu
    )
    VALUES (
        N'DH-MAU-0001',
        @MaKhach1,
        @MaCHAO10,
        N'Nguyen Van An',
        N'0912345678',
        N'10 Nguyen Thai Hoc, Dien Bien, Ba Dinh, Ha Noi',
        797000,
        79700,
        30000,
        747300,
        N'HoanThanh',
        N'Don hang mau da hoan thanh'
    );

    SET @MaDonHang1 = CONVERT(INT, SCOPE_IDENTITY());


    -- Don hang 2
    INSERT INTO dbo.DonHang (
        SoDonHang,
        MaTaiKhoan,
        MaGiamGia,
        TenNguoiNhan,
        SoDienThoaiNhan,
        DiaChiGiaoHang,
        TongTienHang,
        TienGiamGia,
        PhiVanChuyen,
        TongThanhToan,
        TrangThai,
        GhiChu
    )
    VALUES (
        N'DH-MAU-0002',
        @MaKhach2,
        NULL,
        N'Tran Thi Binh',
        N'0987654321',
        N'123 Nguyen Hue, Ben Nghe, Quan 1, TP Ho Chi Minh',
        279000,
        0,
        30000,
        309000,
        N'DangGiaoHang',
        N'Don hang COD mau dang giao'
    );

    SET @MaDonHang2 = CONVERT(INT, SCOPE_IDENTITY());


    -- Don hang 3
    INSERT INTO dbo.DonHang (
        SoDonHang,
        MaTaiKhoan,
        MaGiamGia,
        TenNguoiNhan,
        SoDienThoaiNhan,
        DiaChiGiaoHang,
        TongTienHang,
        TienGiamGia,
        PhiVanChuyen,
        TongThanhToan,
        TrangThai,
        GhiChu
    )
    VALUES (
        N'DH-MAU-0003',
        @MaKhach2,
        @MaGIAM50000,
        N'Tran Thi Binh',
        N'0987654321',
        N'123 Nguyen Hue, Ben Nghe, Quan 1, TP Ho Chi Minh',
        549000,
        50000,
        25000,
        524000,
        N'ChoXacNhan',
        N'Don hang mau cho xac nhan'
    );

    SET @MaDonHang3 = CONVERT(INT, SCOPE_IDENTITY());


    /* ================================================================
       N. CHI TIET DON HANG

       Don 1:
       - 2 ao thun basic nam: 398.000
       - 1 quan jean nam: 399.000
       Tong: 797.000

       Don 2:
       - 1 ao polo nam: 279.000

       Don 3:
       - 1 vay chu A nu: 549.000
       ================================================================ */

    -- Chi tiet don hang 1
    INSERT INTO dbo.ChiTietDonHang (
        MaDonHang,
        MaBienThe,
        MaSanPham,
        TenSanPham,
        TenKichThuoc,
        TenMauSac,
        MaSKU,
        DonGia,
        SoLuong,
        ThanhTien
    )
    SELECT
        @MaDonHang1,
        bt.MaBienThe,
        sp.MaSanPham,
        sp.TenSanPham,
        kt.TenKichThuoc,
        ms.TenMauSac,
        bt.MaSKU,
        sp.GiaBan,
        ds.SoLuong,
        sp.GiaBan * ds.SoLuong
    FROM (VALUES
        (N'ATN001-DEN-M', 2),
        (N'QJN001-XD-30', 1)
    ) AS ds (MaSKU, SoLuong)
    INNER JOIN dbo.BienTheSanPham bt ON bt.MaSKU = ds.MaSKU
    INNER JOIN dbo.SanPham sp ON sp.MaSanPham = bt.MaSanPham
    INNER JOIN dbo.KichThuoc kt ON kt.MaKichThuoc = bt.MaKichThuoc
    INNER JOIN dbo.MauSac ms ON ms.MaMauSac = bt.MaMauSac;

    IF @@ROWCOUNT <> 2
        THROW 51001, N'Khong tao du chi tiet cho don hang 1.', 1;


    -- Chi tiet don hang 2
    INSERT INTO dbo.ChiTietDonHang (
        MaDonHang,
        MaBienThe,
        MaSanPham,
        TenSanPham,
        TenKichThuoc,
        TenMauSac,
        MaSKU,
        DonGia,
        SoLuong,
        ThanhTien
    )
    SELECT
        @MaDonHang2,
        bt.MaBienThe,
        sp.MaSanPham,
        sp.TenSanPham,
        kt.TenKichThuoc,
        ms.TenMauSac,
        bt.MaSKU,
        sp.GiaBan,
        ds.SoLuong,
        sp.GiaBan * ds.SoLuong
    FROM (VALUES
        (N'AOP001-NAVY-L', 1)
    ) AS ds (MaSKU, SoLuong)
    INNER JOIN dbo.BienTheSanPham bt ON bt.MaSKU = ds.MaSKU
    INNER JOIN dbo.SanPham sp ON sp.MaSanPham = bt.MaSanPham
    INNER JOIN dbo.KichThuoc kt ON kt.MaKichThuoc = bt.MaKichThuoc
    INNER JOIN dbo.MauSac ms ON ms.MaMauSac = bt.MaMauSac;

    IF @@ROWCOUNT <> 1
        THROW 51002, N'Khong tao du chi tiet cho don hang 2.', 1;


    -- Chi tiet don hang 3
    INSERT INTO dbo.ChiTietDonHang (
        MaDonHang,
        MaBienThe,
        MaSanPham,
        TenSanPham,
        TenKichThuoc,
        TenMauSac,
        MaSKU,
        DonGia,
        SoLuong,
        ThanhTien
    )
    SELECT
        @MaDonHang3,
        bt.MaBienThe,
        sp.MaSanPham,
        sp.TenSanPham,
        kt.TenKichThuoc,
        ms.TenMauSac,
        bt.MaSKU,
        sp.GiaBan,
        ds.SoLuong,
        sp.GiaBan * ds.SoLuong
    FROM (VALUES
        (N'VAY001-DEN-M', 1)
    ) AS ds (MaSKU, SoLuong)
    INNER JOIN dbo.BienTheSanPham bt ON bt.MaSKU = ds.MaSKU
    INNER JOIN dbo.SanPham sp ON sp.MaSanPham = bt.MaSanPham
    INNER JOIN dbo.KichThuoc kt ON kt.MaKichThuoc = bt.MaKichThuoc
    INNER JOIN dbo.MauSac ms ON ms.MaMauSac = bt.MaMauSac;

    IF @@ROWCOUNT <> 1
        THROW 51003, N'Khong tao du chi tiet cho don hang 3.', 1;


    /* ================================================================
       O. THANH TOAN
       ================================================================ */

    INSERT INTO dbo.ThanhToan (
        MaDonHang,
        PhuongThuc,
        TrangThai,
        SoTien,
        MaGiaoDich,
        NoiDungChuyenKhoan,
        HanThanhToan,
        NgayThanhToan
    )
    VALUES
    (
        @MaDonHang1,
        N'ChuyenKhoan',
        N'DaThanhToan',
        747300,
        N'DEMO-TX-0001',
        N'THANHTOAN DH-MAU-0001',
        NULL,
        @NgayHienTai
    ),
    (
        @MaDonHang2,
        N'COD',
        N'ChuaThanhToan',
        309000,
        NULL,
        NULL,
        NULL,
        NULL
    ),
    (
        @MaDonHang3,
        N'QRCode',
        N'ChuaThanhToan',
        524000,
        NULL,
        N'THANHTOAN DH-MAU-0003',
        DATEADD(HOUR, 24, @NgayHienTai),
        NULL
    );


    /* ================================================================
       P. LUU LUOT SU DUNG MA GIAM GIA
       ================================================================ */

    INSERT INTO dbo.LuotSuDungMaGiamGia (
        MaGiamGia,
        MaTaiKhoan,
        MaDonHang
    )
    VALUES
        (@MaCHAO10, @MaKhach1, @MaDonHang1),
        (@MaGIAM50000, @MaKhach2, @MaDonHang3);

    -- Cap nhat so luot da su dung
    UPDATE dbo.MaGiamGia
    SET SoLuotDaDung = SoLuotDaDung + 1
    WHERE MaGiamGia IN (@MaCHAO10, @MaGIAM50000);


    /* ================================================================
       Q. TRU TON KHO THEO CAC DON HANG MAU

       Ton kho ban dau da duoc ghi nhan o phan L.
       Bay gio tru so luong san pham da dat hang.
       ================================================================ */

    DECLARE @XuatKho TABLE (
        MaSKU NVARCHAR(50),
        SoLuong INT,
        MaDonHang INT
    );

    INSERT INTO @XuatKho (MaSKU, SoLuong, MaDonHang)
    VALUES
        (N'ATN001-DEN-M', 2, @MaDonHang1),
        (N'QJN001-XD-30', 1, @MaDonHang1),
        (N'AOP001-NAVY-L', 1, @MaDonHang2),
        (N'VAY001-DEN-M', 1, @MaDonHang3);

    -- Kiem tra ton kho truoc khi tru
    IF EXISTS (
        SELECT 1
        FROM @XuatKho x
        LEFT JOIN dbo.BienTheSanPham bt ON bt.MaSKU = x.MaSKU
        WHERE bt.MaBienThe IS NULL
           OR bt.SoLuongTon < x.SoLuong
    )
    BEGIN
        THROW 51004, N'San pham khong ton tai hoac ton kho khong du.', 1;
    END;

    -- Cap nhat ton kho
    UPDATE bt
    SET bt.SoLuongTon = bt.SoLuongTon - x.SoLuong
    FROM dbo.BienTheSanPham bt
    INNER JOIN @XuatKho x ON x.MaSKU = bt.MaSKU;

    -- Ghi lich su ban hang
    INSERT INTO dbo.LichSuTonKho (
        MaBienThe,
        LoaiBienDong,
        SoLuongThayDoi,
        SoLuongSau,
        MaDonHang,
        MaNguoiThucHien,
        GhiChu
    )
    SELECT
        bt.MaBienThe,
        N'BanHang',
        -x.SoLuong,
        bt.SoLuongTon,
        x.MaDonHang,
        @MaTaiKhoanAdmin,
        N'Tru ton kho theo don hang mau'
    FROM @XuatKho x
    INNER JOIN dbo.BienTheSanPham bt
        ON bt.MaSKU = x.MaSKU;


    /* ================================================================
       R. GIO HANG MAU
       ================================================================ */

    INSERT INTO dbo.GioHang (MaTaiKhoan, TrangThai)
    VALUES
        (@MaKhach1, N'HoatDong'),
        (@MaKhach2, N'HoatDong');

    SELECT @MaGioHang1 = MaGioHang
    FROM dbo.GioHang
    WHERE MaTaiKhoan = @MaKhach1
      AND TrangThai = N'HoatDong';

    SELECT @MaGioHang2 = MaGioHang
    FROM dbo.GioHang
    WHERE MaTaiKhoan = @MaKhach2
      AND TrangThai = N'HoatDong';

    INSERT INTO dbo.ChiTietGioHang (
        MaGioHang,
        MaBienThe,
        SoLuong
    )
    SELECT
        @MaGioHang1,
        MaBienThe,
        1
    FROM @BienThe
    WHERE MaSKU IN (N'ATN001-DEN-XL', N'AOP001-TRANG-M');

    INSERT INTO dbo.ChiTietGioHang (
        MaGioHang,
        MaBienThe,
        SoLuong
    )
    SELECT
        @MaGioHang2,
        MaBienThe,
        1
    FROM @BienThe
    WHERE MaSKU = N'CDN001-BE-M';


    /* ================================================================
       S. DANH GIA SAN PHAM
       Chi danh gia san pham da mua trong don hang mau.
       ================================================================ */

    INSERT INTO dbo.DanhGia (
        MaSanPham,
        MaTaiKhoan,
        MaChiTietDonHang,
        SoSao,
        NoiDung
    )
    SELECT
        ct.MaSanPham,
        @MaKhach1,
        ct.MaChiTietDonHang,
        5,
        N'San pham dep, chat lieu tot va dong goi can than.'
    FROM dbo.ChiTietDonHang ct
    INNER JOIN dbo.BienTheSanPham bt
        ON bt.MaBienThe = ct.MaBienThe
    WHERE ct.MaDonHang = @MaDonHang1
      AND bt.MaSKU = N'ATN001-DEN-M';

    INSERT INTO dbo.DanhGia (
        MaSanPham,
        MaTaiKhoan,
        MaChiTietDonHang,
        SoSao,
        NoiDung
    )
    SELECT
        ct.MaSanPham,
        @MaKhach1,
        ct.MaChiTietDonHang,
        4,
        N'Quan dep, mac vua van va thoai mai.'
    FROM dbo.ChiTietDonHang ct
    INNER JOIN dbo.BienTheSanPham bt
        ON bt.MaBienThe = ct.MaBienThe
    WHERE ct.MaDonHang = @MaDonHang1
      AND bt.MaSKU = N'QJN001-XD-30';


    /* ================================================================
       T. HOAN TAT
       ================================================================ */

    COMMIT TRANSACTION;

    PRINT N'===============================================';
    PRINT N'DA TAO DU LIEU MAU THANH CONG!';
    PRINT N'Database: ShopQuanAo';
    PRINT N'Mat khau demo: Demo@123';
    PRINT N'===============================================';

END TRY
BEGIN CATCH

    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    PRINT N'===============================================';
    PRINT N'LOI KHI TAO DU LIEU MAU!';
    PRINT ERROR_MESSAGE();
    PRINT N'Toan bo giao dich da duoc ROLLBACK.';
    PRINT N'===============================================';

    THROW;

END CATCH;
GO


/* ================================================================
   U. KIEM TRA KET QUA
   ================================================================ */

USE ShopQuanAo;
GO

SELECT
    (SELECT COUNT(*) FROM dbo.VaiTro) AS SoVaiTro,
    (SELECT COUNT(*) FROM dbo.TaiKhoan) AS SoTaiKhoan,
    (SELECT COUNT(*) FROM dbo.DanhMuc) AS SoDanhMuc,
    (SELECT COUNT(*) FROM dbo.SanPham) AS SoSanPham,
    (SELECT COUNT(*) FROM dbo.KichThuoc) AS SoKichThuoc,
    (SELECT COUNT(*) FROM dbo.MauSac) AS SoMauSac,
    (SELECT COUNT(*) FROM dbo.BienTheSanPham) AS SoBienThe,
    (SELECT COUNT(*) FROM dbo.HinhAnhSanPham) AS SoHinhAnh,
    (SELECT COUNT(*) FROM dbo.GioHang) AS SoGioHang,
    (SELECT COUNT(*) FROM dbo.DonHang) AS SoDonHang,
    (SELECT COUNT(*) FROM dbo.ThanhToan) AS SoThanhToan,
    (SELECT COUNT(*) FROM dbo.HuongDanKichThuoc) AS SoHuongDanSize,
    (SELECT COUNT(*) FROM dbo.DanhGia) AS SoDanhGia;
GO

-- Danh sach san pham va gia ban
SELECT
    sp.MaSanPham,
    sp.TenSanPham,
    dm.TenDanhMuc,
    sp.GiaBan,
    sp.TrangThai
FROM dbo.SanPham sp
INNER JOIN dbo.DanhMuc dm
    ON sp.MaDanhMuc = dm.MaDanhMuc
ORDER BY sp.MaSanPham;
GO

-- Danh sach bien the va ton kho
SELECT
    bt.MaSKU,
    sp.TenSanPham,
    kt.TenKichThuoc,
    ms.TenMauSac,
    bt.SoLuongTon
FROM dbo.BienTheSanPham bt
INNER JOIN dbo.SanPham sp ON bt.MaSanPham = sp.MaSanPham
INNER JOIN dbo.KichThuoc kt ON bt.MaKichThuoc = kt.MaKichThuoc
INNER JOIN dbo.MauSac ms ON bt.MaMauSac = ms.MaMauSac
ORDER BY sp.MaSanPham, bt.MaSKU;
GO

-- Danh sach don hang
SELECT
    dh.SoDonHang,
    tk.HoTen AS TenKhachHang,
    dh.TongTienHang,
    dh.TienGiamGia,
    dh.PhiVanChuyen,
    dh.TongThanhToan,
    dh.TrangThai,
    dh.NgayDat
FROM dbo.DonHang dh
INNER JOIN dbo.TaiKhoan tk
    ON dh.MaTaiKhoan = tk.MaTaiKhoan
ORDER BY dh.MaDonHang;
GO

-- Danh sach thanh toan
SELECT
    dh.SoDonHang,
    tt.PhuongThuc,
    tt.TrangThai AS TrangThaiThanhToan,
    tt.SoTien,
    tt.MaGiaoDich
FROM dbo.ThanhToan tt
INNER JOIN dbo.DonHang dh
    ON tt.MaDonHang = dh.MaDonHang;
GO

-- Kiem tra lich su ton kho
SELECT
    bt.MaSKU,
    ls.LoaiBienDong,
    ls.SoLuongThayDoi,
    ls.SoLuongSau,
    ls.NgayTao
FROM dbo.LichSuTonKho ls
INNER JOIN dbo.BienTheSanPham bt
    ON ls.MaBienThe = bt.MaBienThe
ORDER BY ls.MaLichSu;
GO

-- Tai khoan mau
SELECT
    tk.MaTaiKhoan,
    tk.HoTen,
    tk.Email,
    vt.TenVaiTro,
    tk.TrangThai
FROM dbo.TaiKhoan tk
INNER JOIN dbo.VaiTro vt
    ON tk.MaVaiTro = vt.MaVaiTro
ORDER BY tk.MaTaiKhoan;
GO

PRINT N'Hoan tat kiem tra du lieu mau.';
GO
