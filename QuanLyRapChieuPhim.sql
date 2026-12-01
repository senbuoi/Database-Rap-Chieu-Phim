-- Quản lý rạp chiếu phim | MySQL 8.0.16 trở lên
-- Chạy toàn bộ file một lần để tạo 14 bảng trong cơ sở dữ liệu mới.
CREATE DATABASE QuanLyRapChieuPhim CHARACTER SET utf8mb4;
USE QuanLyRapChieuPhim;
SET default_storage_engine = InnoDB;

-- Cụm rạp, phòng và sơ đồ ghế
CREATE TABLE CumRap (
    MaCum VARCHAR(20) PRIMARY KEY,
    TenCum VARCHAR(100) NOT NULL
);

CREATE TABLE PhongChieu (
    MaPhong VARCHAR(20) PRIMARY KEY,
    MaCum VARCHAR(20) NOT NULL,
    TenPhong VARCHAR(60) NOT NULL,
    FOREIGN KEY (MaCum) REFERENCES CumRap(MaCum)
);

CREATE TABLE LoaiGhe (
    MaLoaiGhe VARCHAR(20) PRIMARY KEY,
    TenLoaiGhe VARCHAR(50) NOT NULL
);

CREATE TABLE Ghe (
    MaGhe VARCHAR(20) PRIMARY KEY,
    MaPhong VARCHAR(20) NOT NULL,
    MaLoaiGhe VARCHAR(20) NOT NULL,
    HangGhe VARCHAR(5) NOT NULL,
    SoGhe SMALLINT NOT NULL CHECK (SoGhe > 0),
    UNIQUE (MaPhong, HangGhe, SoGhe),
    FOREIGN KEY (MaPhong) REFERENCES PhongChieu(MaPhong),
    FOREIGN KEY (MaLoaiGhe) REFERENCES LoaiGhe(MaLoaiGhe)
);

-- Phim, thể loại và lịch chiếu
CREATE TABLE Phim (
    MaPhim VARCHAR(20) PRIMARY KEY,
    TenPhim VARCHAR(200) NOT NULL,
    ThoiLuongPhim SMALLINT NOT NULL CHECK (ThoiLuongPhim > 0),
    NhanTuoi VARCHAR(10) NOT NULL,
    NgayKhoiChieu DATE NOT NULL,
    NgayKetThuc DATE,
    CHECK (NgayKetThuc IS NULL OR NgayKetThuc >= NgayKhoiChieu)
);

CREATE TABLE TheLoai (
    MaTheLoai VARCHAR(20) PRIMARY KEY,
    TenTheLoai VARCHAR(60) NOT NULL
);

-- Mỗi dòng gán một thể loại cho một phim.
CREATE TABLE PhimTheLoai (
    MaPhim VARCHAR(20) NOT NULL,
    MaTheLoai VARCHAR(20) NOT NULL,
    PRIMARY KEY (MaPhim, MaTheLoai),
    FOREIGN KEY (MaPhim) REFERENCES Phim(MaPhim),
    FOREIGN KEY (MaTheLoai) REFERENCES TheLoai(MaTheLoai)
);

CREATE TABLE SuatChieu (
    MaSuatChieu VARCHAR(20) PRIMARY KEY,
    MaPhong VARCHAR(20) NOT NULL,
    MaPhim VARCHAR(20) NOT NULL,
    NgayChieu DATE NOT NULL,
    PhutBatDau SMALLINT NOT NULL CHECK (PhutBatDau BETWEEN 0 AND 1440),
    FOREIGN KEY (MaPhong) REFERENCES PhongChieu(MaPhong),
    FOREIGN KEY (MaPhim) REFERENCES Phim(MaPhim) ON DELETE RESTRICT
);

-- Giá tiền lưu theo đồng. Mỗi tổ hợp điều kiện có một mức giá niêm yết.
CREATE TABLE MucGiaVe (
    MaMucGia VARCHAR(20) PRIMARY KEY,
    MaPhim VARCHAR(20) NOT NULL,
    MaLoaiGhe VARCHAR(20) NOT NULL,
    LoaiNgay ENUM('THUONG', 'CUOI_TUAN', 'LE') NOT NULL,
    KhungGio ENUM('NGAY', 'TOI') NOT NULL,
    GiaNiemYet DECIMAL(12,0) NOT NULL CHECK (GiaNiemYet > 0),
    UNIQUE (MaPhim, MaLoaiGhe, LoaiNgay, KhungGio),
    FOREIGN KEY (MaPhim) REFERENCES Phim(MaPhim),
    FOREIGN KEY (MaLoaiGhe) REFERENCES LoaiGhe(MaLoaiGhe)
);

-- Khách hàng và hóa đơn
CREATE TABLE KhachHang (
    MaKhachHang VARCHAR(20) PRIMARY KEY,
    HoTen VARCHAR(100) NOT NULL,
    NgaySinh DATE NOT NULL,
    SoDienThoai VARCHAR(20),
    LaThanhVien BOOLEAN NOT NULL DEFAULT FALSE CHECK (LaThanhVien IN (0, 1))
);

CREATE TABLE HoaDon (
    MaHoaDon VARCHAR(20) PRIMARY KEY,
    MaKhachHang VARCHAR(20) NULL, -- Khách vãng lai có thể không có hồ sơ.
    NgayLap DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    KenhMua ENUM('QUAY', 'ONLINE') NOT NULL,
    FOREIGN KEY (MaKhachHang) REFERENCES KhachHang(MaKhachHang)
);

CREATE TABLE Ve (
    MaVe VARCHAR(20) PRIMARY KEY,
    MaHoaDon VARCHAR(20) NOT NULL,
    MaSuatChieu VARCHAR(20) NOT NULL,
    MaGhe VARCHAR(20) NOT NULL,
    MaMucGia VARCHAR(20) NOT NULL,
    GiaThucThu DECIMAL(12,0) NOT NULL CHECK (GiaThucThu > 0),
    UNIQUE (MaSuatChieu, MaGhe),
    FOREIGN KEY (MaHoaDon) REFERENCES HoaDon(MaHoaDon),
    FOREIGN KEY (MaSuatChieu) REFERENCES SuatChieu(MaSuatChieu),
    FOREIGN KEY (MaGhe) REFERENCES Ghe(MaGhe),
    FOREIGN KEY (MaMucGia) REFERENCES MucGiaVe(MaMucGia)
);

-- Món và chi tiết món trong từng hóa đơn
CREATE TABLE Mon (
    MaMon VARCHAR(20) PRIMARY KEY,
    TenMon VARCHAR(100) NOT NULL,
    LoaiMon VARCHAR(40) NOT NULL,
    GiaBan DECIMAL(12,0) NOT NULL CHECK (GiaBan > 0)
);

CREATE TABLE ChiTietMon (
    MaHoaDon VARCHAR(20) NOT NULL,
    MaMon VARCHAR(20) NOT NULL,
    SoLuong INT NOT NULL CHECK (SoLuong > 0),
    DonGiaBan DECIMAL(12,0) NOT NULL CHECK (DonGiaBan > 0),
    PRIMARY KEY (MaHoaDon, MaMon),
    FOREIGN KEY (MaHoaDon) REFERENCES HoaDon(MaHoaDon),
    FOREIGN KEY (MaMon) REFERENCES Mon(MaMon)
);

-- Quy tắc nghiệp vụ do ứng dụng kiểm tra khi ghi dữ liệu:
-- Xếp lịch cùng phòng: dành đủ thời lượng phim và 15 phút dọn phòng.
-- Bán vé: ghế phải thuộc phòng của suất; mức giá phải đúng phim, loại ghế,
-- loại ngày và khung giờ. Kiểm tra tuổi người mua đối với phim T18:
-- người dưới 16 tuổi không được mua; với khách vãng lai cần xác minh tuổi.

