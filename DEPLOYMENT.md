# Deploy ke InfinityFree

1. Import `database.sql` ke database MySQL dari panel InfinityFree.
2. Salin `database.config.example.php` menjadi `database.config.php`, lalu isi nilai `DB_HOST`, `DB_NAME`, `DB_USER`, dan `DB_PASSWORD` dari panel hosting. Upload file itu ke folder yang sama dengan `index.php`. File konfigurasi ini diabaikan Git agar kredensial tidak ikut ter-commit.
3. Upload `admin_profile.php` bersama file PHP lainnya. Upload folder `images/`, `uploads/perangkat/`, dan `uploads/profil/`. Pastikan PHP dapat menulis ke kedua folder upload jika admin akan mengunggah foto perangkat atau foto profil.
4. Untuk database yang sudah berisi data bawaan, jalankan ulang `database.sql` agar foto proyektor bawaan terisi. Query seed mempertahankan foto perangkat lain yang sudah ada.
5. Setelah deploy, uji halaman utama, pemeriksaan ketersediaan tanggal, lalu login. Semua endpoint memakai konfigurasi database yang sama.

Jika katalog memuat tetapi login atau ketersediaan masih gagal, periksa PHP error log di panel hosting. Detail error tidak ditampilkan ke pengunjung.
