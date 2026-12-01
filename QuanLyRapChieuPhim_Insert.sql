USE QuanLyRapChieuPhim;

INSERT INTO CumRap (MaCum, TenCum) VALUES
('LM', 'CGV Landmark'), ('TD', 'Rạp Thủ Đức');

INSERT INTO PhongChieu (MaPhong, MaCum, TenPhong) VALUES
('P1', 'LM', 'Phòng 1'), ('P2', 'LM', 'Phòng 2'), ('P3', 'TD', 'Phòng 1');

INSERT INTO LoaiGhe (MaLoaiGhe, TenLoaiGhe) VALUES
('T', 'Thường'), ('V', 'VIP'), ('D', 'Đôi');

-- Mỗi phòng có 6 vị trí đặt vé. Một ghế đôi được đặt bằng một vé.
INSERT INTO Ghe (MaGhe, MaPhong, MaLoaiGhe, HangGhe, SoGhe) VALUES
('P1A1','P1','T','A',1), ('P1A2','P1','T','A',2), ('P1A3','P1','T','A',3),
('P1B1','P1','V','B',1), ('P1B2','P1','V','B',2), ('P1C1','P1','D','C',1),
('P2A1','P2','T','A',1), ('P2A2','P2','T','A',2), ('P2A3','P2','T','A',3),
('P2B1','P2','V','B',1), ('P2B2','P2','V','B',2), ('P2C1','P2','D','C',1),
('P3A1','P3','T','A',1), ('P3A2','P3','T','A',2), ('P3A3','P3','T','A',3),
('P3B1','P3','V','B',1), ('P3B2','P3','V','B',2), ('P3C1','P3','D','C',1);

INSERT INTO Phim (MaPhim, TenPhim, ThoiLuongPhim, NhanTuoi, NgayKhoiChieu, TrangThaiChieu) VALUES
('F1','Căn phòng thứ bảy',110,'T18','2026-09-01','DANG_CHIEU'),
('F2','Mùa hè trên mây',95,'P','2026-08-20','DANG_CHIEU'),
('F3','Ga cuối',105,'T16','2026-09-03','DANG_CHIEU'),
('F4','Bóng tối cũ',115,'T18','2026-08-01','NGUNG_CHIEU');

INSERT INTO TheLoai (MaTheLoai, TenTheLoai) VALUES
('KD','Kinh dị'), ('TL','Tâm lý'), ('HH','Hoạt hình'), ('PL','Phiêu lưu');

INSERT INTO PhimTheLoai (MaPhim, MaTheLoai) VALUES
('F1','KD'), ('F1','TL'), ('F2','HH'), ('F2','PL'), ('F3','PL'), ('F4','KD');

-- P1: suất SC102 bắt đầu 10:00, hết phim 11:50; SC103 bắt đầu 12:05.
INSERT INTO SuatChieu (MaSuatChieu, MaPhong, MaPhim, NgayChieu, PhutBatDau) VALUES
('SC099','P1','F4','2026-08-30',600),
('SC100','P1','F1','2026-09-02',1110),
('SC101','P2','F3','2026-09-04',840),
('SC102','P1','F1','2026-09-05',600),
('SC103','P1','F2','2026-09-05',725),
('SC104','P2','F3','2026-09-05',1110),
('SC105','P3','F2','2026-09-05',600),
('SC108','P1','F1','2026-09-08',1140);

-- Các mức giá dùng trong bộ mẫu. Giá tối áp dụng từ 18:00.
INSERT INTO MucGiaVe (MaMucGia, MaPhim, MaLoaiGhe, LoaiNgay, KhungGio, GiaNiemYet) VALUES
('G01','F1','T','CUOI_TUAN','NGAY',90000),
('G02','F1','V','CUOI_TUAN','NGAY',110000),
('G03','F1','V','LE','TOI',135000),
('G04','F1','T','THUONG','TOI',95000),
('G05','F2','T','CUOI_TUAN','NGAY',70000),
('G06','F2','D','CUOI_TUAN','NGAY',130000),
('G07','F3','V','THUONG','NGAY',90000),
('G08','F3','T','CUOI_TUAN','TOI',95000),
('G09','F4','T','CUOI_TUAN','NGAY',85000);

INSERT INTO KhachHang (MaKhachHang, HoTen, NgaySinh, SoDienThoai, LaThanhVien) VALUES
('K1','Nguyễn An','2000-01-15','0900000001',1),
('K2','Trần Bình','1998-05-06','0900000002',1),
('K3','Lê Chi','2012-04-03','0900000003',0),
('K4','Đỗ Dung','2001-08-12','0900000004',1);

-- K1 mua qua hai kênh; K2 chỉ mua vé tại quầy; K4 là thành viên chưa mua vé.
-- Mỗi hóa đơn có vé của một suất: có thể quy combo về phim của suất đó.
INSERT INTO HoaDon (MaHoaDon, MaKhachHang, NgayLap, KenhMua) VALUES
('HD01','K1','2026-08-30 09:00:00','QUAY'),
('HD02','K2','2026-09-02 17:00:00','QUAY'),
('HD03','K1','2026-09-04 12:00:00','ONLINE'),
('HD04','K1','2026-09-05 07:00:00','ONLINE'),
('HD05','K2','2026-09-05 07:10:00','QUAY'),
('HD06','K3','2026-09-05 07:20:00','QUAY'),
('HD07',NULL,'2026-09-05 07:30:00','QUAY'),
('HD08','K1','2026-09-05 07:40:00','ONLINE');

INSERT INTO Ve (MaVe, MaHoaDon, MaSuatChieu, MaGhe, MaMucGia, GiaThucThu) VALUES
('V01','HD01','SC099','P1A1','G09',85000),
('V02','HD02','SC100','P1B1','G03',135000),
('V03','HD03','SC101','P2B1','G07',90000),
('V04','HD04','SC102','P1A1','G01',90000),
('V05','HD04','SC102','P1A2','G01',90000),
('V06','HD05','SC102','P1B1','G02',110000),
('V07','HD06','SC103','P1A1','G05',70000),
('V08','HD07','SC105','P3C1','G06',130000),
('V09','HD08','SC108','P1A1','G04',95000);

INSERT INTO Mon (MaMon, TenMon, LoaiMon, GiaBan) VALUES
('CB','Combo bắp và nước','COMBO',65000),
('B','Bắp rang','BAP',35000), ('N','Nước suối','NUOC',15000);

INSERT INTO ChiTietMon (MaHoaDon, MaMon, SoLuong, DonGiaBan) VALUES
('HD04','CB',2,65000), ('HD04','N',1,15000),
('HD05','CB',1,65000), ('HD06','B',1,35000);
COMMIT;

