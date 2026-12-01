-- Quản lý chuỗi rạp | MySQL 8.0.16+ | Chạy 01 → 02 → 03 trên CSDL mới.
-- E/R nghiệp vụ
-- Cụm rạp chứa phòng. Phòng có ghế và tổ chức suất chiếu cho từng phim.
-- Khách mua một vé cho một ghế của một suất. Ghế đôi là một đơn vị đặt.
-- Mỗi vé có thể kèm nhiều món. Một khách có tối đa một thẻ thành viên.
--
-- ERD vật lý (1 ──< N, bảng ở giữa hai nhánh là thực thể kết hợp)
-- CumRap 1 ──< PhongChieu 1 ──< Ghe >── 1 LoaiGhe
-- PhongChieu 1 ──< SuatChieu >── 1 Phim
-- Phim 1 ──< PhimTheLoai >── 1 TheLoai
-- Phim 1 ──< BangGia >── 1 LoaiGhe
-- SuatChieu 1 ──< Ve >── 1 Ghe
-- KhachHang 1 ──< Ve     KhachHang 1 ── 0..1 ThanhVien
-- Ve 1 ──< MonKem >── 1 Mon
-- NgayLe là danh mục ngày đặc biệt dùng khi tra BangGia.
--
-- 3NF: thông tin cụm, phòng, ghế, phim, khách và món nằm ở bảng riêng.
-- Giá niêm yết phụ thuộc toàn bộ khóa (phim, loại ghế, loại ngày, khung giờ).
-- Giá thực thu là sự kiện tại lúc bán, để đổi bảng giá vẫn giữ đúng doanh thu.
-- Số ghế, tỷ lệ lấp đầy và doanh thu được tính khi đọc.
CREATE DATABASE RapPhim7 CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE RapPhim7;
SET NAMES utf8mb4;
SET default_storage_engine = InnoDB;

CREATE TABLE CumRap (
    MaCum VARCHAR(12) PRIMARY KEY,
    TenCum VARCHAR(100) NOT NULL UNIQUE
);
CREATE TABLE PhongChieu (
    MaPhong VARCHAR(12) PRIMARY KEY,
    MaCum VARCHAR(12) NOT NULL,
    TenPhong VARCHAR(60) NOT NULL,
    UNIQUE (MaCum, TenPhong),
    FOREIGN KEY (MaCum) REFERENCES CumRap(MaCum)
);
CREATE TABLE LoaiGhe (
    MaLoai VARCHAR(12) PRIMARY KEY,
    TenLoai VARCHAR(40) NOT NULL UNIQUE
);
CREATE TABLE Ghe (
    MaGhe VARCHAR(12) PRIMARY KEY,
    MaPhong VARCHAR(12) NOT NULL,
    HangGhe CHAR(2) NOT NULL,
    SoGhe SMALLINT NOT NULL CHECK (SoGhe > 0),
    MaLoai VARCHAR(12) NOT NULL,
    UNIQUE (MaPhong, HangGhe, SoGhe),
    FOREIGN KEY (MaPhong) REFERENCES PhongChieu(MaPhong),
    FOREIGN KEY (MaLoai) REFERENCES LoaiGhe(MaLoai)
);
CREATE TABLE Phim (
    MaPhim VARCHAR(12) PRIMARY KEY,
    TenPhim VARCHAR(120) NOT NULL,
    ThoiLuongPhim SMALLINT NOT NULL CHECK (ThoiLuongPhim > 0),
    NhanTuoi ENUM('P','K','T13','T16','T18','C') NOT NULL,
    NgayKhoiChieu DATE NOT NULL,
    NgayKetThuc DATE,
    CHECK (NgayKetThuc IS NULL OR NgayKetThuc >= NgayKhoiChieu)
);
CREATE TABLE TheLoai (
    MaTheLoai VARCHAR(12) PRIMARY KEY,
    TenTheLoai VARCHAR(60) NOT NULL UNIQUE
);
CREATE TABLE PhimTheLoai (
    MaPhim VARCHAR(12) NOT NULL,
    MaTheLoai VARCHAR(12) NOT NULL,
    PRIMARY KEY (MaPhim, MaTheLoai),
    FOREIGN KEY (MaPhim) REFERENCES Phim(MaPhim) ON DELETE CASCADE,
    FOREIGN KEY (MaTheLoai) REFERENCES TheLoai(MaTheLoai)
);
CREATE TABLE SuatChieu (
    MaSuatChieu VARCHAR(12) PRIMARY KEY,
    MaPhong VARCHAR(12) NOT NULL,
    MaPhim VARCHAR(12) NOT NULL,
    NgayChieu DATE NOT NULL,
    PhutBatDau SMALLINT NOT NULL CHECK (PhutBatDau BETWEEN 0 AND 1440),
    INDEX (MaPhong, NgayChieu),
    FOREIGN KEY (MaPhong) REFERENCES PhongChieu(MaPhong),
    -- Giữ cả lịch sử: phim còn bất kỳ suất tham chiếu nào đều được bảo vệ.
    FOREIGN KEY (MaPhim) REFERENCES Phim(MaPhim) ON DELETE RESTRICT
);
CREATE TABLE NgayLe (
    Ngay DATE PRIMARY KEY,
    TenNgayLe VARCHAR(80) NOT NULL
);
CREATE TABLE BangGia (
    MaPhim VARCHAR(12) NOT NULL,
    MaLoai VARCHAR(12) NOT NULL,
    LoaiNgay ENUM('THUONG','CUOI_TUAN','LE') NOT NULL,
    KhungGio ENUM('NGAY','TOI') NOT NULL,
    GiaVe DECIMAL(12,0) NOT NULL CHECK (GiaVe > 0),
    PRIMARY KEY (MaPhim, MaLoai, LoaiNgay, KhungGio),
    FOREIGN KEY (MaPhim) REFERENCES Phim(MaPhim) ON DELETE CASCADE,
    FOREIGN KEY (MaLoai) REFERENCES LoaiGhe(MaLoai)
);
CREATE TABLE KhachHang (
    MaKH VARCHAR(12) PRIMARY KEY,
    HoTen VARCHAR(100) NOT NULL,
    NgaySinh DATE NOT NULL
);
CREATE TABLE ThanhVien (
    MaKH VARCHAR(12) PRIMARY KEY,
    NgayThamGia DATE NOT NULL,
    FOREIGN KEY (MaKH) REFERENCES KhachHang(MaKH)
);
CREATE TABLE Ve (
    MaVe BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    MaSuatChieu VARCHAR(12) NOT NULL,
    MaGhe VARCHAR(12) NOT NULL,
    MaKH VARCHAR(12) NOT NULL,
    KenhMua ENUM('QUAY','ONLINE') NOT NULL,
    LucMua DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    GiaVe DECIMAL(12,0) NOT NULL CHECK (GiaVe > 0),
    UNIQUE (MaSuatChieu, MaGhe),
    FOREIGN KEY (MaSuatChieu) REFERENCES SuatChieu(MaSuatChieu),
    FOREIGN KEY (MaGhe) REFERENCES Ghe(MaGhe),
    FOREIGN KEY (MaKH) REFERENCES KhachHang(MaKH)
);
CREATE TABLE Mon (
    MaMon VARCHAR(12) PRIMARY KEY,
    TenMon VARCHAR(80) NOT NULL,
    LoaiMon ENUM('BAP','NUOC','COMBO') NOT NULL,
    GiaNiemYet DECIMAL(12,0) NOT NULL CHECK (GiaNiemYet > 0)
);
CREATE TABLE MonKem (
    MaVe BIGINT UNSIGNED NOT NULL,
    MaMon VARCHAR(12) NOT NULL,
    SoLuong SMALLINT NOT NULL CHECK (SoLuong > 0),
    DonGiaBan DECIMAL(12,0) NOT NULL CHECK (DonGiaBan > 0),
    PRIMARY KEY (MaVe, MaMon),
    FOREIGN KEY (MaVe) REFERENCES Ve(MaVe),
    FOREIGN KEY (MaMon) REFERENCES Mon(MaMon)
);

-- Phút 1440 tương đương 00:00 hôm sau, kể cả khi phân ngày tính giá.
CREATE VIEW vLich AS
SELECT s.*, TIMESTAMP(NgayChieu) + INTERVAL PhutBatDau MINUTE AS BatDau
FROM SuatChieu s;

-- Một dòng cho từng ghế trong phòng của suất, kể cả ghế chưa bán.
CREATE VIEW vGheSuat AS
SELECT s.MaSuatChieu, g.MaGhe, g.HangGhe, g.SoGhe, v.MaVe
FROM SuatChieu s
JOIN Ghe g ON g.MaPhong = s.MaPhong
LEFT JOIN Ve v ON v.MaSuatChieu = s.MaSuatChieu AND v.MaGhe = g.MaGhe;

DELIMITER $$
CREATE PROCEDURE ThemSuat(IN pSuat VARCHAR(12), IN pPhong VARCHAR(12),
    IN pPhim VARCHAR(12), IN pNgay DATE, IN pPhut SMALLINT)
SQL SECURITY DEFINER
BEGIN
    DECLARE phongKhoa VARCHAR(12);
    DECLARE thoiLuong SMALLINT;
    DECLARE batDauMoi DATETIME;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;

    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
    START TRANSACTION;
    -- Hai giao dịch xếp lịch cùng phòng lần lượt giữ khóa trên cùng một dòng.
    SELECT MaPhong INTO phongKhoa FROM PhongChieu WHERE MaPhong = pPhong FOR UPDATE;
    SELECT ThoiLuongPhim INTO thoiLuong FROM Phim WHERE MaPhim = pPhim FOR SHARE;
    SET batDauMoi = TIMESTAMP(pNgay) + INTERVAL pPhut MINUTE;
    IF EXISTS (
        SELECT 1 FROM vLich s JOIN Phim p ON p.MaPhim = s.MaPhim
        WHERE s.MaPhong = pPhong
          AND batDauMoi < TIMESTAMPADD(MINUTE, p.ThoiLuongPhim + 15, s.BatDau)
          AND s.BatDau < TIMESTAMPADD(MINUTE, thoiLuong + 15, batDauMoi)
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Trùng lịch hoặc thiếu 15 phút dọn phòng';
    END IF;
    INSERT INTO SuatChieu VALUES (pSuat, pPhong, pPhim, pNgay, pPhut);
    COMMIT;
END$$

CREATE PROCEDURE BanVe(IN pSuat VARCHAR(12), IN pGhe VARCHAR(12),
    IN pKH VARCHAR(12), IN pKenh VARCHAR(10), OUT pVe BIGINT UNSIGNED)
SQL SECURITY DEFINER
BEGIN
    DECLARE batDauSuat DATETIME;
    DECLARE phimBan, loaiGheBan VARCHAR(12);
    DECLARE nhan VARCHAR(4);
    DECLARE sinh DATE;
    DECLARE ngayGia VARCHAR(10);
    DECLARE giaBan DECIMAL(12,0);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;

    START TRANSACTION;
    SELECT s.BatDau, s.MaPhim, p.NhanTuoi, g.MaLoai
      INTO batDauSuat, phimBan, nhan, loaiGheBan
    FROM vLich s JOIN Phim p ON p.MaPhim = s.MaPhim
    JOIN Ghe g ON g.MaPhong = s.MaPhong
    WHERE s.MaSuatChieu = pSuat AND g.MaGhe = pGhe;
    IF batDauSuat IS NULL OR batDauSuat <= NOW() THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Sai suất, ghế khác phòng hoặc suất đã bắt đầu';
    END IF;
    SELECT NgaySinh INTO sinh FROM KhachHang WHERE MaKH = pKH;
    IF sinh IS NULL OR sinh > CURRENT_DATE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Thông tin khách hàng không hợp lệ';
    END IF;
    IF nhan = 'T18' AND TIMESTAMPDIFF(YEAR, sinh, CURRENT_DATE) < 16 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Khách dưới 16 tuổi không được mua vé phim T18';
    END IF;
    SET ngayGia = CASE
        WHEN EXISTS (SELECT 1 FROM NgayLe WHERE Ngay = DATE(batDauSuat)) THEN 'LE'
        WHEN WEEKDAY(batDauSuat) >= 5 THEN 'CUOI_TUAN'
        ELSE 'THUONG' END;
    SELECT GiaVe INTO giaBan FROM BangGia
    WHERE MaPhim = phimBan AND MaLoai = loaiGheBan AND LoaiNgay = ngayGia
      AND KhungGio = IF(HOUR(batDauSuat) >= 18, 'TOI', 'NGAY');
    IF giaBan IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Chưa khai báo giá cho vé này';
    END IF;
    INSERT INTO Ve (MaSuatChieu, MaGhe, MaKH, KenhMua, GiaVe)
    VALUES (pSuat, pGhe, pKH, pKenh, giaBan);
    SET pVe = LAST_INSERT_ID();
    COMMIT;
END$$
DELIMITER ;

-- Phân quyền triển khai: tài khoản ứng dụng chỉ SELECT và EXECUTE hai thủ tục.
-- Gọi mỗi CALL độc lập vì thủ tục tự quản lý giao dịch. Ví dụ cho DBA:
-- CREATE ROLE 'ung_dung_rap';
-- GRANT SELECT ON RapPhim7.* TO 'ung_dung_rap';
-- GRANT EXECUTE ON PROCEDURE RapPhim7.ThemSuat TO 'ung_dung_rap';
-- GRANT EXECUTE ON PROCEDURE RapPhim7.BanVe TO 'ung_dung_rap';
-- Gán role cho tài khoản ứng dụng và bật làm default role.
-- Quyền ghi danh mục dành cho quản trị. Trước khi sửa thời lượng phim có lịch,
-- quản trị phải kiểm tra lại các suất liên quan. Giữ sơ đồ ghế khi đã bán vé.
