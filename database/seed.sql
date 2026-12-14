-- Kurgusal örnek veri. Yalnızca boş veritabanına eklenir; dolu veritabanında hiçbir şey yapmaz.

SET XACT_ABORT ON;

IF EXISTS (SELECT 1 FROM Ders)
BEGIN
    PRINT 'Veritabanında kayıt var, örnek veri eklenmedi.';
    RETURN;
END;

BEGIN TRANSACTION;

INSERT INTO Ders (DersKodu, DersAdi, Donem, Yariyil) VALUES
    (N'BMU111', N'ALGORİTMA VE PROGRAMLAMA-I', 1, 1),
    (N'BMU221', N'VERİ YAPILARI', 1, 3),
    (N'BMU329', N'VERİ TABANI SİSTEMLERİ', 1, 5),
    (N'BMU401', N'BİTİRME PROJESİ', 1, 7); -- Öğrencisi yok: planlama uyarısını göstermek için

INSERT INTO Derslik (DerslikKodu, Bina, Kat, Kapasite) VALUES
    (N'A101', N'A Blok', 1, 20),
    (N'A102', N'A Blok', 1, 20),
    (N'B201', N'B Blok', 2, 40);

INSERT INTO Gozetmen (Ad, Soyad) VALUES
    (N'Ayşe', N'Örnek'), (N'Burak', N'Örnek'), (N'Ceren', N'Örnek'), (N'Deniz', N'Örnek');

INSERT INTO Ogretmen (Ad, Soyad, Unvan) VALUES
    (N'Elif', N'Örnek', N'Prof. Dr.'), (N'Fatih', N'Örnek', N'Doç. Dr.');

INSERT INTO DersOgretmen (DersKodu, OgretmenID)
SELECT d.DersKodu, o.OgretmenID
FROM Ders d
JOIN Ogretmen o ON o.Ad = CASE WHEN d.DersKodu = N'BMU111' THEN N'Elif' ELSE N'Fatih' END;

-- 1001-1030 numaralı 30 öğrenci
WITH Sayilar AS (
    SELECT 1 AS n UNION ALL SELECT n + 1 FROM Sayilar WHERE n < 30
)
INSERT INTO Ogrenci (OgrenciNo, Ad, Soyad)
SELECT 1000 + n, N'Öğrenci', CAST(n AS NVARCHAR(10)) FROM Sayilar;

-- 1011-1020 arası iki derse birden kayıtlı: çakışma kontrolü böylece görülebilir
INSERT INTO OgrenciDers (OgrenciNo, DersKodu) SELECT OgrenciNo, N'BMU111' FROM Ogrenci WHERE OgrenciNo <= 1020;
INSERT INTO OgrenciDers (OgrenciNo, DersKodu) SELECT OgrenciNo, N'BMU221' FROM Ogrenci WHERE OgrenciNo > 1010;
INSERT INTO OgrenciDers (OgrenciNo, DersKodu) SELECT OgrenciNo, N'BMU329' FROM Ogrenci;

-- Tarihler bugüne göre hesaplanır, örnek takvim eskimez
INSERT INTO AkademikTakvim (AkademikYil, Donem, SinavTuru, BaslangicTarihi, BitisTarihi, AktifMi) VALUES
    (N'Örnek Yıl', N'Güz', N'Vize', DATEADD(DAY, 7, CAST(GETDATE() AS DATE)), DATEADD(DAY, 17, CAST(GETDATE() AS DATE)), 1),
    (N'Örnek Yıl', N'Güz', N'Final', DATEADD(DAY, 45, CAST(GETDATE() AS DATE)), DATEADD(DAY, 55, CAST(GETDATE() AS DATE)), 1);

COMMIT TRANSACTION;
