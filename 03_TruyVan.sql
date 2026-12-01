-- 8 câu truy vấn | Mốc báo cáo khớp file dữ liệu mẫu.
-- Khi dùng dữ liệu thật, thay hằng thời gian bằng NOW().
-- Doanh thu vé quy về ngày chiếu thực tế; số tiền là VND.
USE RapPhim7;
SET NAMES utf8mb4;
SET @luc = TIMESTAMP('2026-09-02 08:00:00');
SET @ngay = DATE(@luc);
SET @dauThang = DATE_SUB(@ngay, INTERVAL (DAY(@ngay) - 1) DAY);

-- 1. Phim kinh dị đang khởi chiếu, dài hơn 100 phút.
SELECT p.MaPhim, p.TenPhim, p.ThoiLuongPhim
FROM Phim p JOIN PhimTheLoai pt USING (MaPhim)
JOIN TheLoai t USING (MaTheLoai)
WHERE t.TenTheLoai = 'Kinh dị' AND p.ThoiLuongPhim > 100
  AND p.NgayKhoiChieu <= @ngay AND (p.NgayKetThuc IS NULL OR p.NgayKetThuc >= @ngay);

-- 2. Ghép suất với toàn bộ ghế cùng phòng; tra xem mỗi ghế đã có vé chưa.
SELECT g.HangGhe, g.SoGhe, IF(v.MaVe IS NULL, 'Còn trống', 'Đã đặt') AS TrangThai
FROM SuatChieu s INNER JOIN Ghe g ON g.MaPhong = s.MaPhong
LEFT JOIN Ve v ON v.MaSuatChieu = s.MaSuatChieu AND v.MaGhe = g.MaGhe
WHERE s.MaSuatChieu = 'SC102'
ORDER BY g.HangGhe, g.SoGhe;

-- 3. Bảy ngày từ ngày khởi chiếu của từng phim, tính cả ngày đầu.
SELECT p.MaPhim, p.TenPhim, COALESCE(SUM(v.GiaVe), 0) AS DoanhThuTuanDau
FROM Phim p LEFT JOIN vLich s ON s.MaPhim = p.MaPhim
  AND s.BatDau >= p.NgayKhoiChieu AND s.BatDau < p.NgayKhoiChieu + INTERVAL 7 DAY
LEFT JOIN Ve v USING (MaSuatChieu)
GROUP BY p.MaPhim, p.TenPhim;

-- 4. Suất chưa bắt đầu có dưới 20% ghế đã đặt (kể cả suất trống).
SELECT g.MaSuatChieu, COUNT(g.MaVe) AS DaDat, COUNT(*) AS TongGhe,
       ROUND(100 * COUNT(g.MaVe) / COUNT(*), 2) AS PhanTramLapDay
FROM vGheSuat g JOIN vLich s USING (MaSuatChieu)
WHERE s.BatDau >= @luc
GROUP BY g.MaSuatChieu
HAVING COUNT(g.MaVe) * 100 < COUNT(*) * 20;

-- 5. Tính riêng các dòng combo, rồi ghép ngoài để giữ phim có doanh thu 0.
WITH Combo AS (
    SELECT k.MaVe, k.SoLuong * k.DonGiaBan AS Tien
    FROM MonKem k JOIN Mon m USING (MaMon)
    WHERE m.LoaiMon = 'COMBO'
)
SELECT p.MaPhim, p.TenPhim, COALESCE(SUM(c.Tien), 0) AS DoanhThuCombo
FROM Phim p LEFT JOIN SuatChieu s USING (MaPhim)
LEFT JOIN Ve v USING (MaSuatChieu)
LEFT JOIN Combo c USING (MaVe)
WHERE p.NgayKhoiChieu <= @ngay AND (p.NgayKetThuc IS NULL OR p.NgayKetThuc >= @ngay)
GROUP BY p.MaPhim, p.TenPhim;

-- 6. Thành viên có vé tại quầy và chưa từng có vé online.
SELECT k.MaKH, k.HoTen
FROM KhachHang k JOIN ThanhVien tv USING (MaKH)
WHERE EXISTS (SELECT 1 FROM Ve v WHERE v.MaKH = k.MaKH AND v.KenhMua = 'QUAY')
  AND NOT EXISTS (SELECT 1 FROM Ve v WHERE v.MaKH = k.MaKH AND v.KenhMua = 'ONLINE');

-- 7. Phim dẫn đầu tháng tại CGV Landmark; giữ tất cả phim đồng hạng.
WITH ThuPhim AS (
    SELECT s.MaPhim, SUM(v.GiaVe) AS DoanhThu
    FROM vLich s JOIN Ve v USING (MaSuatChieu)
    JOIN PhongChieu r USING (MaPhong) JOIN CumRap c USING (MaCum)
    WHERE c.TenCum = 'CGV Landmark'
      AND s.BatDau >= @dauThang AND s.BatDau < @dauThang + INTERVAL 1 MONTH
    GROUP BY s.MaPhim
)
SELECT p.TenPhim, t.DoanhThu
FROM ThuPhim t JOIN Phim p USING (MaPhim)
WHERE t.DoanhThu = (SELECT MAX(DoanhThu) FROM ThuPhim);

-- 8. Chia doanh thu suất cho tổng cùng cụm, cùng ngày. NULL nếu cả ngày bằng 0.
WITH ThuSuat AS (
    SELECT r.MaCum, DATE(s.BatDau) AS Ngay, s.MaSuatChieu,
           COALESCE(SUM(v.GiaVe), 0) AS DoanhThu
    FROM vLich s JOIN PhongChieu r USING (MaPhong) LEFT JOIN Ve v USING (MaSuatChieu)
    GROUP BY r.MaCum, DATE(s.BatDau), s.MaSuatChieu
)
SELECT MaCum, Ngay, MaSuatChieu, DoanhThu,
       ROUND(100 * DoanhThu / NULLIF(SUM(DoanhThu) OVER (PARTITION BY MaCum, Ngay), 0), 2)
           AS PhanTramDongGop
FROM ThuSuat
ORDER BY MaCum, Ngay, MaSuatChieu;
