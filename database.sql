CREATE TABLE IF NOT EXISTS users (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nama VARCHAR(100) NOT NULL,
    profile_image VARCHAR(255),
    username VARCHAR(50) NOT NULL UNIQUE,
    email VARCHAR(120) UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role ENUM('admin', 'petugas', 'peminjam') NOT NULL DEFAULT 'peminjam',
    status ENUM('aktif', 'nonaktif') NOT NULL DEFAULT 'aktif',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS kategori (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nama VARCHAR(100) NOT NULL UNIQUE,
    deskripsi TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS alat (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    kategori_id BIGINT UNSIGNED NOT NULL,
    kode_alat VARCHAR(30) NOT NULL UNIQUE,
    nama VARCHAR(120) NOT NULL,
    deskripsi TEXT,
    gambar VARCHAR(255),
    stok_total INT UNSIGNED NOT NULL DEFAULT 0,
    kondisi ENUM('baik', 'rusak', 'perawatan') NOT NULL DEFAULT 'baik',
    status ENUM('aktif', 'nonaktif') NOT NULL DEFAULT 'aktif',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_alat_kategori
        FOREIGN KEY (kategori_id) REFERENCES kategori(id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    INDEX idx_alat_nama (nama),
    INDEX idx_alat_kategori (kategori_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS peminjaman (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    kode_peminjaman VARCHAR(30) NOT NULL UNIQUE,
    peminjam_id BIGINT UNSIGNED NOT NULL,
    disetujui_oleh BIGINT UNSIGNED,
    tanggal_pengajuan DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    tanggal_rencana_pinjam DATE NOT NULL,
    tanggal_rencana_kembali DATE NOT NULL,
    tanggal_disetujui DATETIME,
    tanggal_diambil DATETIME,
    status ENUM(
        'menunggu_persetujuan',
        'disetujui',
        'ditolak',
        'dipinjam',
        'menunggu_verifikasi_pengembalian',
        'selesai',
        'dibatalkan'
    ) NOT NULL DEFAULT 'menunggu_persetujuan',
    catatan_peminjam TEXT,
    catatan_petugas TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_peminjaman_peminjam
        FOREIGN KEY (peminjam_id) REFERENCES users(id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_peminjaman_petugas
        FOREIGN KEY (disetujui_oleh) REFERENCES users(id)
        ON UPDATE CASCADE ON DELETE SET NULL,
    INDEX idx_peminjaman_peminjam (peminjam_id),
    INDEX idx_peminjaman_status (status),
    INDEX idx_peminjaman_tanggal (tanggal_pengajuan)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS detail_peminjaman (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    peminjaman_id BIGINT UNSIGNED NOT NULL,
    alat_id BIGINT UNSIGNED NOT NULL,
    jumlah INT UNSIGNED NOT NULL,
    catatan TEXT,
    CONSTRAINT fk_detail_peminjaman_header
        FOREIGN KEY (peminjaman_id) REFERENCES peminjaman(id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_detail_peminjaman_alat
        FOREIGN KEY (alat_id) REFERENCES alat(id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT uq_detail_peminjaman_alat UNIQUE (peminjaman_id, alat_id),
    CONSTRAINT chk_detail_jumlah CHECK (jumlah > 0),
    INDEX idx_detail_alat (alat_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS pengembalian (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    peminjaman_id BIGINT UNSIGNED NOT NULL UNIQUE,
    diverifikasi_oleh BIGINT UNSIGNED,
    tanggal_pengajuan DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    tanggal_verifikasi DATETIME,
    status ENUM('menunggu_verifikasi', 'diterima', 'ditolak')
        NOT NULL DEFAULT 'menunggu_verifikasi',
    catatan_peminjam TEXT,
    catatan_petugas TEXT,
    CONSTRAINT fk_pengembalian_peminjaman
        FOREIGN KEY (peminjaman_id) REFERENCES peminjaman(id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_pengembalian_petugas
        FOREIGN KEY (diverifikasi_oleh) REFERENCES users(id)
        ON UPDATE CASCADE ON DELETE SET NULL,
    INDEX idx_pengembalian_status (status)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS log_aktivitas (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT UNSIGNED,
    aktivitas VARCHAR(150) NOT NULL,
    tabel_terkait VARCHAR(64),
    record_id BIGINT UNSIGNED,
    detail TEXT,
    waktu_aktivitas TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_log_aktivitas_user
        FOREIGN KEY (user_id) REFERENCES users(id)
        ON UPDATE CASCADE ON DELETE SET NULL,
    INDEX idx_log_user (user_id),
    INDEX idx_log_waktu (waktu_aktivitas),
    INDEX idx_log_tabel_record (tabel_terkait, record_id)
) ENGINE=InnoDB;

INSERT INTO kategori (nama, deskripsi) VALUES
    ('Komputer', 'Komputer dan perangkat komputasi'),
    ('Jaringan', 'Perangkat jaringan dan konektivitas'),
    ('Periferal', 'Perangkat pendukung komputer'),
    ('Elektronik', 'Perangkat elektronik pendukung')
ON DUPLICATE KEY UPDATE nama = VALUES(nama);

INSERT INTO alat (kategori_id, kode_alat, nama, deskripsi, gambar, stok_total, kondisi, status)
SELECT k.id, seed.kode_alat, seed.nama, seed.deskripsi, seed.gambar, seed.stok_total, 'baik', 'aktif'
FROM (
    SELECT 'Komputer' AS kategori, 'IT-LTP-001' AS kode_alat, 'Laptop ASUS Vivobook' AS nama,
           'Laptop untuk presentasi, desain, dan kebutuhan kerja.' AS deskripsi, 6 AS stok_total, NULL AS gambar
    UNION ALL SELECT 'Komputer', 'IT-PC-001', 'Komputer Desktop', 'Komputer untuk kebutuhan kerja dan laboratorium.', 4, NULL
    UNION ALL SELECT 'Jaringan', 'IT-RT-001', 'Router Wi-Fi', 'Router untuk kebutuhan konektivitas jaringan.', 3, NULL
    UNION ALL SELECT 'Periferal', 'IT-MON-001', 'Monitor LED', 'Monitor untuk komputer desktop.', 5, NULL
    UNION ALL SELECT 'Periferal', 'IT-KBD-001', 'Keyboard USB', 'Keyboard USB untuk komputer desktop.', 8, NULL
    UNION ALL SELECT 'Elektronik', 'IT-PRO-001', 'Proyektor Epson EB-E01', 'Proyektor untuk rapat dan presentasi.', 3, 'images/proyektor.jpg'
) AS seed
INNER JOIN kategori AS k ON k.nama = seed.kategori
ON DUPLICATE KEY UPDATE
    nama = VALUES(nama),
    deskripsi = VALUES(deskripsi),
    gambar = IF(alat.gambar IS NULL OR alat.gambar = '', VALUES(gambar), alat.gambar);
