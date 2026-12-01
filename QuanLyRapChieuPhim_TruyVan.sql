-- MySQL 8 | Chọn CSDL rồi chạy từng câu độc lập.
USE QuanLyRapChieuPhim;
SET NAMES utf8mb4;
-- Câu 1 và 5 xét phim đang chiếu vào ngày lập hóa đơn mới nhất; câu 7 xét tháng chứa ngày đó.
-- Doanh thu vé tính theo ngày chiếu. TIMESTAMPADD cộng phút bắt đầu vào ngày chiếu.

-- 1. Phim kinh dị đang chiếu, dài hơn 100 phút
SELECT p.TenPhim, p.ThoiLuongPhim
FROM Phim p JOIN PhimTheLoai USING (MaPhim)
JOIN TheLoai t USING (MaTheLoai)
CROSS JOIN (SELECT DATE(MAX(NgayLap)) AS Ngay FROM HoaDon) d
WHERE t.TenTheLoai = 'Kinh dị' AND p.ThoiLuongPhim > 100
  AND d.Ngay >= p.NgayKhoiChieu AND (p.NgayKetThuc IS NULL OR d.Ngay <= p.NgayKetThuc);

-- 2. Ghế đã đặt và ghế trống của SC102
-- INNER JOIN lấy ghế trong phòng. LEFT JOIN giữ cả ghế chưa có vé.
SELECT g.HangGhe, g.SoGhe, IF(v.MaVe IS NULL, 'Còn trống', 'Đã đặt') AS TrangThai
FROM SuatChieu s INNER JOIN Ghe g USING (MaPhong)
LEFT JOIN Ve v ON v.MaSuatChieu = s.MaSuatChieu AND v.MaGhe = g.MaGhe
WHERE s.MaSuatChieu = 'SC102'
ORDER BY g.HangGhe, g.SoGhe;

-- 3. Doanh thu vé trong tuần đầu của từng phim
-- DATEDIFF đếm số ngày từ ngày khởi chiếu. Tuần đầu gồm ngày 0 đến ngày 6.
SELECT p.TenPhim, COALESCE(SUM(v.GiaThucThu), 0) AS ThuTuanDau
FROM Phim p
LEFT JOIN SuatChieu s ON s.MaPhim = p.MaPhim
  AND DATEDIFF(TIMESTAMPADD(MINUTE, s.PhutBatDau, s.NgayChieu), p.NgayKhoiChieu) BETWEEN 0 AND 6
LEFT JOIN Ve v USING (MaSuatChieu)
GROUP BY p.MaPhim, p.TenPhim;

-- 4. Các suất có dưới 20% ghế đã đặt
-- COUNT(v.MaVe) đếm vé đã bán. COUNT(*) đếm toàn bộ ghế của suất.
SELECT s.MaSuatChieu, COUNT(v.MaVe) AS DaBan, COUNT(*) AS TongGhe,
       ROUND(100 * COUNT(v.MaVe) / COUNT(*), 2) AS PhanTramLapDay
FROM SuatChieu s JOIN Ghe g USING (MaPhong)
LEFT JOIN Ve v ON v.MaSuatChieu = s.MaSuatChieu AND v.MaGhe = g.MaGhe
GROUP BY s.MaSuatChieu
HAVING COUNT(v.MaVe) < 0.20 * COUNT(*);

-- 5. Doanh thu combo của các phim đang chiếu, kể cả phim chưa bán combo
-- Mỗi hóa đơn mẫu mua vé cho một phim. DISTINCT tránh đếm lặp combo khi mua nhiều vé.
WITH HoaDonPhim AS (
    SELECT DISTINCT MaHoaDon, MaPhim FROM Ve JOIN SuatChieu USING (MaSuatChieu)
), Combo AS (
    SELECT MaHoaDon, SoLuong * DonGiaBan AS Tien
    FROM ChiTietMon JOIN Mon USING (MaMon)
    WHERE LoaiMon = 'COMBO'
)
SELECT p.TenPhim, COALESCE(SUM(c.Tien), 0) AS DoanhThuCombo
FROM Phim p LEFT JOIN HoaDonPhim USING (MaPhim)
LEFT JOIN Combo c USING (MaHoaDon)
CROSS JOIN (SELECT DATE(MAX(NgayLap)) AS Ngay FROM HoaDon) d
WHERE d.Ngay >= p.NgayKhoiChieu AND (p.NgayKetThuc IS NULL OR d.Ngay <= p.NgayKetThuc)
GROUP BY p.MaPhim, p.TenPhim;

-- 6. Thành viên đã mua vé tại quầy và chưa từng mua vé online
WITH KhachMuaVe AS (
    SELECT DISTINCT MaKhachHang, KenhMua FROM HoaDon JOIN Ve USING (MaHoaDon)
)
SELECT k.MaKhachHang, k.HoTen
FROM KhachHang k JOIN KhachMuaVe q USING (MaKhachHang)
WHERE k.LaThanhVien = 1 AND q.KenhMua = 'QUAY'
  AND NOT EXISTS (
      SELECT 1 FROM KhachMuaVe x WHERE x.MaKhachHang = k.MaKhachHang AND x.KenhMua = 'ONLINE'
  );

-- 7. Phim có doanh thu vé cao nhất tháng tại CGV Landmark
-- Cộng theo phim trước, rồi lấy các phim bằng mức cao nhất (kể cả đồng hạng).
WITH ThuPhim AS (
    SELECT MaPhim, SUM(GiaThucThu) AS DoanhThu
    FROM Ve JOIN SuatChieu USING (MaSuatChieu)
    JOIN PhongChieu USING (MaPhong) JOIN CumRap USING (MaCum)
    WHERE TenCum = 'CGV Landmark'
      AND EXTRACT(YEAR_MONTH FROM TIMESTAMPADD(MINUTE, PhutBatDau, NgayChieu))
          = (SELECT EXTRACT(YEAR_MONTH FROM MAX(NgayLap)) FROM HoaDon)
    GROUP BY MaPhim
)
SELECT TenPhim, DoanhThu
FROM ThuPhim JOIN Phim USING (MaPhim)
WHERE DoanhThu = (SELECT MAX(DoanhThu) FROM ThuPhim);

-- 8. Tỷ lệ đóng góp của mỗi suất vào doanh thu trong ngày của cụm rạp
-- SUM OVER cộng các suất cùng cụm, cùng ngày và vẫn giữ một dòng cho từng suất.
WITH ThuSuat AS (
    SELECT MaCum, DATE(TIMESTAMPADD(MINUTE, PhutBatDau, NgayChieu)) AS Ngay,
           MaSuatChieu, COALESCE(SUM(GiaThucThu), 0) AS DoanhThu
    FROM SuatChieu JOIN PhongChieu USING (MaPhong) LEFT JOIN Ve USING (MaSuatChieu)
    GROUP BY MaCum, Ngay, MaSuatChieu
)
SELECT MaCum, Ngay, MaSuatChieu, DoanhThu,
       ROUND(100 * DoanhThu / NULLIF(SUM(DoanhThu) OVER (PARTITION BY MaCum, Ngay), 0), 2)
           AS PhanTramDongGop
FROM ThuSuat
ORDER BY MaCum, Ngay, MaSuatChieu;
