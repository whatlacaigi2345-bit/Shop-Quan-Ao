/* =====================================================================
   FILE 03: RANG BUOC (FOREIGN KEY, UNIQUE, CHECK) VA INDEX
   Yeu cau: da chay file 01 va 02.
   ===================================================================== */

USE ShopQuanAo;
GO

/* =====================================================================
   A. FOREIGN KEY
   ===================================================================== */

-- Nhom tai khoan
ALTER TABLE dbo.TaiKhoan ADD CONSTRAINT FK_TaiKhoan_VaiTro
    FOREIGN KEY (MaVaiTro) REFERENCES dbo.VaiTro (MaVaiTro);

ALTER TABLE dbo.DiaChi ADD CONSTRAINT FK_DiaChi_TaiKhoan
    FOREIGN KEY (MaTaiKhoan) REFERENCES dbo.TaiKhoan (MaTaiKhoan) ON DELETE CASCADE;

-- Nhom san pham
ALTER TABLE dbo.DanhMuc ADD CONSTRAINT FK_DanhMuc_DanhMucCha
    FOREIGN KEY (MaDanhMucCha) REFERENCES dbo.DanhMuc (MaDanhMuc);

ALTER TABLE dbo.SanPham ADD CONSTRAINT FK_SanPham_DanhMuc
    FOREIGN KEY (MaDanhMuc) REFERENCES dbo.DanhMuc (MaDanhMuc);

ALTER TABLE dbo.BienTheSanPham ADD CONSTRAINT FK_BienThe_SanPham
    FOREIGN KEY (MaSanPham) REFERENCES dbo.SanPham (MaSanPham);
ALTER TABLE dbo.BienTheSanPham ADD CONSTRAINT FK_BienThe_KichThuoc
    FOREIGN KEY (MaKichThuoc) REFERENCES dbo.KichThuoc (MaKichThuoc);
ALTER TABLE dbo.BienTheSanPham ADD CONSTRAINT FK_BienThe_MauSac
    FOREIGN KEY (MaMauSac) REFERENCES dbo.MauSac (MaMauSac);

ALTER TABLE dbo.HinhAnhSanPham ADD CONSTRAINT FK_HinhAnh_SanPham
    FOREIGN KEY (MaSanPham) REFERENCES dbo.SanPham (MaSanPham) ON DELETE CASCADE;
ALTER TABLE dbo.HinhAnhSanPham ADD CONSTRAINT FK_HinhAnh_MauSac
    FOREIGN KEY (MaMauSac) REFERENCES dbo.MauSac (MaMauSac);

-- Nhom gio hang
ALTER TABLE dbo.GioHang ADD CONSTRAINT FK_GioHang_TaiKhoan
    FOREIGN KEY (MaTaiKhoan) REFERENCES dbo.TaiKhoan (MaTaiKhoan);

ALTER TABLE dbo.ChiTietGioHang ADD CONSTRAINT FK_ChiTietGioHang_GioHang
    FOREIGN KEY (MaGioHang) REFERENCES dbo.GioHang (MaGioHang) ON DELETE CASCADE;
ALTER TABLE dbo.ChiTietGioHang ADD CONSTRAINT FK_ChiTietGioHang_BienThe
    FOREIGN KEY (MaBienThe) REFERENCES dbo.BienTheSanPham (MaBienThe);

-- Nhom don hang
ALTER TABLE dbo.DonHang ADD CONSTRAINT FK_DonHang_TaiKhoan
    FOREIGN KEY (MaTaiKhoan) REFERENCES dbo.TaiKhoan (MaTaiKhoan);
ALTER TABLE dbo.DonHang ADD CONSTRAINT FK_DonHang_MaGiamGia
    FOREIGN KEY (MaGiamGia) REFERENCES dbo.MaGiamGia (MaGiamGia);

ALTER TABLE dbo.ChiTietDonHang ADD CONSTRAINT FK_ChiTietDonHang_DonHang
    FOREIGN KEY (MaDonHang) REFERENCES dbo.DonHang (MaDonHang);
ALTER TABLE dbo.ChiTietDonHang ADD CONSTRAINT FK_ChiTietDonHang_BienThe
    FOREIGN KEY (MaBienThe) REFERENCES dbo.BienTheSanPham (MaBienThe);
ALTER TABLE dbo.ChiTietDonHang ADD CONSTRAINT FK_ChiTietDonHang_SanPham
    FOREIGN KEY (MaSanPham) REFERENCES dbo.SanPham (MaSanPham);

ALTER TABLE dbo.ThanhToan ADD CONSTRAINT FK_ThanhToan_DonHang
    FOREIGN KEY (MaDonHang) REFERENCES dbo.DonHang (MaDonHang);

-- Nhom ma giam gia
ALTER TABLE dbo.LuotSuDungMaGiamGia ADD CONSTRAINT FK_LuotSuDung_MaGiamGia
    FOREIGN KEY (MaGiamGia) REFERENCES dbo.MaGiamGia (MaGiamGia);
ALTER TABLE dbo.LuotSuDungMaGiamGia ADD CONSTRAINT FK_LuotSuDung_TaiKhoan
    FOREIGN KEY (MaTaiKhoan) REFERENCES dbo.TaiKhoan (MaTaiKhoan);
ALTER TABLE dbo.LuotSuDungMaGiamGia ADD CONSTRAINT FK_LuotSuDung_DonHang
    FOREIGN KEY (MaDonHang) REFERENCES dbo.DonHang (MaDonHang);

-- Nhom kho
ALTER TABLE dbo.LichSuTonKho ADD CONSTRAINT FK_LichSuTonKho_BienThe
    FOREIGN KEY (MaBienThe) REFERENCES dbo.BienTheSanPham (MaBienThe);
ALTER TABLE dbo.LichSuTonKho ADD CONSTRAINT FK_LichSuTonKho_DonHang
    FOREIGN KEY (MaDonHang) REFERENCES dbo.DonHang (MaDonHang);
ALTER TABLE dbo.LichSuTonKho ADD CONSTRAINT FK_LichSuTonKho_NguoiThucHien
    FOREIGN KEY (MaNguoiThucHien) REFERENCES dbo.TaiKhoan (MaTaiKhoan);

-- Nhom danh gia
ALTER TABLE dbo.DanhGia ADD CONSTRAINT FK_DanhGia_SanPham
    FOREIGN KEY (MaSanPham) REFERENCES dbo.SanPham (MaSanPham);
ALTER TABLE dbo.DanhGia ADD CONSTRAINT FK_DanhGia_TaiKhoan
    FOREIGN KEY (MaTaiKhoan) REFERENCES dbo.TaiKhoan (MaTaiKhoan);
ALTER TABLE dbo.DanhGia ADD CONSTRAINT FK_DanhGia_ChiTietDonHang
    FOREIGN KEY (MaChiTietDonHang) REFERENCES dbo.ChiTietDonHang (MaChiTietDonHang);

-- Nhom goi y kich thuoc
ALTER TABLE dbo.HuongDanKichThuoc ADD CONSTRAINT FK_HuongDan_DanhMuc
    FOREIGN KEY (MaDanhMuc) REFERENCES dbo.DanhMuc (MaDanhMuc);
ALTER TABLE dbo.HuongDanKichThuoc ADD CONSTRAINT FK_HuongDan_KichThuoc
    FOREIGN KEY (MaKichThuoc) REFERENCES dbo.KichThuoc (MaKichThuoc);
GO

/* =====================================================================
   B. UNIQUE
   ===================================================================== */

ALTER TABLE dbo.VaiTro   ADD CONSTRAINT UQ_VaiTro_TenVaiTro     UNIQUE (TenVaiTro);
ALTER TABLE dbo.TaiKhoan ADD CONSTRAINT UQ_TaiKhoan_Email       UNIQUE (Email);
ALTER TABLE dbo.KichThuoc ADD CONSTRAINT UQ_KichThuoc_Ten       UNIQUE (TenKichThuoc);
ALTER TABLE dbo.MauSac   ADD CONSTRAINT UQ_MauSac_Ten           UNIQUE (TenMauSac);
ALTER TABLE dbo.MaGiamGia ADD CONSTRAINT UQ_MaGiamGia_MaCode    UNIQUE (MaCode);
ALTER TABLE dbo.DonHang  ADD CONSTRAINT UQ_DonHang_SoDonHang    UNIQUE (SoDonHang);

-- SKU duy nhat, va moi to hop (san pham, size, mau) chi co 1 bien the
ALTER TABLE dbo.BienTheSanPham ADD CONSTRAINT UQ_BienThe_MaSKU UNIQUE (MaSKU);
ALTER TABLE dbo.BienTheSanPham ADD CONSTRAINT UQ_BienThe_SanPham_Size_Mau
    UNIQUE (MaSanPham, MaKichThuoc, MaMauSac);

-- Mot bien the chi xuat hien 1 lan trong 1 gio
ALTER TABLE dbo.ChiTietGioHang ADD CONSTRAINT UQ_ChiTietGioHang_Gio_BienThe
    UNIQUE (MaGioHang, MaBienThe);

-- Moi don hang chi dung toi da 1 ma giam gia
ALTER TABLE dbo.LuotSuDungMaGiamGia ADD CONSTRAINT UQ_LuotSuDung_DonHang UNIQUE (MaDonHang);

-- Moi danh muc + size + gioi tinh chi co 1 dong huong dan
ALTER TABLE dbo.HuongDanKichThuoc ADD CONSTRAINT UQ_HuongDan_DanhMuc_Size_GioiTinh
    UNIQUE (MaDanhMuc, MaKichThuoc, GioiTinh);
GO

-- UNIQUE co dieu kien (filtered unique index)
-- Moi tai khoan chi co 1 gio hang dang hoat dong
CREATE UNIQUE INDEX UX_GioHang_HoatDong ON dbo.GioHang (MaTaiKhoan)
    WHERE TrangThai = N'HoatDong';

-- Moi tai khoan chi co 1 dia chi mac dinh
CREATE UNIQUE INDEX UX_DiaChi_MacDinh ON dbo.DiaChi (MaTaiKhoan)
    WHERE MacDinh = 1;

-- Moi san pham chi co 1 anh chinh
CREATE UNIQUE INDEX UX_HinhAnh_AnhChinh ON dbo.HinhAnhSanPham (MaSanPham)
    WHERE LaAnhChinh = 1;

-- Moi lan mua (chi tiet don hang) chi danh gia 1 lan
CREATE UNIQUE INDEX UX_DanhGia_ChiTietDonHang ON dbo.DanhGia (MaChiTietDonHang)
    WHERE MaChiTietDonHang IS NOT NULL;
GO

/* =====================================================================
   C. CHECK
   ===================================================================== */

-- TaiKhoan
ALTER TABLE dbo.TaiKhoan ADD CONSTRAINT CK_TaiKhoan_Email
    CHECK (Email LIKE N'_%@_%._%');
ALTER TABLE dbo.TaiKhoan ADD CONSTRAINT CK_TaiKhoan_GioiTinh
    CHECK (GioiTinh IS NULL OR GioiTinh IN (N'Nam', N'Nu', N'Khac'));
ALTER TABLE dbo.TaiKhoan ADD CONSTRAINT CK_TaiKhoan_ChieuCao
    CHECK (ChieuCao IS NULL OR ChieuCao BETWEEN 50 AND 250);
ALTER TABLE dbo.TaiKhoan ADD CONSTRAINT CK_TaiKhoan_CanNang
    CHECK (CanNang IS NULL OR CanNang BETWEEN 10 AND 300);

-- DanhMuc
ALTER TABLE dbo.DanhMuc ADD CONSTRAINT CK_DanhMuc_KhongTuLamCha
    CHECK (MaDanhMucCha IS NULL OR MaDanhMucCha <> MaDanhMuc);

-- SanPham
ALTER TABLE dbo.SanPham ADD CONSTRAINT CK_SanPham_GiaBan CHECK (GiaBan > 0);

-- MauSac: dang #RRGGBB
ALTER TABLE dbo.MauSac ADD CONSTRAINT CK_MauSac_MaHex
    CHECK (MaHex IS NULL OR MaHex LIKE
        '#[0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f]');

-- BienTheSanPham: chong ton kho am
ALTER TABLE dbo.BienTheSanPham ADD CONSTRAINT CK_BienThe_SoLuongTon CHECK (SoLuongTon >= 0);

-- Gio hang
ALTER TABLE dbo.GioHang ADD CONSTRAINT CK_GioHang_TrangThai
    CHECK (TrangThai IN (N'HoatDong', N'DaDatHang'));
ALTER TABLE dbo.ChiTietGioHang ADD CONSTRAINT CK_ChiTietGioHang_SoLuong CHECK (SoLuong > 0);

-- MaGiamGia
ALTER TABLE dbo.MaGiamGia ADD CONSTRAINT CK_MaGiamGia_LoaiGiam
    CHECK (LoaiGiam IN (N'PhanTram', N'SoTien'));
ALTER TABLE dbo.MaGiamGia ADD CONSTRAINT CK_MaGiamGia_GiaTriGiam
    CHECK (GiaTriGiam > 0 AND (LoaiGiam <> N'PhanTram' OR GiaTriGiam <= 100));
ALTER TABLE dbo.MaGiamGia ADD CONSTRAINT CK_MaGiamGia_DonToiThieu CHECK (GiaTriDonToiThieu >= 0);
ALTER TABLE dbo.MaGiamGia ADD CONSTRAINT CK_MaGiamGia_GiamToiDa
    CHECK (SoTienGiamToiDa IS NULL OR SoTienGiamToiDa > 0);
ALTER TABLE dbo.MaGiamGia ADD CONSTRAINT CK_MaGiamGia_ThoiGian CHECK (NgayKetThuc > NgayBatDau);
ALTER TABLE dbo.MaGiamGia ADD CONSTRAINT CK_MaGiamGia_GioiHanSuDung
    CHECK (GioiHanSuDung IS NULL OR GioiHanSuDung > 0);
ALTER TABLE dbo.MaGiamGia ADD CONSTRAINT CK_MaGiamGia_GioiHanTaiKhoan CHECK (GioiHanMoiTaiKhoan > 0);
ALTER TABLE dbo.MaGiamGia ADD CONSTRAINT CK_MaGiamGia_SoLuotDaDung
    CHECK (SoLuotDaDung >= 0 AND (GioiHanSuDung IS NULL OR SoLuotDaDung <= GioiHanSuDung));

-- DonHang
ALTER TABLE dbo.DonHang ADD CONSTRAINT CK_DonHang_TrangThai
    CHECK (TrangThai IN (N'ChoXacNhan', N'DaXacNhan', N'DangGiaoHang', N'HoanThanh', N'DaHuy'));
ALTER TABLE dbo.DonHang ADD CONSTRAINT CK_DonHang_Tien
    CHECK (TongTienHang >= 0 AND TienGiamGia >= 0 AND PhiVanChuyen >= 0
           AND TienGiamGia <= TongTienHang
           AND TongThanhToan = TongTienHang - TienGiamGia + PhiVanChuyen);

-- ChiTietDonHang
ALTER TABLE dbo.ChiTietDonHang ADD CONSTRAINT CK_ChiTietDonHang_SoLuong CHECK (SoLuong > 0);
ALTER TABLE dbo.ChiTietDonHang ADD CONSTRAINT CK_ChiTietDonHang_DonGia CHECK (DonGia >= 0);
ALTER TABLE dbo.ChiTietDonHang ADD CONSTRAINT CK_ChiTietDonHang_ThanhTien
    CHECK (ThanhTien = DonGia * SoLuong);

-- ThanhToan
ALTER TABLE dbo.ThanhToan ADD CONSTRAINT CK_ThanhToan_PhuongThuc
    CHECK (PhuongThuc IN (N'COD', N'ChuyenKhoan', N'QRCode'));
ALTER TABLE dbo.ThanhToan ADD CONSTRAINT CK_ThanhToan_TrangThai
    CHECK (TrangThai IN (N'ChuaThanhToan', N'DaThanhToan', N'ThatBai', N'DaHoanTien'));
ALTER TABLE dbo.ThanhToan ADD CONSTRAINT CK_ThanhToan_SoTien CHECK (SoTien >= 0);

-- LichSuTonKho
ALTER TABLE dbo.LichSuTonKho ADD CONSTRAINT CK_LichSuTonKho_Loai
    CHECK (LoaiBienDong IN (N'NhapKho', N'BanHang', N'HuyDon', N'DieuChinh'));
ALTER TABLE dbo.LichSuTonKho ADD CONSTRAINT CK_LichSuTonKho_SoLuongSau CHECK (SoLuongSau >= 0);

-- DanhGia
ALTER TABLE dbo.DanhGia ADD CONSTRAINT CK_DanhGia_SoSao CHECK (SoSao BETWEEN 1 AND 5);

-- HuongDanKichThuoc
ALTER TABLE dbo.HuongDanKichThuoc ADD CONSTRAINT CK_HuongDan_GioiTinh
    CHECK (GioiTinh IS NULL OR GioiTinh IN (N'Nam', N'Nu'));
ALTER TABLE dbo.HuongDanKichThuoc ADD CONSTRAINT CK_HuongDan_ChieuCao
    CHECK (ChieuCaoToiThieu > 0 AND ChieuCaoToiDa >= ChieuCaoToiThieu);
ALTER TABLE dbo.HuongDanKichThuoc ADD CONSTRAINT CK_HuongDan_CanNang
    CHECK (CanNangToiThieu > 0 AND CanNangToiDa >= CanNangToiThieu);
GO

/* =====================================================================
   D. INDEX (cho cac cot tim kiem, loc, sap xep, join thuong dung)
   ===================================================================== */

-- Tai khoan, dia chi
CREATE INDEX IX_TaiKhoan_MaVaiTro   ON dbo.TaiKhoan (MaVaiTro);
CREATE INDEX IX_DiaChi_MaTaiKhoan   ON dbo.DiaChi (MaTaiKhoan);

-- San pham: loc theo danh muc, tim theo ten, sap xep theo gia / ngay dang
CREATE INDEX IX_DanhMuc_MaDanhMucCha ON dbo.DanhMuc (MaDanhMucCha);
CREATE INDEX IX_SanPham_MaDanhMuc    ON dbo.SanPham (MaDanhMuc) INCLUDE (TenSanPham, GiaBan, TrangThai);
CREATE INDEX IX_SanPham_TenSanPham   ON dbo.SanPham (TenSanPham);
CREATE INDEX IX_SanPham_GiaBan       ON dbo.SanPham (GiaBan);
CREATE INDEX IX_SanPham_NgayTao      ON dbo.SanPham (NgayTao DESC);

-- Bien the: loc theo size, mau
CREATE INDEX IX_BienThe_MaSanPham    ON dbo.BienTheSanPham (MaSanPham) INCLUDE (MaKichThuoc, MaMauSac, SoLuongTon);
CREATE INDEX IX_BienThe_MaKichThuoc  ON dbo.BienTheSanPham (MaKichThuoc);
CREATE INDEX IX_BienThe_MaMauSac     ON dbo.BienTheSanPham (MaMauSac);
CREATE INDEX IX_HinhAnh_MaSanPham    ON dbo.HinhAnhSanPham (MaSanPham);

-- Gio hang
CREATE INDEX IX_GioHang_MaTaiKhoan       ON dbo.GioHang (MaTaiKhoan);
CREATE INDEX IX_ChiTietGioHang_BienThe   ON dbo.ChiTietGioHang (MaBienThe);

-- Don hang: lich su cua khach, loc theo trang thai, thong ke theo ngay
CREATE INDEX IX_DonHang_TaiKhoan_NgayDat ON dbo.DonHang (MaTaiKhoan, NgayDat DESC);
CREATE INDEX IX_DonHang_TrangThai        ON dbo.DonHang (TrangThai);
CREATE INDEX IX_DonHang_NgayDat          ON dbo.DonHang (NgayDat) INCLUDE (TrangThai, TongThanhToan);
CREATE INDEX IX_ChiTietDonHang_MaDonHang ON dbo.ChiTietDonHang (MaDonHang);
CREATE INDEX IX_ChiTietDonHang_BienThe   ON dbo.ChiTietDonHang (MaBienThe);
CREATE INDEX IX_ChiTietDonHang_SanPham   ON dbo.ChiTietDonHang (MaSanPham);
CREATE INDEX IX_ThanhToan_MaDonHang      ON dbo.ThanhToan (MaDonHang);
CREATE INDEX IX_ThanhToan_MaGiaoDich     ON dbo.ThanhToan (MaGiaoDich) WHERE MaGiaoDich IS NOT NULL;

-- Ma giam gia
CREATE INDEX IX_LuotSuDung_MaGiamGia_TaiKhoan ON dbo.LuotSuDungMaGiamGia (MaGiamGia, MaTaiKhoan);

-- Kho, danh gia, huong dan size
CREATE INDEX IX_LichSuTonKho_BienThe     ON dbo.LichSuTonKho (MaBienThe, NgayTao DESC);
CREATE INDEX IX_DanhGia_MaSanPham        ON dbo.DanhGia (MaSanPham) INCLUDE (SoSao, TrangThai);
CREATE INDEX IX_DanhGia_MaTaiKhoan       ON dbo.DanhGia (MaTaiKhoan);
CREATE INDEX IX_HuongDan_DanhMuc         ON dbo.HuongDanKichThuoc (MaDanhMuc, GioiTinh);
GO

PRINT N'Da tao xong rang buoc va index.';
GO

-- Kiem tra nhanh so luong
SELECT
    (SELECT COUNT(*) FROM sys.foreign_keys   WHERE parent_object_id IN (SELECT object_id FROM sys.tables)) AS SoKhoaNgoai,
    (SELECT COUNT(*) FROM sys.check_constraints)                                                           AS SoCheck,
    (SELECT COUNT(*) FROM sys.key_constraints WHERE type = 'UQ')                                           AS SoUniqueConstraint,
    (SELECT COUNT(*) FROM sys.indexes WHERE name LIKE 'IX[_]%' OR name LIKE 'UX[_]%')                      AS SoIndexTuTao;
GO