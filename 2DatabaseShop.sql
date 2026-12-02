/* =====================================================================
   FILE 01: TAO DATABASE ShopQuanAo
   Chay file nay DAU TIEN, ket noi vao database 'master' (mac dinh).
   ===================================================================== */

USE master;
GO

IF DB_ID(N'ShopQuanAo') IS NULL
BEGIN
    -- Collation tieng Viet, khong phan biet hoa thuong, co phan biet dau
    CREATE DATABASE ShopQuanAo
        COLLATE Vietnamese_CI_AS;
    PRINT N'Da tao database ShopQuanAo.';
END
ELSE
BEGIN
    PRINT N'Database ShopQuanAo da ton tai, bo qua buoc tao.';
END
GO

-- Cau hinh cho moi truong phat trien
ALTER DATABASE ShopQuanAo SET RECOVERY SIMPLE;
ALTER DATABASE ShopQuanAo SET AUTO_UPDATE_STATISTICS ON;
GO

USE ShopQuanAo;
GO

SELECT
    DB_NAME()                                        AS TenDatabase,
    CAST(DATABASEPROPERTYEX(DB_NAME(), 'Collation') AS NVARCHAR(100)) AS Collation,
    CAST(DATABASEPROPERTYEX(DB_NAME(), 'Recovery')  AS NVARCHAR(100)) AS CheDoRecovery;
GO