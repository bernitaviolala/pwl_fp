-- phpMyAdmin SQL Dump
-- version 5.2.0
-- https://www.phpmyadmin.net/
--
-- Host: localhost:3306
-- Generation Time: Jan 02, 2026 at 03:40 PM
-- Server version: 8.0.30
-- PHP Version: 8.2.29

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `database_apotek_rinjani`
--

DELIMITER $$
--
-- Procedures
--
CREATE DEFINER=`root`@`localhost` PROCEDURE `dokter_by_spesialis` (IN `p_spesialis` VARCHAR(100))   BEGIN
    -- Menampilkan data dokter sesuai spesialisasi yang dipilih
    SELECT
        id_dokter,      -- ID unik dokter
        nama_dokter,    -- Nama lengkap dokter
        nomor,          -- Nomor kontak/telepon
        jadwal_praktek  -- Informasi jadwal praktek
    FROM dokter
    WHERE spesialis = p_spesialis;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_cari_obat` (IN `p_nama` VARCHAR(100))   BEGIN
    -- Menampilkan data obat berdasarkan kemiripan nama
    SELECT id_obat, nama_obat, harga, stok
    FROM obat
    WHERE nama_obat LIKE CONCAT('%', p_nama, '%');
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_hapus_obat` (IN `p_id_obat` INT)   BEGIN
    -- Menghapus data obat dari tabel berdasarkan ID
    DELETE FROM obat
    WHERE id_obat = p_id_obat;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `tambah_dokter` (IN `p_nama` VARCHAR(100), IN `p_nomor` VARCHAR(20), IN `p_spesialis` VARCHAR(100), IN `p_jadwal` VARCHAR(200))   BEGIN
    -- Memasukkan data dokter baru ke dalam tabel dokter
    INSERT INTO dokter
    (nama_dokter, nomor, spesialis, jadwal_praktek)
    VALUES
    (p_nama, p_nomor, p_spesialis, p_jadwal);
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `tambah_kategori_obat` (IN `p_nama_kategori` VARCHAR(100))   BEGIN
    -- Menyimpan data kategori baru ke tabel kategori_obat
    INSERT INTO kategori_obat (nama_kategori)
    VALUES (p_nama_kategori);
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `tambah_stok_obat` (IN `p_id_obat` INT, IN `p_jumlah` INT)   BEGIN
    UPDATE obat
    SET stok = stok + p_jumlah -- Menambahkan stok lama dengan jumlah baru
    WHERE id_obat = p_id_obat; -- Update dilakukan pada obat yang dipilih
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `tampilkan_obat_kategori` (IN `p_id_kategori` INT)   BEGIN
    SELECT
        o.nama_obat,     -- Menampilkan nama obat
        o.harga,         -- Menampilkan harga obat
        o.stok,          -- Menampilkan jumlah stok obat
        k.nama_kategori  -- Menampilkan nama kategori obat
    FROM obat o
    JOIN kategori_obat k 
        ON o.id_kategori = k.id_kategori -- Menghubungkan tabel obat dan kategori
    WHERE o.id_kategori = p_id_kategori; -- Menampilkan obat sesuai kategori yang dipilih
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `tampilkan_obat_stok_rendah` (IN `p_batas` INT)   BEGIN
    SELECT
        nama_obat, -- Nama obat
        stok       -- Jumlah stok
    FROM obat
    WHERE stok < p_batas; -- Filter stok di bawah batas yang ditentukan
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `update_harga_obat` (IN `p_id_obat` INT, IN `p_harga_baru` INT)   BEGIN
    -- Mengubah harga obat sesuai ID obat
    UPDATE obat
    SET harga = p_harga_baru
    WHERE id_obat = p_id_obat;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `update_nomor_hp_user` (IN `p_username` VARCHAR(50), IN `p_nomor_hp` VARCHAR(20))   BEGIN
    UPDATE user
    SET nomor_hp = p_nomor_hp -- Mengganti nomor HP
    WHERE username = p_username; -- Berdasarkan username
END$$

--
-- Functions
--
CREATE DEFINER=`root`@`localhost` FUNCTION `cek_bentuk_obat` (`p_id_obat` INT) RETURNS VARCHAR(50) CHARSET utf8mb4 DETERMINISTIC BEGIN
    -- Variabel untuk menyimpan nama bentuk obat
    DECLARE bentuk_ob VARCHAR(50);

    -- Mengambil nama bentuk obat dari tabel bentuk_obat
    -- berdasarkan relasi id_bentuk pada tabel obat
    SELECT b.nama_bentuk
    INTO bentuk_ob
    FROM obat o
    LEFT JOIN bentuk_obat b ON o.id_bentuk = b.id_bentuk
    WHERE o.id_obat = p_id_obat;

    -- Mengembalikan nilai bentuk obat
    RETURN bentuk_ob;
END$$

CREATE DEFINER=`root`@`localhost` FUNCTION `cek_kategori_obat` (`p_id_obat` INT) RETURNS VARCHAR(100) CHARSET utf8mb4 DETERMINISTIC BEGIN
    -- Variabel untuk menampung nama kategori
    DECLARE nama_kat VARCHAR(100);

    -- Mengambil nama kategori dari tabel kategori_obat
    -- berdasarkan relasi id_kategori pada tabel obat
    SELECT k.nama_kategori
    INTO nama_kat
    FROM obat o
    LEFT JOIN kategori_obat k ON o.id_kategori = k.id_kategori
    WHERE o.id_obat = p_id_obat;

    -- Mengembalikan nilai nama kategori
    RETURN nama_kat;
END$$

CREATE DEFINER=`root`@`localhost` FUNCTION `cek_user_admin` (`p_username` VARCHAR(50)) RETURNS VARCHAR(10) CHARSET utf8mb4 DETERMINISTIC BEGIN
    DECLARE status_role VARCHAR(10); -- Variabel status

    SELECT role -- Mengambil role user
    INTO status_role
    FROM user
    WHERE username = p_username;

    RETURN status_role; -- Mengembalikan role user
END$$

CREATE DEFINER=`root`@`localhost` FUNCTION `fn_harga_obat` (`p_id_obat` INT) RETURNS DECIMAL(10,2) DETERMINISTIC BEGIN
    DECLARE h DECIMAL(10,2);

    SELECT harga
    INTO h
    FROM obat
    WHERE id_obat = p_id_obat;

    RETURN IFNULL(h, 0);
END$$

CREATE DEFINER=`root`@`localhost` FUNCTION `fn_obat_tersedia` (`p_id_obat` INT) RETURNS TINYINT(1) DETERMINISTIC BEGIN
    DECLARE s INT;

    SELECT stok INTO s FROM obat WHERE id_obat = p_id_obat;

    IF s > 0 THEN
        RETURN TRUE;
    ELSE
        RETURN FALSE;
    END IF;
END$$

CREATE DEFINER=`root`@`localhost` FUNCTION `jumlah_berita_admin` () RETURNS INT DETERMINISTIC BEGIN
    DECLARE total INT; -- Variabel untuk menampung hasil perhitungan

    SELECT COUNT(*)
    INTO total
    FROM berita
    WHERE username IN (
        SELECT username
        FROM user
        WHERE role = 'admin'
    );

    RETURN total; -- Mengembalikan total jumlah berita
END$$

CREATE DEFINER=`root`@`localhost` FUNCTION `jumlah_obat_per_bentuk` (`p_id_bentuk` INT) RETURNS INT DETERMINISTIC BEGIN
    DECLARE jumlah INT; -- Variabel untuk menyimpan jumlah obat

    SELECT COUNT(*) -- Menghitung jumlah data obat
    INTO jumlah -- Menyimpan hasil perhitungan ke variabel
    FROM obat
    WHERE id_bentuk = p_id_bentuk; -- Memfilter berdasarkan bentuk obat yang dipilih

    RETURN jumlah; -- Mengembalikan jumlah obat
END$$

CREATE DEFINER=`root`@`localhost` FUNCTION `jumlah_obat_stok_minimum` (`p_batas` INT) RETURNS INT DETERMINISTIC BEGIN
    DECLARE total INT; -- Variabel untuk menyimpan hasil
    SELECT COUNT(*) -- Menghitung jumlah obat
    INTO total
    FROM obat
    WHERE stok < p_batas; -- Stok di bawah batas tertentu
    RETURN total; -- Mengembalikan jumlah obat
END$$

CREATE DEFINER=`root`@`localhost` FUNCTION `total_nilai_stok` () RETURNS BIGINT DETERMINISTIC BEGIN
    DECLARE total BIGINT;

    -- Menghitung total nilai aset (harga dikali stok) seluruh obat
    SELECT SUM(harga * stok)
    INTO total
    FROM obat;

    RETURN total;
END$$

CREATE DEFINER=`root`@`localhost` FUNCTION `total_stok_per_kategori` (`p_id_kategori` INT) RETURNS INT DETERMINISTIC BEGIN
    DECLARE total_stok INT; -- Variabel untuk menyimpan total stok
    SELECT SUM(stok) -- Menjumlahkan stok obat
    INTO total_stok -- Menyimpan hasil penjumlahan ke variabel
    FROM obat
    WHERE id_kategori = p_id_kategori; -- Filter berdasarkan kategori
    RETURN IFNULL(total_stok, 0); -- Mengembalikan total stok, atau 0 jika tidak ada data
END$$

DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `bentuk_obat`
--

CREATE TABLE `bentuk_obat` (
  `id_bentuk` int NOT NULL,
  `nama_bentuk` enum('Tablet','Kapsul','Sirup','Krim','Salep','Gel','Tetes') NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `bentuk_obat`
--

INSERT INTO `bentuk_obat` (`id_bentuk`, `nama_bentuk`) VALUES
(1, 'Tablet'),
(2, 'Kapsul'),
(3, 'Sirup'),
(4, 'Krim'),
(5, 'Salep'),
(6, 'Gel'),
(7, 'Tetes');

-- --------------------------------------------------------

--
-- Table structure for table `berita`
--

CREATE TABLE `berita` (
  `id_berita` int NOT NULL,
  `judul_berita` varchar(200) NOT NULL,
  `isi_berita` text NOT NULL,
  `gambar` varchar(255) DEFAULT NULL,
  `tanggal` date NOT NULL,
  `username` varchar(50) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `berita`
--

INSERT INTO `berita` (`id_berita`, `judul_berita`, `isi_berita`, `gambar`, `tanggal`, `username`) VALUES
(1, 'Tips Mengatasi Demam pada Anak', 'Demam pada anak umum terjadi, berikut cara aman menanganinya...', NULL, '2025-02-01', 'admin_rinjani'),
(2, 'Cara Memilih Obat Batuk yang Tepat', 'Memilih obat batuk harus disesuaikan dengan jenis batuk...', NULL, '2025-02-05', 'mita24'),
(3, 'Manfaat Vitamin C untuk Kekebalan Tubuh', 'Vitamin C berperan penting dalam menjaga daya tahan tubuh...', NULL, '2025-02-10', 'admin_rinjani'),
(4, 'Layanan Apotek Rinjani', 'Apotek Rinjani kini melayani pembelian obat secara online dan offline.', NULL, '2025-03-01', 'admin_rinjani'),
(5, 'Promo Obat Murah', 'Diskon obat hingga 50%', NULL, '2025-12-31', NULL),
(6, 'Promo Obat Akhir Tahun', 'Promo akhir tahun dengan diskon hingga 30% untuk obat tertentu.', NULL, '2026-01-01', 'admin_rinjani');

--
-- Triggers `berita`
--
DELIMITER $$
CREATE TRIGGER `berita_hanya_admin` BEFORE INSERT ON `berita` FOR EACH ROW BEGIN
    DECLARE user_role VARCHAR(20);

    -- Mencari role user berdasarkan username yang sedang mencoba menambah berita
    SELECT role
    INTO user_role
    FROM user
    WHERE username = NEW.username;

    -- Mengecek apakah role-nya bukan 'admin'
    IF user_role <> 'admin' THEN
        -- Menghentikan proses insert dan memunculkan pesan kesalahan
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Hanya admin yang boleh menambahkan berita';
    END IF;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_tanggal_berita_otomatis` BEFORE INSERT ON `berita` FOR EACH ROW BEGIN
    -- Jika kolom tanggal tidak diisi (bernilai NULL) saat proses insert
    IF NEW.tanggal IS NULL THEN
        -- Maka isi kolom tanggal dengan tanggal hari ini secara otomatis
        SET NEW.tanggal = CURDATE();
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `dokter`
--

CREATE TABLE `dokter` (
  `id_dokter` int NOT NULL,
  `nama_dokter` varchar(100) NOT NULL,
  `nomor` varchar(20) DEFAULT NULL,
  `spesialis` varchar(100) DEFAULT NULL,
  `jadwal_praktek` varchar(200) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `dokter`
--

INSERT INTO `dokter` (`id_dokter`, `nama_dokter`, `nomor`, `spesialis`, `jadwal_praktek`) VALUES
(1, 'dr. Rina Oktaviani', '081223344556', 'Dokter Umum', 'Senin - Rabu 08:00 - 12:00'),
(2, 'dr. Budi Santoso', '082188990011', 'Spesialis Anak', 'Selasa - Kamis 09:00 - 13:00'),
(3, 'dr. Maya Pratiwi', '081334455667', 'Spesialis Kulit', 'Jumat 10:00 - 14:00'),
(4, 'Dr. Andi', '08123456789', 'Dokter Anak', 'Senin-Rabu 09.00-12.00');

-- --------------------------------------------------------

--
-- Table structure for table `kategori_obat`
--

CREATE TABLE `kategori_obat` (
  `id_kategori` int NOT NULL,
  `nama_kategori` varchar(100) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `kategori_obat`
--

INSERT INTO `kategori_obat` (`id_kategori`, `nama_kategori`) VALUES
(1, 'Obat Bebas'),
(2, 'Obat Bebas Terbatas'),
(3, 'Obat Keras'),
(4, 'Herbal'),
(5, 'Jamu'),
(6, 'Vitamin');

--
-- Triggers `kategori_obat`
--
DELIMITER $$
CREATE TRIGGER `before_delete_kategori_aktif` BEFORE DELETE ON `kategori_obat` FOR EACH ROW BEGIN
    -- Deklarasi variabel untuk menghitung jumlah obat dalam kategori ini
    DECLARE jumlah_obat INT;

    -- Menghitung berapa banyak obat yang menggunakan id_kategori yang akan dihapus
    SELECT COUNT(*) INTO jumlah_obat 
    FROM obat 
    WHERE id_kategori = OLD.id_kategori;

    -- Jika masih ada obatnya (jumlah lebih dari 0), batalkan penghapusan
    IF jumlah_obat > 0 THEN
        -- Menghentikan proses dan memunculkan pesan kesalahan
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Gagal: Kategori tidak bisa dihapus karena masih digunakan oleh produk obat!';
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `migrations`
--

CREATE TABLE `migrations` (
  `id` int UNSIGNED NOT NULL,
  `migration` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `batch` int NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `obat`
--

CREATE TABLE `obat` (
  `id_obat` int NOT NULL,
  `nama_obat` varchar(150) NOT NULL,
  `harga` int NOT NULL,
  `stok` int NOT NULL,
  `gambar_obat` varchar(255) DEFAULT NULL,
  `deskripsi` text,
  `id_kategori` int DEFAULT NULL,
  `id_bentuk` int DEFAULT NULL,
  `status` varchar(20) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `obat`
--

INSERT INTO `obat` (`id_obat`, `nama_obat`, `harga`, `stok`, `gambar_obat`, `deskripsi`, `id_kategori`, `id_bentuk`, `status`) VALUES
(2, 'Amoxicillin 500mg', 25000, 60, NULL, 'Antibiotik untuk infeksi bakteri.', 3, 2, ''),
(3, 'OBH Sirup 100ml', 18000, 85, NULL, 'Obat batuk hitam untuk meredakan batuk berdahak.', 1, 3, ''),
(4, 'Salep Gentamicin', 14000, 40, NULL, 'Salep antibiotik untuk infeksi kulit.', 3, 5, ''),
(5, 'Minyak Kayu Putih 60ml', 15000, 70, NULL, 'Minyak herbal untuk masuk angin dan kehangatan tubuh.', 4, 7, ''),
(6, 'Gel Lidah Buaya', 22000, 35, NULL, 'Gel herbal untuk meredakan iritasi kulit.', 4, 6, ''),
(7, 'Tetes Mata Insto', 17000, 55, NULL, 'Tetes mata untuk mengurangi iritasi dan kemerahan.', 1, 7, ''),
(8, 'Vitamin C 500mg', 12000, 150, NULL, 'Suplemen untuk meningkatkan daya tahan tubuh.', 2, 1, ''),
(9, 'Tes Obat', 10000, 0, NULL, NULL, NULL, NULL, '');

--
-- Triggers `obat`
--
DELIMITER $$
CREATE TRIGGER `before_delete_obat_stok_ada` BEFORE DELETE ON `obat` FOR EACH ROW BEGIN
    -- OLD.stok mengambil data stok dari baris yang akan dihapus
    -- Mengecek jika stok obat masih lebih dari 0
    IF OLD.stok > 0 THEN
        
        -- Jika stok masih ada, batalkan proses penghapusan dan tampilkan error
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Gagal: Obat tidak boleh dihapus karena stok masih tersedia!';
        
    END IF;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `before_insert_obat_stok` BEFORE INSERT ON `obat` FOR EACH ROW BEGIN
    -- Mengecek apakah nilai stok yang akan dimasukkan kurang dari 0
    IF NEW.stok < 0 THEN
        
        -- Jika stok negatif, maka stok otomatis diubah menjadi 0
        SET NEW.stok = 0;
        
    -- Penutup kondisi IF
    END IF;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `before_update_harga` BEFORE UPDATE ON `obat` FOR EACH ROW BEGIN
    -- Awal blok logika trigger
    -- Mengecek apakah harga baru (NEW.harga) bernilai negatif
    IF NEW.harga < 0 THEN
        
        -- Jika harga baru negatif, kembalikan ke harga lama
        SET NEW.harga = OLD.harga;
        
    END IF;
    -- Akhir kondisi IF
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `cegah_hapus_obat_berstok` BEFORE DELETE ON `obat` FOR EACH ROW -- Menentukan bahwa pengecekan ini dilakukan berulang untuk SETIAP baris data yang mau dihapus
BEGIN
-- Menandai awal dimulainya logika program trigger

    -- Mengecek kondisi: Jika stok pada data lama (OLD.stok) masih lebih besar dari 0
    IF OLD.stok > 0 THEN
        -- Memicu error manual dengan kode standar '45000' (Exception buatan user)
        -- Perintah ini berfungsi untuk MEMBATALKAN proses penghapusan data
        SIGNAL SQLSTATE '45000'
        -- Menuliskan pesan error yang akan tampil di layar pengguna jika penghapusan gagal
        SET MESSAGE_TEXT = 'GAGAL HAPUS: Obat ini masih memiliki stok fisik! Harap nol-kan stok terlebih dahulu sebelum menghapus data.';
    END IF;
    -- Menandai akhir dari blok pengecekan kondisi IF

END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `cek_stok_tidak_minus` BEFORE UPDATE ON `obat` FOR EACH ROW BEGIN
    -- Memeriksa apakah nilai stok baru yang diinputkan kurang dari 0
    IF NEW.stok < 0 THEN
        -- Menghentikan eksekusi dan memunculkan pesan kesalahan
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Stok obat tidak boleh kurang dari 0';
    END IF;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `safety_lock_perubahan_harga` BEFORE UPDATE ON `obat` FOR EACH ROW BEGIN
    -- Mengecek apakah harga baru lebih kecil dari 50% harga lama
    -- Contoh: Jika harga 100.000 diubah jadi 40.000 (turun > 50%), maka trigger aktif
    IF NEW.harga < (OLD.harga * 0.5) THEN
        
        -- Membatalkan update dan memunculkan pesan peringatan
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'WARNING: Penurunan harga terdeteksi lebih dari 50%. Mohon cek kembali apakah Anda salah mengetik nominal harga?';
        
    END IF;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_status_obat_habis` BEFORE UPDATE ON `obat` FOR EACH ROW /* trigger jalan setiap baris data yang diupdate */
BEGIN
    /* jika stok setelah di-update bernilai 0 */
    IF NEW.stok = 0 THEN 
        SET NEW.status = 'HABIS';  /* ubah nilai status menjadi 'HABIS' sebelum disimpan ke database */
    END IF;  /* menutup kondisi if */
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `rekomendasi_obat`
--

CREATE TABLE `rekomendasi_obat` (
  `id_rekomendasi` int NOT NULL,
  `judul` varchar(200) NOT NULL,
  `isi` text NOT NULL,
  `gambar` varchar(255) DEFAULT NULL,
  `username` varchar(50) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `rekomendasi_obat`
--

INSERT INTO `rekomendasi_obat` (`id_rekomendasi`, `judul`, `isi`, `gambar`, `username`) VALUES
(1, 'Rekomendasi Obat Demam Dewasa', 'Untuk demam ringan, Paracetamol dapat digunakan sesuai dosis anjuran.', NULL, 'mita24'),
(2, 'Saran Mengatasi Batuk Berdahak', 'Untuk batuk berdahak, OBH sirup dapat membantu meredakan gejala.', NULL, NULL),
(3, 'Rekomendasi Vitamin Harian', 'Vitamin C cocok digunakan untuk menjaga daya tahan tubuh terutama di musim hujan.', NULL, 'admin_rinjani');

-- --------------------------------------------------------

--
-- Table structure for table `user`
--

CREATE TABLE `user` (
  `username` varchar(50) NOT NULL,
  `password` varchar(255) NOT NULL,
  `role` enum('pasien','admin') NOT NULL DEFAULT 'pasien',
  `email` varchar(100) NOT NULL,
  `nomor_hp` varchar(20) NOT NULL,
  `nama` varchar(100) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `user`
--

INSERT INTO `user` (`username`, `password`, `role`, `email`, `nomor_hp`, `nama`) VALUES
('admin_rinjani', '$2y$12$L.xPOlyDV0wdfZl0os2i0OtTpn73JwItseKvMwybgI3OE464B90WO', 'admin', 'admin@rinjani.com', '081200112233', 'Admin Apotek Rinjani'),
('jejera', '$2y$12$R7AKns1MUPZ6PTUNo.U3H.mMhLmmK7DpMMh7edi1EETHGYXmXLzFG', 'pasien', 'jeje@gmail.com', '987654321', 'jeje'),
('mita24', '$2y$12$sr/SqMpFXZW28jZ449eRK.JdGgE4woBD806Btkn/SXXfV9sM7RbGy', 'pasien', 'mita@gmail.com', '0812999988888', 'Mitashya Calysnagefin');

-- --------------------------------------------------------

--
-- Stand-in structure for view `view_bentuk_obat`
-- (See below for the actual view)
--
CREATE TABLE `view_bentuk_obat` (
`id_bentuk` int
,`jumlah_obat` bigint
,`nama_bentuk` enum('Tablet','Kapsul','Sirup','Krim','Salep','Gel','Tetes')
);

-- --------------------------------------------------------

--
-- Stand-in structure for view `view_berita`
-- (See below for the actual view)
--
CREATE TABLE `view_berita` (
`gambar` varchar(255)
,`id_berita` int
,`isi_berita` text
,`judul_berita` varchar(200)
,`tanggal` date
,`username` varchar(50)
);

-- --------------------------------------------------------

--
-- Stand-in structure for view `view_dokter`
-- (See below for the actual view)
--
CREATE TABLE `view_dokter` (
`id_dokter` int
,`jadwal_praktek` varchar(200)
,`nama_dokter` varchar(100)
,`nomor` varchar(20)
,`spesialis` varchar(100)
);

-- --------------------------------------------------------

--
-- Stand-in structure for view `view_kategori_obat`
-- (See below for the actual view)
--
CREATE TABLE `view_kategori_obat` (
`id_kategori` int
,`jumlah_obat` bigint
,`nama_kategori` varchar(100)
);

-- --------------------------------------------------------

--
-- Stand-in structure for view `view_obat`
-- (See below for the actual view)
--
CREATE TABLE `view_obat` (
`deskripsi` text
,`gambar_obat` varchar(255)
,`harga` int
,`id_bentuk` int
,`id_kategori` int
,`id_obat` int
,`nama_bentuk` enum('Tablet','Kapsul','Sirup','Krim','Salep','Gel','Tetes')
,`nama_kategori` varchar(100)
,`nama_obat` varchar(150)
,`stok` int
);

-- --------------------------------------------------------

--
-- Stand-in structure for view `view_rekomendasi_obat`
-- (See below for the actual view)
--
CREATE TABLE `view_rekomendasi_obat` (
`gambar` varchar(255)
,`id_rekomendasi` int
,`isi` text
,`judul` varchar(200)
,`username` varchar(50)
);

-- --------------------------------------------------------

--
-- Stand-in structure for view `view_user`
-- (See below for the actual view)
--
CREATE TABLE `view_user` (
`email` varchar(100)
,`nama` varchar(100)
,`nomor_hp` varchar(20)
,`password` varchar(255)
,`role` enum('pasien','admin')
,`username` varchar(50)
);

-- --------------------------------------------------------

--
-- Structure for view `view_bentuk_obat`
--
DROP TABLE IF EXISTS `view_bentuk_obat`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `view_bentuk_obat`  AS SELECT `b`.`id_bentuk` AS `id_bentuk`, `b`.`nama_bentuk` AS `nama_bentuk`, count(`o`.`id_obat`) AS `jumlah_obat` FROM (`bentuk_obat` `b` left join `obat` `o` on((`b`.`id_bentuk` = `o`.`id_bentuk`))) GROUP BY `b`.`id_bentuk`, `b`.`nama_bentuk``nama_bentuk`  ;

-- --------------------------------------------------------

--
-- Structure for view `view_berita`
--
DROP TABLE IF EXISTS `view_berita`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `view_berita`  AS SELECT `b`.`id_berita` AS `id_berita`, `b`.`judul_berita` AS `judul_berita`, `b`.`isi_berita` AS `isi_berita`, `b`.`tanggal` AS `tanggal`, `b`.`gambar` AS `gambar`, `u`.`username` AS `username` FROM (`berita` `b` left join `user` `u` on((`b`.`username` = `u`.`username`)))  ;

-- --------------------------------------------------------

--
-- Structure for view `view_dokter`
--
DROP TABLE IF EXISTS `view_dokter`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `view_dokter`  AS SELECT `dokter`.`id_dokter` AS `id_dokter`, `dokter`.`nama_dokter` AS `nama_dokter`, `dokter`.`spesialis` AS `spesialis`, `dokter`.`nomor` AS `nomor`, `dokter`.`jadwal_praktek` AS `jadwal_praktek` FROM `dokter``dokter`  ;

-- --------------------------------------------------------

--
-- Structure for view `view_kategori_obat`
--
DROP TABLE IF EXISTS `view_kategori_obat`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `view_kategori_obat`  AS SELECT `k`.`id_kategori` AS `id_kategori`, `k`.`nama_kategori` AS `nama_kategori`, count(`o`.`id_obat`) AS `jumlah_obat` FROM (`kategori_obat` `k` left join `obat` `o` on((`k`.`id_kategori` = `o`.`id_kategori`))) GROUP BY `k`.`id_kategori`, `k`.`nama_kategori``nama_kategori`  ;

-- --------------------------------------------------------

--
-- Structure for view `view_obat`
--
DROP TABLE IF EXISTS `view_obat`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `view_obat`  AS SELECT `o`.`id_obat` AS `id_obat`, `o`.`nama_obat` AS `nama_obat`, `o`.`harga` AS `harga`, `o`.`stok` AS `stok`, `o`.`gambar_obat` AS `gambar_obat`, `o`.`deskripsi` AS `deskripsi`, `o`.`id_kategori` AS `id_kategori`, `k`.`nama_kategori` AS `nama_kategori`, `o`.`id_bentuk` AS `id_bentuk`, `b`.`nama_bentuk` AS `nama_bentuk` FROM ((`obat` `o` left join `kategori_obat` `k` on((`o`.`id_kategori` = `k`.`id_kategori`))) left join `bentuk_obat` `b` on((`o`.`id_bentuk` = `b`.`id_bentuk`)))  ;

-- --------------------------------------------------------

--
-- Structure for view `view_rekomendasi_obat`
--
DROP TABLE IF EXISTS `view_rekomendasi_obat`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `view_rekomendasi_obat`  AS SELECT `r`.`id_rekomendasi` AS `id_rekomendasi`, `r`.`judul` AS `judul`, `r`.`isi` AS `isi`, `r`.`gambar` AS `gambar`, `u`.`username` AS `username` FROM (`rekomendasi_obat` `r` left join `user` `u` on((`r`.`username` = `u`.`username`)))  ;

-- --------------------------------------------------------

--
-- Structure for view `view_user`
--
DROP TABLE IF EXISTS `view_user`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `view_user`  AS SELECT `user`.`username` AS `username`, `user`.`password` AS `password`, `user`.`nama` AS `nama`, `user`.`email` AS `email`, `user`.`nomor_hp` AS `nomor_hp`, `user`.`role` AS `role` FROM `user``user`  ;

--
-- Indexes for dumped tables
--

--
-- Indexes for table `bentuk_obat`
--
ALTER TABLE `bentuk_obat`
  ADD PRIMARY KEY (`id_bentuk`);

--
-- Indexes for table `berita`
--
ALTER TABLE `berita`
  ADD PRIMARY KEY (`id_berita`),
  ADD KEY `username` (`username`);

--
-- Indexes for table `dokter`
--
ALTER TABLE `dokter`
  ADD PRIMARY KEY (`id_dokter`);

--
-- Indexes for table `kategori_obat`
--
ALTER TABLE `kategori_obat`
  ADD PRIMARY KEY (`id_kategori`);

--
-- Indexes for table `migrations`
--
ALTER TABLE `migrations`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `obat`
--
ALTER TABLE `obat`
  ADD PRIMARY KEY (`id_obat`),
  ADD KEY `id_kategori` (`id_kategori`),
  ADD KEY `id_bentuk` (`id_bentuk`);

--
-- Indexes for table `rekomendasi_obat`
--
ALTER TABLE `rekomendasi_obat`
  ADD PRIMARY KEY (`id_rekomendasi`),
  ADD KEY `username` (`username`);

--
-- Indexes for table `user`
--
ALTER TABLE `user`
  ADD PRIMARY KEY (`username`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `bentuk_obat`
--
ALTER TABLE `bentuk_obat`
  MODIFY `id_bentuk` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT for table `berita`
--
ALTER TABLE `berita`
  MODIFY `id_berita` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT for table `dokter`
--
ALTER TABLE `dokter`
  MODIFY `id_dokter` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `kategori_obat`
--
ALTER TABLE `kategori_obat`
  MODIFY `id_kategori` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT for table `migrations`
--
ALTER TABLE `migrations`
  MODIFY `id` int UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `obat`
--
ALTER TABLE `obat`
  MODIFY `id_obat` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=10;

--
-- AUTO_INCREMENT for table `rekomendasi_obat`
--
ALTER TABLE `rekomendasi_obat`
  MODIFY `id_rekomendasi` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `berita`
--
ALTER TABLE `berita`
  ADD CONSTRAINT `berita_ibfk_1` FOREIGN KEY (`username`) REFERENCES `user` (`username`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Constraints for table `obat`
--
ALTER TABLE `obat`
  ADD CONSTRAINT `obat_ibfk_1` FOREIGN KEY (`id_kategori`) REFERENCES `kategori_obat` (`id_kategori`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `obat_ibfk_2` FOREIGN KEY (`id_bentuk`) REFERENCES `bentuk_obat` (`id_bentuk`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Constraints for table `rekomendasi_obat`
--
ALTER TABLE `rekomendasi_obat`
  ADD CONSTRAINT `rekomendasi_obat_ibfk_1` FOREIGN KEY (`username`) REFERENCES `user` (`username`) ON DELETE SET NULL ON UPDATE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
