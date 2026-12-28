-- =========================================================================
-- UJIAN AKHIR SEMESTER GANJIL 2026/2027 - SISTEM BASIS DATA
-- Nama       : Ahmad Siddiq Al-Basri
-- NIM        : 202512045
-- Kelas/Sem  : Pagi / III
-- Studi Kasus: Sistem Transaksi dan Kasir UMKM "Titik Kopi"
-- =========================================================================

DROP DATABASE IF EXISTS db_uas_202512045;
CREATE DATABASE db_uas_202512045;
USE db_uas_202512045;

-- =========================================================================
-- 1. IMPLEMENTASI DDL & DEKLARASI CONSTRAINT (3NF)
-- =========================================================================

-- Tabel Master 1: pelanggan
CREATE TABLE pelanggan (
    id_pelanggan INT AUTO_INCREMENT,
    nama_pelanggan VARCHAR(100) NOT NULL,
    no_hp VARCHAR(15) NOT NULL,
    kategori_member ENUM('Reguler', 'Member') NOT NULL DEFAULT 'Reguler',
    CONSTRAINT pk_pelanggan PRIMARY KEY (id_pelanggan),
    CONSTRAINT uq_pelanggan_no_hp UNIQUE (no_hp)
) ENGINE=InnoDB;

-- Tabel Master 2: kasir
CREATE TABLE kasir (
    id_kasir INT AUTO_INCREMENT,
    nama_kasir VARCHAR(100) NOT NULL,
    username VARCHAR(50) NOT NULL,
    shift ENUM('Pagi', 'Sore', 'Malam') NOT NULL DEFAULT 'Pagi',
    CONSTRAINT pk_kasir PRIMARY KEY (id_kasir),
    CONSTRAINT uq_kasir_username UNIQUE (username)
) ENGINE=InnoDB;

-- Tabel Master 3: produk
CREATE TABLE produk (
    id_produk INT AUTO_INCREMENT,
    nama_produk VARCHAR(100) NOT NULL,
    kategori ENUM('Coffee', 'Non-Coffee', 'Snack') NOT NULL,
    harga DECIMAL(10,2) NOT NULL,
    stok INT NOT NULL DEFAULT 0,
    CONSTRAINT pk_produk PRIMARY KEY (id_produk),
    CONSTRAINT uq_produk_nama UNIQUE (nama_produk),
    CONSTRAINT chk_produk_harga CHECK (harga > 0),
    CONSTRAINT chk_produk_stok CHECK (stok >= 0)
) ENGINE=InnoDB;

-- Tabel Transaksi Utama (Header Struk)
CREATE TABLE transaksi (
    id_transaksi INT AUTO_INCREMENT,
    id_pelanggan INT NOT NULL,
    id_kasir INT NOT NULL,
    tanggal_transaksi DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    metode_bayar ENUM('Tunai', 'QRIS', 'E-Wallet') NOT NULL DEFAULT 'Tunai',
    total_bayar DECIMAL(12,2) NOT NULL DEFAULT 0,
    CONSTRAINT pk_transaksi PRIMARY KEY (id_transaksi),
    CONSTRAINT chk_transaksi_total CHECK (total_bayar >= 0),
    CONSTRAINT fk_transaksi_pelanggan FOREIGN KEY (id_pelanggan)
        REFERENCES pelanggan (id_pelanggan)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_transaksi_kasir FOREIGN KEY (id_kasir)
        REFERENCES kasir (id_kasir)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;

-- Tabel Penghubung M:N (Junction Table): detail_transaksi
CREATE TABLE detail_transaksi (
    id_detail INT AUTO_INCREMENT,
    id_transaksi INT NOT NULL,
    id_produk INT NOT NULL,
    jumlah INT NOT NULL,
    harga_satuan DECIMAL(10,2) NOT NULL,
    subtotal DECIMAL(12,2) NOT NULL,
    CONSTRAINT pk_detail_transaksi PRIMARY KEY (id_detail),
    CONSTRAINT chk_detail_jumlah CHECK (jumlah > 0),
    CONSTRAINT chk_detail_harga CHECK (harga_satuan > 0),
    CONSTRAINT chk_detail_subtotal CHECK (subtotal > 0),
    CONSTRAINT fk_detail_transaksi FOREIGN KEY (id_transaksi)
        REFERENCES transaksi (id_transaksi)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_detail_produk FOREIGN KEY (id_produk)
        REFERENCES produk (id_produk)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;

-- =========================================================================
-- 2. DML: INSERT DATA DUMMY REALISTIS TITIK KOPI (MINIMAL 5-10 BARIS/TABEL)
-- =========================================================================

-- Data Pelanggan (7 baris)
INSERT INTO pelanggan (nama_pelanggan, no_hp, kategori_member) VALUES
('Rizky Pratama', '081255010001', 'Member'),
('Nadia Safitri', '081255010002', 'Reguler'),
('Dimas Saputra', '081255010003', 'Member'),
('Aulia Rahman', '081255010004', 'Reguler'),
('Fajar Nugroho', '081255010005', 'Member'),
('Siti Nurhaliza', '081255010006', 'Reguler'),
('Bima Sakti', '081255010007', 'Reguler');

-- Data Kasir (5 baris)
INSERT INTO kasir (nama_kasir, username, shift) VALUES
('Ahmad Siddiq', 'siddiq_kasir', 'Pagi'),
('Rina Marlina', 'rina_kasir', 'Pagi'),
('Deni Kurniawan', 'deni_kasir', 'Sore'),
('Putri Ayu', 'putri_kasir', 'Sore'),
('Hendra Wijaya', 'hendra_kasir', 'Malam');

-- Data Produk Menu Titik Kopi (8 baris)
INSERT INTO produk (nama_produk, kategori, harga, stok) VALUES
('Kopi Susu Gula Aren', 'Coffee', 15000.00, 50),
('Americano Iced', 'Coffee', 12000.00, 40),
('Caffe Latte', 'Coffee', 18000.00, 35),
('Caramel Macchiato', 'Coffee', 20000.00, 30),
('Matcha Latte', 'Non-Coffee', 18000.00, 25),
('Red Velvet Iced', 'Non-Coffee', 17000.00, 25),
('Roti Bakar Coklat Keju', 'Snack', 14000.00, 20),
('Kentang Goreng Original', 'Snack', 12000.00, 30);

-- Data Transaksi Penjualan (7 baris)
INSERT INTO transaksi (id_pelanggan, id_kasir, tanggal_transaksi, metode_bayar, total_bayar) VALUES
(1, 1, '2026-12-20 08:15:00', 'QRIS', 44000.00),
(2, 1, '2026-12-20 09:30:00', 'Tunai', 15000.00),
(3, 3, '2026-12-20 16:10:00', 'E-Wallet', 52000.00),
(4, 3, '2026-12-21 17:05:00', 'QRIS', 30000.00),
(1, 2, '2026-12-22 10:20:00', 'QRIS', 36000.00),
(5, 5, '2026-12-22 20:45:00', 'Tunai', 32000.00),
(6, 4, '2026-12-23 15:50:00', 'E-Wallet', 29000.00);

-- Data Detail Item Transaksi (13 baris - memecah relasi M:N)
INSERT INTO detail_transaksi (id_transaksi, id_produk, jumlah, harga_satuan, subtotal) VALUES
(1, 1, 2, 15000.00, 30000.00),
(1, 7, 1, 14000.00, 14000.00),
(2, 1, 1, 15000.00, 15000.00),
(3, 4, 2, 20000.00, 40000.00),
(3, 8, 1, 12000.00, 12000.00),
(4, 2, 1, 12000.00, 12000.00),
(4, 5, 1, 18000.00, 18000.00),
(5, 3, 2, 18000.00, 36000.00),
(6, 1, 1, 15000.00, 15000.00),
(6, 6, 1, 17000.00, 17000.00),
(7, 6, 1, 17000.00, 17000.00),
(7, 8, 1, 12000.00, 12000.00);

-- =========================================================================
-- 3. QUERY PENGOLAHAN DATA DAN PEMBUATAN LAPORAN (5 VARIASI WAJIB)
-- =========================================================================

-- QUERY 1: Multi-table JOIN (5 tabel sekaligus) untuk Rincian Struk Penjualan Lengkap
SELECT 
    t.id_transaksi AS No_Struk,
    DATE_FORMAT(t.tanggal_transaksi, '%d-%m-%Y %H:%i') AS Waktu,
    p.nama_pelanggan AS Pelanggan,
    k.nama_kasir AS Kasir,
    pr.nama_produk AS Menu,
    dt.jumlah AS Qty,
    dt.harga_satuan AS Harga,
    dt.subtotal AS Subtotal,
    t.metode_bayar AS Pembayaran
FROM detail_transaksi dt
JOIN transaksi t ON dt.id_transaksi = t.id_transaksi
JOIN pelanggan p ON t.id_pelanggan = p.id_pelanggan
JOIN kasir k ON t.id_kasir = k.id_kasir
JOIN produk pr ON dt.id_produk = pr.id_produk
ORDER BY t.id_transaksi ASC, dt.id_detail ASC;

-- QUERY 2: Agregasi (SUM, COUNT) + GROUP BY + HAVING untuk Produk Terlaris (>= 2 item terjual)
SELECT 
    pr.nama_produk AS Nama_Menu,
    pr.kategori AS Kategori,
    COUNT(dt.id_detail) AS Frekuensi_Dipesan,
    SUM(dt.jumlah) AS Total_Porsi_Terjual,
    SUM(dt.subtotal) AS Total_Omzet_Menu
FROM produk pr
JOIN detail_transaksi dt ON pr.id_produk = dt.id_produk
GROUP BY pr.id_produk, pr.nama_produk, pr.kategori
HAVING SUM(dt.jumlah) >= 2
ORDER BY Total_Omzet_Menu DESC;

-- QUERY 3: Agregasi (COUNT, SUM, AVG, MAX) + GROUP BY + ORDER BY untuk Kinerja Kasir & Metode Bayar
SELECT 
    k.nama_kasir AS Nama_Kasir,
    k.shift AS Shift_Kerja,
    t.metode_bayar AS Metode_Bayar,
    COUNT(t.id_transaksi) AS Jumlah_Transaksi,
    AVG(t.total_bayar) AS Rata_Rata_Struk,
    MAX(t.total_bayar) AS Transaksi_Tertinggi,
    SUM(t.total_bayar) AS Total_Pendapatan
FROM kasir k
JOIN transaksi t ON k.id_kasir = t.id_kasir
GROUP BY k.id_kasir, k.nama_kasir, k.shift, t.metode_bayar
ORDER BY Total_Pendapatan DESC;

-- QUERY 4: Subquery untuk Menampilkan Menu Premium (Harga di Atas Rata-Rata Semua Menu)
SELECT 
    id_produk,
    nama_produk,
    kategori,
    harga,
    (SELECT ROUND(AVG(harga), 2) FROM produk) AS rata_rata_harga_menu
FROM produk
WHERE harga > (SELECT AVG(harga) FROM produk)
ORDER BY harga DESC;

-- QUERY 5: Pembuatan VIEW Laporan Harian & Filter Kondisi (WHERE + ORDER BY)
CREATE OR REPLACE VIEW v_laporan_transaksi_titik_kopi AS
SELECT 
    t.id_transaksi,
    DATE(t.tanggal_transaksi) AS tanggal,
    p.nama_pelanggan,
    p.kategori_member,
    k.nama_kasir,
    t.metode_bayar,
    t.total_bayar
FROM transaksi t
JOIN pelanggan p ON t.id_pelanggan = p.id_pelanggan
JOIN kasir k ON t.id_kasir = k.id_kasir;

-- Memanggil VIEW dengan filter kondisi WHERE dan pengurutan ORDER BY
SELECT * FROM v_laporan_transaksi_titik_kopi
WHERE metode_bayar = 'QRIS' AND total_bayar >= 30000
ORDER BY total_bayar DESC;
