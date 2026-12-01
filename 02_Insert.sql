-- Chạy một lần sau file 01. Mốc bán mẫu cố định để chạy lại bài vào ngày nào cũng được.
USE RapPhim7;
SET NAMES utf8mb4;
SET time_zone = '+07:00';
SET timestamp = UNIX_TIMESTAMP('2026-09-02 08:00:00');

START TRANSACTION;
INSERT INTO CumRap VALUES ('LM','CGV Landmark'), ('TD','Rạp Thủ Đức');
INSERT INTO PhongChieu VALUES ('P1','LM','Phòng 1'), ('P2','LM','Phòng 2'), ('P3','TD','Phòng 1');
INSERT INTO LoaiGhe VALUES ('T','Thường'), ('V','VIP'), ('D','Đôi');
-- Mỗi phòng có 6 đơn vị đặt. Mã ghế toàn hệ thống khác với số ghế trong phòng.
INSERT INTO Ghe (MaGhe, MaPhong, HangGhe, SoGhe, MaLoai)
SELECT CONCAT(p.MaPhong, x.hang, x.so), p.MaPhong, x.hang, x.so, x.loai
FROM PhongChieu p CROSS JOIN (
    SELECT 'A' AS hang, 1 AS so, 'T' AS loai UNION ALL SELECT 'A',2,'T'
    UNION ALL SELECT 'A',3,'T' UNION ALL SELECT 'B',1,'V'
    UNION ALL SELECT 'B',2,'V' UNION ALL SELECT 'C',1,'D'
) x;
INSERT INTO Phim VALUES
('F1','Căn phòng thứ bảy',110,'T18','2026-09-01','2026-10-15'),
('F2','Mùa hè trên mây',95,'P','2026-08-20','2026-10-01'),
('F3','Ga cuối',105,'T16','2026-09-02',NULL),
('F4','Bóng tối cũ',115,'T18','2026-06-01','2026-07-01');
INSERT INTO TheLoai VALUES ('KD','Kinh dị'), ('HH','Hoạt hình'), ('PL','Phiêu lưu');
INSERT INTO PhimTheLoai VALUES ('F1','KD'),('F2','HH'),('F2','PL'),('F3','PL'),('F4','KD');
INSERT INTO NgayLe VALUES ('2026-09-02','Quốc khánh');
INSERT INTO KhachHang VALUES
('K1','Nguyễn An','2000-01-15'),('K2','Trần Bình','1998-05-06'),
('K3','Lê Chi','2012-09-03'),('K4','Đỗ Dung','2001-08-12');
INSERT INTO ThanhVien VALUES ('K1','2025-05-01'),('K2','2025-06-01'),('K4','2026-08-01');
INSERT INTO Mon VALUES ('CB','Combo bắp và nước','COMBO',65000),
('B','Bắp rang','BAP',35000),('N','Nước suối','NUOC',15000);

-- Sinh đủ 18 mức giá/phim: 3 loại ghế × 3 loại ngày × 2 khung giờ.
INSERT INTO BangGia (MaPhim, MaLoai, LoaiNgay, KhungGio, GiaVe)
SELECT p.MaPhim, g.MaLoai, n.loai, k.khung,
       CASE p.MaPhim WHEN 'F1' THEN 80000 WHEN 'F2' THEN 60000 ELSE 70000 END
       + CASE g.MaLoai WHEN 'V' THEN 20000 WHEN 'D' THEN 60000 ELSE 0 END
       + n.phu + k.phu
FROM Phim p CROSS JOIN LoaiGhe g
CROSS JOIN (SELECT 'THUONG' AS loai, 0 AS phu UNION ALL SELECT 'CUOI_TUAN',10000
            UNION ALL SELECT 'LE',20000) n
CROSS JOIN (SELECT 'NGAY' AS khung, 0 AS phu UNION ALL SELECT 'TOI',15000) k;
COMMIT;

CALL ThemSuat('SC102','P1','F1','2026-09-02',600);
-- 10:00 + 110 phút phim + 15 phút dọn = 12:05, được phép xếp suất kế.
CALL ThemSuat('SC103','P1','F2','2026-09-02',725);
CALL ThemSuat('SC104','P2','F3','2026-09-02',1110);
CALL ThemSuat('SC105','P3','F1','2026-09-02',600);
CALL ThemSuat('SC106','P1','F1','2026-09-05',1140);
CALL ThemSuat('SC107','P2','F3','2026-09-03',840);

CALL BanVe('SC102','P1A1','K1','ONLINE',@ve1);
CALL BanVe('SC102','P1B1','K2','QUAY',@ve2);
CALL BanVe('SC103','P1A1','K3','QUAY',@ve3);
CALL BanVe('SC105','P3C1','K2','QUAY',@ve4);
CALL BanVe('SC106','P1A2','K1','ONLINE',@ve5);
CALL BanVe('SC107','P2B1','K1','QUAY',@ve6);

-- Chốt giá món tại lúc bán. Một vé có cả combo và nước lẻ để thử câu 5.
INSERT INTO MonKem (MaVe, MaMon, SoLuong, DonGiaBan)
SELECT x.ve, m.MaMon, x.sl, m.GiaNiemYet
FROM (SELECT @ve1 AS ve, 'CB' AS mon, 2 AS sl UNION ALL SELECT @ve1,'N',1
      UNION ALL SELECT @ve2,'CB',1 UNION ALL SELECT @ve3,'B',1) x
JOIN Mon m ON m.MaMon = x.mon;

SET timestamp = DEFAULT;
