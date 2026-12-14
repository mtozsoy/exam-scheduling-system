-- Sınav Planlama Sistemi: ana tablolar.
-- Boş bir ExamSchedulingDB veritabanında bir kez çalıştırılır.
-- SinavDerslikOgrenci ve Kullanici tablolarını Alembic ekler (alembic upgrade head).

SET XACT_ABORT ON;
BEGIN TRANSACTION;

-- Tanım tabloları

CREATE TABLE Ogrenci (
    OgrenciNo INT NOT NULL,
    Ad NVARCHAR(50) NOT NULL,
    Soyad NVARCHAR(50) NOT NULL,
    CONSTRAINT PK_Ogrenci PRIMARY KEY (OgrenciNo)
);

CREATE TABLE Ogretmen (
    OgretmenID INT IDENTITY(1,1) NOT NULL,
    Ad NVARCHAR(50) NOT NULL,
    Soyad NVARCHAR(50) NOT NULL,
    Unvan NVARCHAR(50) NOT NULL,
    CONSTRAINT PK_Ogretmen PRIMARY KEY (OgretmenID)
);

CREATE TABLE Gozetmen (
    GozetmenID INT IDENTITY(1,1) NOT NULL,
    Ad NVARCHAR(50) NOT NULL,
    Soyad NVARCHAR(50) NOT NULL,
    CONSTRAINT PK_Gozetmen PRIMARY KEY (GozetmenID)
);

CREATE TABLE Ders (
    DersKodu NVARCHAR(20) NOT NULL,
    DersAdi NVARCHAR(MAX) NOT NULL,
    Donem TINYINT NOT NULL,
    Yariyil TINYINT NULL,
    CONSTRAINT PK_Ders PRIMARY KEY (DersKodu)
);

CREATE TABLE Derslik (
    DerslikKodu NVARCHAR(20) NOT NULL,
    Bina NVARCHAR(50) NOT NULL,
    Kat TINYINT NOT NULL,
    Kapasite SMALLINT NOT NULL,
    CONSTRAINT PK_Derslik PRIMARY KEY (DerslikKodu)
);

CREATE TABLE AkademikTakvim (
    TakvimID INT IDENTITY(1,1) NOT NULL,
    AkademikYil NVARCHAR(20) NOT NULL,
    Donem NVARCHAR(20) NOT NULL,
    SinavTuru NVARCHAR(20) NOT NULL,
    BaslangicTarihi DATE NOT NULL,
    BitisTarihi DATE NOT NULL,
    AktifMi BIT NOT NULL CONSTRAINT DF_AkademikTakvim_AktifMi DEFAULT 0,
    CONSTRAINT PK_AkademikTakvim PRIMARY KEY (TakvimID)
);

CREATE TABLE Sinav (
    SinavID INT IDENTITY(1,1) NOT NULL,
    DersKodu NVARCHAR(20) NOT NULL,
    SinavTuru NVARCHAR(20) NOT NULL,
    Tarih DATE NOT NULL,
    BaslangicSaati TIME NOT NULL,
    SureDakika SMALLINT NOT NULL,
    CONSTRAINT PK_Sinav PRIMARY KEY (SinavID),
    CONSTRAINT FK_Sinav_Ders FOREIGN KEY (DersKodu) REFERENCES Ders (DersKodu)
);

-- Çoktan çoğa ilişki tabloları

CREATE TABLE OgrenciDers (
    OgrenciNo INT NOT NULL,
    DersKodu NVARCHAR(20) NOT NULL,
    CONSTRAINT PK_OgrenciDers PRIMARY KEY (OgrenciNo, DersKodu),
    CONSTRAINT FK_OgrenciDers_Ogrenci FOREIGN KEY (OgrenciNo) REFERENCES Ogrenci (OgrenciNo),
    CONSTRAINT FK_OgrenciDers_Ders FOREIGN KEY (DersKodu) REFERENCES Ders (DersKodu)
);

CREATE TABLE DersOgretmen (
    DersKodu NVARCHAR(20) NOT NULL,
    OgretmenID INT NOT NULL,
    CONSTRAINT PK_DersOgretmen PRIMARY KEY (DersKodu, OgretmenID),
    CONSTRAINT FK_DersOgretmen_Ders FOREIGN KEY (DersKodu) REFERENCES Ders (DersKodu),
    CONSTRAINT FK_DersOgretmen_Ogretmen FOREIGN KEY (OgretmenID) REFERENCES Ogretmen (OgretmenID)
);

CREATE TABLE SinavDerslik (
    SinavID INT NOT NULL,
    DerslikKodu NVARCHAR(20) NOT NULL,
    CONSTRAINT PK_SinavDerslik PRIMARY KEY (SinavID, DerslikKodu),
    CONSTRAINT FK_SinavDerslik_Sinav FOREIGN KEY (SinavID) REFERENCES Sinav (SinavID),
    CONSTRAINT FK_SinavDerslik_Derslik FOREIGN KEY (DerslikKodu) REFERENCES Derslik (DerslikKodu)
);

CREATE TABLE SinavGozetmen (
    SinavID INT NOT NULL,
    GozetmenID INT NOT NULL,
    CONSTRAINT PK_SinavGozetmen PRIMARY KEY (SinavID, GozetmenID),
    CONSTRAINT FK_SinavGozetmen_Sinav FOREIGN KEY (SinavID) REFERENCES Sinav (SinavID),
    CONSTRAINT FK_SinavGozetmen_Gozetmen FOREIGN KEY (GozetmenID) REFERENCES Gozetmen (GozetmenID)
);

COMMIT TRANSACTION;
