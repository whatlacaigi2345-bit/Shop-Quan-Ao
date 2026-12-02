
/* =====================================================================
   FILE 06: STORED PROCEDURES
   Yeu cau: Da chay FILE 01, 02, 03, 05.
   Du lieu mau FILE 04 duoc khuyen nghi.
   ===================================================================== */

USE ShopQuanAo;
GO

/* =====================================================================
   NHOM 1: SAN PHAM
   ===================================================================== */

/* 1. TIM KIEM VA LOC SAN PHAM */

CREATE OR ALTER PROCEDURE dbo.sp_TimKiemSanPham
    @TuKhoa NVARCHAR(200) = NULL,
    @MaDanhMuc INT = NULL,
    @GiaTu DECIMAL(18,2) = NULL,
    @GiaDen DECIMAL(18,2) = NULL,
    @ChiConHang BIT = NULL,
    @Trang INT = 1,
    @SoDong INT = 12
AS
BEGIN
    SET NOCOUNT ON;

    IF @Trang < 1 OR @SoDong < 1 OR @SoDong > 100
        THROW 50001, N'Trang hoac so dong khong hop le.', 1;

    IF @GiaTu IS NOT NULL AND @GiaTu < 0
        THROW 50002, N'Gia tu khong hop le.', 1;

    IF @GiaDen IS NOT NULL AND @GiaDen < 0
        THROW 50003, N'Gia den khong hop le.', 1;

    IF @GiaTu IS NOT NULL AND @GiaDen IS NOT NULL
       AND @GiaTu > @GiaDen
        THROW 50004, N'Khoang gia khong hop le.', 1;

    SELECT
        SP.*,
        DM.TenDanhMuc,
        HA.DuongDan AS AnhChinh,
        ISNULL(TK.TongTonKho, 0) AS TongTonKho
    FROM dbo.SanPham SP
    INNER JOIN dbo.DanhMuc DM
        ON SP.MaDanhMuc = DM.MaDanhMuc
    LEFT JOIN dbo.HinhAnhSanPham HA
        ON SP.MaSanPham = HA.MaSanPham
        AND HA.LaAnhChinh = 1
    LEFT JOIN (
        SELECT MaSanPham, SUM(SoLuongTon) AS TongTonKho
        FROM dbo.BienTheSanPham
        WHERE TrangThai = 1
        GROUP BY MaSanPham
    ) TK ON SP.MaSanPham = TK.MaSanPham
    WHERE
        SP.TrangThai = 1
        AND DM.TrangThai = 1
        AND (@TuKhoa IS NULL OR SP.TenSanPham LIKE N'%' + @TuKhoa + N'%')
        AND (@MaDanhMuc IS NULL OR SP.MaDanhMuc = @MaDanhMuc)
        AND (@GiaTu IS NULL OR SP.GiaBan >= @GiaTu)
        AND (@GiaDen IS NULL OR SP.GiaBan <= @GiaDen)
        AND (
            @ChiConHang IS NULL
            OR @ChiConHang = 0
            OR ISNULL(TK.TongTonKho, 0) > 0
        )
    ORDER BY SP.NgayTao DESC
    OFFSET (@Trang - 1) * @SoDong ROWS
    FETCH NEXT @SoDong ROWS ONLY;
END;
GO

/* 2. LAY CHI TIET SAN PHAM */

CREATE OR ALTER PROCEDURE dbo.sp_LayChiTietSanPham
    @MaSanPham INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT *
    FROM dbo.vw_DanhSachSanPham
    WHERE MaSanPham = @MaSanPham
      AND TrangThai = 1;

    SELECT *
    FROM dbo.vw_ChiTietSanPham
    WHERE MaSanPham = @MaSanPham
      AND TrangThaiSanPham = 1
      AND TrangThaiBienThe = 1;

    SELECT *
    FROM dbo.vw_HinhAnhSanPham
    WHERE MaSanPham = @MaSanPham
    ORDER BY ThuTu;
END;
GO

/* =====================================================================
   NHOM 2: GIO HANG
   ===================================================================== */

/* 3. THEM SAN PHAM VAO GIO */

CREATE OR ALTER PROCEDURE dbo.sp_ThemVaoGioHang
    @MaTaiKhoan INT,
    @MaBienThe INT,
    @SoLuong INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @SoLuong <= 0
        THROW 50010, N'So luong phai lon hon 0.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF NOT EXISTS (
            SELECT 1 FROM dbo.TaiKhoan
            WHERE MaTaiKhoan = @MaTaiKhoan
              AND TrangThai = 1
        )
            THROW 50011, N'Tai khoan khong ton tai hoac da bi khoa.', 1;

        DECLARE @TonKho INT;

        SELECT @TonKho = SoLuongTon
        FROM dbo.BienTheSanPham WITH (UPDLOCK, HOLDLOCK)
        WHERE MaBienThe = @MaBienThe
          AND TrangThai = 1;

        IF @TonKho IS NULL
            THROW 50012, N'Bien the khong ton tai hoac da an.', 1;

        IF NOT EXISTS (
            SELECT 1
            FROM dbo.BienTheSanPham BT
            INNER JOIN dbo.SanPham SP
                ON BT.MaSanPham = SP.MaSanPham
            WHERE BT.MaBienThe = @MaBienThe
              AND SP.TrangThai = 1
        )
            THROW 50013, N'San pham khong dang ban.', 1;

        DECLARE @MaGioHang INT;

        SELECT @MaGioHang = MaGioHang
        FROM dbo.GioHang WITH (UPDLOCK, HOLDLOCK)
        WHERE MaTaiKhoan = @MaTaiKhoan
          AND TrangThai = N'HoatDong';

        IF @MaGioHang IS NULL
        BEGIN
            INSERT INTO dbo.GioHang (MaTaiKhoan)
            VALUES (@MaTaiKhoan);

            SET @MaGioHang = SCOPE_IDENTITY();
        END;

        DECLARE @SoLuongHienTai INT = 0;

        SELECT @SoLuongHienTai = SoLuong
        FROM dbo.ChiTietGioHang WITH (UPDLOCK, HOLDLOCK)
        WHERE MaGioHang = @MaGioHang
          AND MaBienThe = @MaBienThe;

        IF @SoLuongHienTai + @SoLuong > @TonKho
            THROW 50014, N'So luong vuot qua ton kho.', 1;

        IF @SoLuongHienTai > 0
        BEGIN
            UPDATE dbo.ChiTietGioHang
            SET SoLuong = SoLuong + @SoLuong
            WHERE MaGioHang = @MaGioHang
              AND MaBienThe = @MaBienThe;
        END
        ELSE
        BEGIN
            INSERT INTO dbo.ChiTietGioHang
                (MaGioHang, MaBienThe, SoLuong)
            VALUES
                (@MaGioHang, @MaBienThe, @SoLuong);
        END;

        UPDATE dbo.GioHang
        SET NgayCapNhat = SYSDATETIME()
        WHERE MaGioHang = @MaGioHang;

        COMMIT TRANSACTION;

        SELECT N'Them vao gio hang thanh cong.' AS ThongBao,
               @MaGioHang AS MaGioHang;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO

/* 4. CAP NHAT SO LUONG GIO HANG */

CREATE OR ALTER PROCEDURE dbo.sp_CapNhatGioHang
    @MaTaiKhoan INT,
    @MaChiTietGioHang INT,
    @SoLuong INT
AS
BEGIN
    SET NOCOUNT ON;

    IF @SoLuong <= 0
        THROW 50015, N'So luong phai lon hon 0.', 1;

    UPDATE CT
    SET SoLuong = @SoLuong
    FROM dbo.ChiTietGioHang CT
    INNER JOIN dbo.GioHang GH
        ON CT.MaGioHang = GH.MaGioHang
    INNER JOIN dbo.BienTheSanPham BT
        ON CT.MaBienThe = BT.MaBienThe
    WHERE CT.MaChiTietGioHang = @MaChiTietGioHang
      AND GH.MaTaiKhoan = @MaTaiKhoan
      AND GH.TrangThai = N'HoatDong'
      AND BT.TrangThai = 1
      AND @SoLuong <= BT.SoLuongTon;

    IF @@ROWCOUNT = 0
        THROW 50016, N'Khong cap nhat duoc. Hay kiem tra gio hang va ton kho.', 1;

    SELECT N'Cap nhat gio hang thanh cong.' AS ThongBao;
END;
GO

/* 5. XOA SAN PHAM KHOI GIO */

CREATE OR ALTER PROCEDURE dbo.sp_XoaKhoiGioHang
    @MaTaiKhoan INT,
    @MaChiTietGioHang INT
AS
BEGIN
    SET NOCOUNT ON;

    DELETE CT
    FROM dbo.ChiTietGioHang CT
    INNER JOIN dbo.GioHang GH
        ON CT.MaGioHang = GH.MaGioHang
    WHERE CT.MaChiTietGioHang = @MaChiTietGioHang
      AND GH.MaTaiKhoan = @MaTaiKhoan
      AND GH.TrangThai = N'HoatDong';

    IF @@ROWCOUNT = 0
        THROW 50017, N'Khong tim thay san pham trong gio hang.', 1;

    SELECT N'Da xoa san pham khoi gio hang.' AS ThongBao;
END;
GO

/* 6. XEM GIO HANG */

CREATE OR ALTER PROCEDURE dbo.sp_LayGioHang
    @MaTaiKhoan INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        GH.MaGioHang,
        GH.MaTaiKhoan,
        CT.MaChiTietGioHang,
        CT.MaBienThe,
        SP.MaSanPham,
        SP.TenSanPham,
        SP.GiaBan,
        KT.TenKichThuoc,
        MS.TenMauSac,
        HA.DuongDan AS AnhChinh,
        CT.SoLuong,
        BT.SoLuongTon,
        SP.GiaBan * CT.SoLuong AS ThanhTien
    FROM dbo.GioHang GH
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
    LEFT JOIN dbo.HinhAnhSanPham HA
        ON SP.MaSanPham = HA.MaSanPham
        AND HA.LaAnhChinh = 1
    WHERE GH.MaTaiKhoan = @MaTaiKhoan
      AND GH.TrangThai = N'HoatDong';
END;
GO

/* =====================================================================
   NHOM 3: DON HANG
   ===================================================================== */

/* 7. TAO DON HANG
   Backend truyen thong tin nguoi nhan va phuong thuc thanh toan.
   Gia ban va thong tin san pham duoc lay truc tiep tu database.
*/

CREATE OR ALTER PROCEDURE dbo.sp_TaoDonHang
    @MaTaiKhoan INT,
    @TenNguoiNhan NVARCHAR(100),
    @SoDienThoaiNhan NVARCHAR(20),
    @DiaChiGiaoHang NVARCHAR(500),
    @MaGiamGia NVARCHAR(50) = NULL,
    @PhuongThuc NVARCHAR(30) = N'COD',
    @PhiVanChuyen DECIMAL(18,2) = 0,
    @GhiChu NVARCHAR(500) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @PhuongThuc NOT IN (N'COD', N'ChuyenKhoan', N'QRCode')
        THROW 50020, N'Phuong thuc thanh toan khong hop le.', 1;

    IF @PhiVanChuyen < 0
        THROW 50021, N'Phi van chuyen khong hop le.', 1;

    IF NULLIF(LTRIM(RTRIM(@TenNguoiNhan)), N'') IS NULL
       OR NULLIF(LTRIM(RTRIM(@SoDienThoaiNhan)), N'') IS NULL
       OR NULLIF(LTRIM(RTRIM(@DiaChiGiaoHang)), N'') IS NULL
        THROW 50022, N'Thong tin nguoi nhan khong du.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF NOT EXISTS (
            SELECT 1 FROM dbo.TaiKhoan
            WHERE MaTaiKhoan = @MaTaiKhoan
              AND TrangThai = 1
        )
            THROW 50023, N'Tai khoan khong hop le.', 1;

        DECLARE @MaGioHang INT;

        SELECT @MaGioHang = MaGioHang
        FROM dbo.GioHang WITH (UPDLOCK, HOLDLOCK)
        WHERE MaTaiKhoan = @MaTaiKhoan
          AND TrangThai = N'HoatDong';

        IF @MaGioHang IS NULL
            THROW 50024, N'Gio hang trong.', 1;

        IF NOT EXISTS (
            SELECT 1 FROM dbo.ChiTietGioHang
            WHERE MaGioHang = @MaGioHang
        )
            THROW 50025, N'Gio hang trong.', 1;

        -- Kiem tra ton kho va trang thai san pham
        IF EXISTS (
            SELECT 1
            FROM dbo.ChiTietGioHang CT
            INNER JOIN dbo.BienTheSanPham BT WITH (UPDLOCK, HOLDLOCK)
                ON CT.MaBienThe = BT.MaBienThe
            INNER JOIN dbo.SanPham SP
                ON BT.MaSanPham = SP.MaSanPham
            WHERE CT.MaGioHang = @MaGioHang
              AND (
                  BT.TrangThai = 0
                  OR SP.TrangThai = 0
                  OR BT.SoLuongTon < CT.SoLuong
              )
        )
            THROW 50026, N'San pham khong du ton kho hoac da ngung ban.', 1;

        DECLARE @TongTienHang DECIMAL(18,2);
        DECLARE @TienGiamGia DECIMAL(18,2) = 0;
        DECLARE @TongThanhToan DECIMAL(18,2);
        DECLARE @MaGiamGiaID INT = NULL;
        DECLARE @LoaiGiam NVARCHAR(20);
        DECLARE @GiaTriGiam DECIMAL(18,2);
        DECLARE @GiamToiDa DECIMAL(18,2);
        DECLARE @DonToiThieu DECIMAL(18,2);
        DECLARE @GioiHanSuDung INT;
        DECLARE @GioiHanMoiTaiKhoan INT;
        DECLARE @SoLuotDaDung INT;
        DECLARE @SoLuotTaiKhoan INT;
        DECLARE @NgayBatDau DATETIME2(0);
        DECLARE @NgayKetThuc DATETIME2(0);

        SELECT @TongTienHang = SUM(SP.GiaBan * CT.SoLuong)
        FROM dbo.ChiTietGioHang CT
        INNER JOIN dbo.BienTheSanPham BT
            ON CT.MaBienThe = BT.MaBienThe
        INNER JOIN dbo.SanPham SP
            ON BT.MaSanPham = SP.MaSanPham
        WHERE CT.MaGioHang = @MaGioHang;

        -- Kiem tra ma giam gia neu khach co nhap
        IF NULLIF(LTRIM(RTRIM(@MaGiamGia)), N'') IS NOT NULL
        BEGIN
            SELECT
                @MaGiamGiaID = MaGiamGia,
                @LoaiGiam = LoaiGiam,
                @GiaTriGiam = GiaTriGiam,
                @GiamToiDa = SoTienGiamToiDa,
                @DonToiThieu = GiaTriDonToiThieu,
                @GioiHanSuDung = GioiHanSuDung,
                @GioiHanMoiTaiKhoan = GioiHanMoiTaiKhoan,
                @SoLuotDaDung = SoLuotDaDung,
                @NgayBatDau = NgayBatDau,
                @NgayKetThuc = NgayKetThuc
            FROM dbo.MaGiamGia WITH (UPDLOCK, HOLDLOCK)
            WHERE MaCode = @MaGiamGia
              AND TrangThai = 1;

            IF @MaGiamGiaID IS NULL
                THROW 50027, N'Ma giam gia khong ton tai hoac da khoa.', 1;

            IF SYSDATETIME() < @NgayBatDau
               OR SYSDATETIME() > @NgayKetThuc
                THROW 50028, N'Ma giam gia chua den han hoac da het han.', 1;

            IF @TongTienHang < @DonToiThieu
                THROW 50029, N'Don hang chua dat gia tri toi thieu.', 1;

            IF @GioiHanSuDung IS NOT NULL
               AND @SoLuotDaDung >= @GioiHanSuDung
                THROW 50030, N'Ma giam gia da het luot su dung.', 1;

            SELECT @SoLuotTaiKhoan = COUNT(*)
            FROM dbo.LuotSuDungMaGiamGia
            WHERE MaGiamGia = @MaGiamGiaID
              AND MaTaiKhoan = @MaTaiKhoan;

            IF @SoLuotTaiKhoan >= @GioiHanMoiTaiKhoan
                THROW 50031, N'Tai khoan da su dung het luot ma giam gia.', 1;

            IF @LoaiGiam = N'PhanTram'
            BEGIN
                SET @TienGiamGia = @TongTienHang * @GiaTriGiam / 100;

                IF @GiamToiDa IS NOT NULL
                   AND @TienGiamGia > @GiamToiDa
                    SET @TienGiamGia = @GiamToiDa;
            END
            ELSE
            BEGIN
                SET @TienGiamGia = @GiaTriGiam;
            END;

            IF @TienGiamGia > @TongTienHang
                SET @TienGiamGia = @TongTienHang;
        END;

        SET @TongThanhToan =
            @TongTienHang - @TienGiamGia + @PhiVanChuyen;

        DECLARE @SoDonHang NVARCHAR(30);

        SET @SoDonHang =
            N'DH' +
            CONVERT(CHAR(8), GETDATE(), 112) +
            REPLACE(CONVERT(CHAR(8), GETDATE(), 108), ':', '') +
            RIGHT('000' + CAST(@MaTaiKhoan AS VARCHAR(10)), 3);

        -- Tao don hang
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
            @SoDonHang,
            @MaTaiKhoan,
            @MaGiamGiaID,
            @TenNguoiNhan,
            @SoDienThoaiNhan,
            @DiaChiGiaoHang,
            @TongTienHang,
            @TienGiamGia,
            @PhiVanChuyen,
            @TongThanhToan,
            N'ChoXacNhan',
            @GhiChu
        );

        DECLARE @MaDonHang INT = SCOPE_IDENTITY();

        -- Luu thong tin san pham tai thoi diem mua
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
            @MaDonHang,
            BT.MaBienThe,
            SP.MaSanPham,
            SP.TenSanPham,
            KT.TenKichThuoc,
            MS.TenMauSac,
            BT.MaSKU,
            SP.GiaBan,
            CT.SoLuong,
            SP.GiaBan * CT.SoLuong
        FROM dbo.ChiTietGioHang CT
        INNER JOIN dbo.BienTheSanPham BT
            ON CT.MaBienThe = BT.MaBienThe
        INNER JOIN dbo.SanPham SP
            ON BT.MaSanPham = SP.MaSanPham
        INNER JOIN dbo.KichThuoc KT
            ON BT.MaKichThuoc = KT.MaKichThuoc
        INNER JOIN dbo.MauSac MS
            ON BT.MaMauSac = MS.MaMauSac
        WHERE CT.MaGioHang = @MaGioHang;

        -- Tru ton kho va ghi lich su
        UPDATE BT
        SET BT.SoLuongTon = BT.SoLuongTon - CT.SoLuong
        FROM dbo.BienTheSanPham BT
        INNER JOIN dbo.ChiTietGioHang CT
            ON BT.MaBienThe = CT.MaBienThe
        WHERE CT.MaGioHang = @MaGioHang;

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
            BT.MaBienThe,
            N'BanHang',
            -CT.SoLuong,
            BT.SoLuongTon,
            @MaDonHang,
            @MaTaiKhoan,
            N'Tru ton kho khi tao don hang'
        FROM dbo.ChiTietGioHang CT
        INNER JOIN dbo.BienTheSanPham BT
            ON CT.MaBienThe = BT.MaBienThe
        WHERE CT.MaGioHang = @MaGioHang;

        -- Ghi nhan su dung ma giam gia
        IF @MaGiamGiaID IS NOT NULL
        BEGIN
            INSERT INTO dbo.LuotSuDungMaGiamGia (
                MaGiamGia,
                MaTaiKhoan,
                MaDonHang
            )
            VALUES (
                @MaGiamGiaID,
                @MaTaiKhoan,
                @MaDonHang
            );

            UPDATE dbo.MaGiamGia
            SET SoLuotDaDung = SoLuotDaDung + 1
            WHERE MaGiamGia = @MaGiamGiaID;
        END;

        -- Tao ban ghi thanh toan
        INSERT INTO dbo.ThanhToan (
            MaDonHang,
            PhuongThuc,
            TrangThai,
            SoTien
        )
        VALUES (
            @MaDonHang,
            @PhuongThuc,
            CASE WHEN @PhuongThuc = N'COD'
                 THEN N'ChuaThanhToan'
                 ELSE N'ChuaThanhToan' END,
            @TongThanhToan
        );

        -- Dong gio hang cu va tao gio hang moi
        UPDATE dbo.GioHang
        SET TrangThai = N'DaDatHang',
            NgayCapNhat = SYSDATETIME()
        WHERE MaGioHang = @MaGioHang;

        INSERT INTO dbo.GioHang (MaTaiKhoan)
        VALUES (@MaTaiKhoan);

        COMMIT TRANSACTION;

        SELECT
            @MaDonHang AS MaDonHang,
            @SoDonHang AS SoDonHang,
            @TongTienHang AS TongTienHang,
            @TienGiamGia AS TienGiamGia,
            @PhiVanChuyen AS PhiVanChuyen,
            @TongThanhToan AS TongThanhToan,
            N'Tao don hang thanh cong.' AS ThongBao;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH;
END;
GO

/* =====================================================================
   NHOM 4: LICH SU DON HANG
   ===================================================================== */

/* 8. KHACH HANG XEM DON HANG CUA MINH */

CREATE OR ALTER PROCEDURE dbo.sp_LayDonHangKhachHang
    @MaTaiKhoan INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT *
    FROM dbo.vw_TongQuanDonHang
    WHERE MaTaiKhoan = @MaTaiKhoan
    ORDER BY NgayDat DESC;
END;
GO

/* 9. XEM CHI TIET MOT DON HANG */

CREATE OR ALTER PROCEDURE dbo.sp_LayChiTietDonHang
    @MaDonHang INT,
    @MaTaiKhoan INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (
        SELECT 1
        FROM dbo.DonHang
        WHERE MaDonHang = @MaDonHang
          AND (@MaTaiKhoan IS NULL OR MaTaiKhoan = @MaTaiKhoan)
    )
        THROW 50040, N'Khong tim thay don hang.', 1;

    SELECT *
    FROM dbo.vw_TongQuanDonHang
    WHERE MaDonHang = @MaDonHang
      AND (@MaTaiKhoan IS NULL OR MaTaiKhoan = @MaTaiKhoan);

    SELECT *
    FROM dbo.vw_ChiTietDonHang
    WHERE MaDonHang = @MaDonHang;
END;
GO

/* =====================================================================
   NHOM 5: ADMIN QUAN LY DON HANG
   ===================================================================== */

/* 10. CAP NHAT TRANG THAI DON HANG
   Khong cho chuyen don da huy thanh don binh thuong.
   Khi huy don: hoan lai ton kho va ghi lich su.
*/

CREATE OR ALTER PROCEDURE dbo.sp_CapNhatTrangThaiDonHang
    @MaDonHang INT,
    @TrangThaiMoi NVARCHAR(30),
    @LyDoHuy NVARCHAR(500) = NULL,
    @MaNguoiThucHien INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @TrangThaiMoi NOT IN (
        N'ChoXacNhan',
        N'DaXacNhan',
        N'DangGiaoHang',
        N'HoanThanh',
        N'DaHuy'
    )
        THROW 50041, N'Trang thai don hang khong hop le.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @TrangThaiCu NVARCHAR(30);

        SELECT @TrangThaiCu = TrangThai
        FROM dbo.DonHang WITH (UPDLOCK, HOLDLOCK)
        WHERE MaDonHang = @MaDonHang;

        IF @TrangThaiCu IS NULL
            THROW 50042, N'Don hang khong ton tai.', 1;

        IF @TrangThaiCu IN (N'DaHuy', N'HoanThanh')
            THROW 50043, N'Don hang da ket thuc, khong the thay doi.', 1;

        IF @TrangThaiMoi = N'DaHuy'
        BEGIN
            IF @TrangThaiCu NOT IN (N'ChoXacNhan', N'DaXacNhan')
                THROW 50044, N'Khong the huy don hang o trang thai nay.', 1;

            IF NULLIF(LTRIM(RTRIM(@LyDoHuy)), N'') IS NULL
                THROW 50045, N'Can nhap ly do huy don.', 1;

            -- Hoan lai ton kho
            UPDATE BT
            SET BT.SoLuongTon = BT.SoLuongTon + CT.SoLuong
            FROM dbo.BienTheSanPham BT
            INNER JOIN dbo.ChiTietDonHang CT
                ON BT.MaBienThe = CT.MaBienThe
            WHERE CT.MaDonHang = @MaDonHang;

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
                BT.MaBienThe,
                N'HuyDon',
                CT.SoLuong,
                BT.SoLuongTon,
                @MaDonHang,
                @MaNguoiThucHien,
                N'Hoan kho khi huy don hang'
            FROM dbo.ChiTietDonHang CT
            INNER JOIN dbo.BienTheSanPham BT
                ON CT.MaBienThe = BT.MaBienThe
            WHERE CT.MaDonHang = @MaDonHang;

            -- Giam lai luot su dung ma giam gia
            UPDATE MG
            SET MG.SoLuotDaDung =
                CASE WHEN MG.SoLuotDaDung > 0
                     THEN MG.SoLuotDaDung - 1
                     ELSE 0 END
            FROM dbo.MaGiamGia MG
            INNER JOIN dbo.DonHang DH
                ON MG.MaGiamGia = DH.MaGiamGia
            WHERE DH.MaDonHang = @MaDonHang
              AND EXISTS (
                  SELECT 1
                  FROM dbo.LuotSuDungMaGiamGia LS
                  WHERE LS.MaDonHang = @MaDonHang
              );

            DELETE FROM dbo.LuotSuDungMaGiamGia
            WHERE MaDonHang = @MaDonHang;

            UPDATE dbo.ThanhToan
            SET TrangThai = N'ThatBai'
            WHERE MaDonHang = @MaDonHang
              AND TrangThai = N'ChuaThanhToan';
        END;

        UPDATE dbo.DonHang
        SET TrangThai = @TrangThaiMoi,
            LyDoHuy = CASE
                WHEN @TrangThaiMoi = N'DaHuy' THEN @LyDoHuy
                ELSE LyDoHuy
            END,
            NgayCapNhat = SYSDATETIME()
        WHERE MaDonHang = @MaDonHang;

        COMMIT TRANSACTION;

        SELECT N'Cap nhat don hang thanh cong.' AS ThongBao;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH;
END;
GO

PRINT N'Da tao xong 10 Stored Procedures.';
GO

/* KIEM TRA */

SELECT
    name AS TenStoredProcedure
FROM sys.procedures
WHERE schema_id = SCHEMA_ID(N'dbo')
ORDER BY name;
GO
