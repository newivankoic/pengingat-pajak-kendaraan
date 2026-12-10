# Pengingat Pajak Kendaraan — Spesifikasi Desain v2 (T3, Android saja, untuk Gerbang 1)

File: `mockup.html` (pratinjau di browser; font Barlow + Material Symbols via CDN), `mockup.png` (pratinjau 7 layar).
v2 (keputusan Ivanko): target hanya Android lewat APK. Tampilan lebar Chrome, kartu info Chrome, dan perilaku "Pilih file" khusus web dihapus.
Asumsi yang dipakai: target Android saja (APK dipasang di HP); SWDKLLJ tidak kena denda; pembulatan ke rupiah terdekat; jatuh tempo maju 1 tahun setelah bayar.

## 1. Arah desain
Pengguna: Ivanko dan dosen penguji saat demo UAS di HP Android, lalu pemilik 1–3 kendaraan yang membuka aplikasi beberapa kali setahun untuk satu pertanyaan: "kapan bayar, berapa?". Konsep: **plat nomor & tanda jalan**. Nomor polisi selalu tampil sebagai plat (putih, huruf hitam, bingkai ganda, seperti plat pribadi sekarang), jadi kendaraan langsung dikenali tanpa foto. Status memakai tiga warna lalu lintas yang diredam (hijau aman, kuning ≤30 hari, merah terlambat) sebagai garis tepi kartu dan badge, selalu disertai teks. Kepribadian: **lugas, tegas, dapat dipercaya**. Referensi produk nyata: aplikasi SIGNAL/Sambara (pola cek pajak), Google Wallet (kartu objek), notice pajak kertas (rincian PKB, SWDKLLJ, denda). Desain ini tidak meniru logo atau tampilan resmi Samsat; ini aplikasi latihan.

## 2. Token (ThemeData)
| Token | Hex | Pakai | Kontras |
|---|---|---|---|
| bg | #EEF0EE | latar Scaffold | – |
| surface | #FFFFFF | kartu, input, nav | – |
| line / line-2 | #D5DAD7 / #E7EAE8 | border / pemisah | dekoratif |
| ink | #14191C | teks utama | 17.7:1 |
| ink-2 | #434B50 | teks sekunder | 8.9:1 |
| ink-3 | #5E676C | meta, hint | 5.8:1 surface, 5.0:1 bg |
| act | #0D5C63 | tombol utama, tab aktif, fokus (petrol) | 7.7:1, teks putih di atasnya 7.7:1 |
| ok / ok-bg | #2E6A45 / #E2EFE6 | status aman | 5.4:1 |
| due / due-bg / due-bar | #8A5A00 / #FBEFD5 / #D99A1E | ≤30 hari | 5.2:1 (bar dekoratif) |
| late / late-bg | #A3261C / #F8E1DE | terlambat, denda, error | 5.9:1, 7.4:1 di surface |

Tipografi (`google_fonts`): **Barlow Condensed** 600/700 untuk judul layar, judul kartu, plat nomor, angka hitung mundur; **Barlow** 400–700 untuk teks dan nominal (`FontFeature.tabularFigures()`). Skala: 12 / 14 / 16 / 20 / 24 / 28 / 40 (plat besar).
Spasi 4/8 (padding layar 16). Radius hanya **6** (input, tombol, badge) dan **12** (kartu, FAB; sheet atas 16 mengikuti Material). Elevasi: datar dengan border; bayangan hanya FAB, sheet, dialog.
Ikon: Material Symbols Outlined (bawaan Flutter `Icons.*_outlined`), satu set; tab aktif versi filled.
Format: `Rp3.323.000` (`NumberFormat.currency(locale:'id_ID', symbol:'Rp', decimalDigits:0)`), tanggal `15 Des 2026` / `Selasa, 15 Des` (`intl`, locale id_ID).

## 3. Alur & layar
0. **Buka pertama**: layar 08 menjelaskan jadwal pengingat → "Lanjut dan izinkan notifikasi" memicu dialog sistem `POST_NOTIFICATIONS` (Android 13+; Android 12 ke bawah langsung lanjut). Diizinkan → toggle notifikasi menyala → state kosong 07. Ditolak atau "Nanti saja" → toggle mati, snackbar "Pengingat tetap muncul sebagai banner saat aplikasi dibuka." → 07. Layar 08 hanya tampil sekali (flag di penyimpanan lokal).
1. **Tambah kendaraan**: Daftar (atau state kosong) → FAB "Tambah kendaraan" → Form (hasil hitung tampil langsung di bawah) → Simpan → Daftar, kartu baru sesuai status.
2. **Cek & bayar**: Daftar → kartu → Detail (rincian PKB, SWDKLLJ, denda, total) → "Catat pembayaran" (bottom sheet, tanggal bayar default hari ini, denda dihitung ulang dari tanggal itu) → Simpan → jatuh tempo maju 1 tahun, snackbar "Pembayaran D 1834 AFR tersimpan. Jatuh tempo berikutnya 3 Okt 2027."
3. **Pengingat**: notifikasi Android terjadwal *inexact* (sekitar 08.00 pada H-30, H-7, H-1, hari H; tanpa izin exact alarm) → buka Detail. Cadangan bila notifikasi ditolak atau terlambat: banner jatuh tempo di Daftar + tab Pengingat.
4. **Riwayat**: tab Riwayat, filter per plat, dikelompokkan per tahun.

Layar: 01 Daftar · 02 Detail (terlambat) · 03 Form tambah/ubah · 04 Catat pembayaran · 05 Riwayat · 06 Pengingat · 07 Kosong · 08 Izin notifikasi (buka pertama). Navigasi: `NavigationBar` 3 tab (Kendaraan, Pengingat, Riwayat).

## 4. Spesifikasi per layar
**01 Daftar** — judul + tanggal hari ini; **banner jatuh tempo** di atas strip, tampil bila ada kendaraan terlambat atau ≤30 hari (dihitung ulang setiap aplikasi dibuka/kembali ke foreground; cadangan notifikasi sistem): "2 kendaraan perlu dibayar · D 1834 AFR terlambat · B 4721 KJT 5 hari lagi · Lihat" → tab Pengingat (atau langsung Detail bila hanya 1 kendaraan). Tidak bisa ditutup permanen selama kondisinya masih berlaku; strip 3 angka (terlambat / ≤30 hari / aman); kartu diurutkan: terlambat (paling lama dulu), lalu jatuh tempo terdekat. Kartu: plat, badge status ("Terlambat 68 hari" / "5 hari lagi" / "Aman"), baris jenis · kepemilikan · jatuh tempo, total (termasuk denda bila telat, berwarna merah). Tap = Detail; tahan lama = Ubah/Hapus.
**02 Detail** — plat besar, alert status, kartu Rincian bayar dengan rumus tertulis di bawah tiap baris (memudahkan menjelaskan ke dosen): "NJKB Rp150.000.000 × 2%", "2% × PKB × 3 bulan". Kartu Foto STNK (thumbnail, tap = layar penuh dengan pinch-zoom; tombol Ganti/Hapus). Kartu Pembayaran terakhir. Tombol utama menempel di bawah. State jatuh tempo ≤30 hari: alert kuning "Jatuh tempo 5 hari lagi, Selasa 15 Des"; state aman: tanpa alert, baris denda disembunyikan.
**03 Form** — Nomor polisi (auto uppercase, rapikan spasi, validasi pola `^[A-Z]{1,2} \d{1,4} [A-Z]{0,3}$`, error "Format nomor polisi belum benar, contoh B 4721 KJT"; duplikat: "B 4721 KJT sudah terdaftar"). Jenis: segmented Motor/Mobil. NJKB: keyboard angka, format ribuan, wajib > 0 ("NJKB harus lebih dari Rp0"). Kepemilikan: segmented 1 · 1,5% / 2 · 2% / 3+ · 2,5% (tarif ikut tertulis). Tanggal jatuh tempo: date picker. Foto STNK opsional: Ambil foto / Pilih galeri. Pratinjau hitung menempel di bawah form dan berubah saat mengetik.
**04 Catat pembayaran** — `showModalBottomSheet`: tanggal bayar (tidak boleh setelah hari ini, error "Tanggal bayar tidak boleh di masa depan"), rincian ulang, info "Jatuh tempo berikutnya jadi …", tombol Simpan pembayaran. Disimpan: tanggal, PKB, SWDKLLJ, denda, bulan telat, total.
**05 Riwayat** — chip filter plat (scroll horizontal), grup per tahun, baris: plat kecil, tanggal + "Tepat waktu"/"Telat 12 hari", total + denda. Total dibayar per tahun di bawah grup.
**06 Pengingat** — daftar kendaraan dalam jendela 30 hari dan yang terlambat, kotak hitung mundur besar (angka Barlow Condensed). Kartu toggle notifikasi mencerminkan status izin. Bila izin ditolak permanen, toggle membuka setelan aplikasi dengan keterangan "Izin notifikasi ditolak. Pengingat tetap muncul sebagai banner; nyalakan di Setelan > Aplikasi untuk notifikasi."
**07 Kosong** — plat bergaris putus-putus "B ···· ···", judul "Belum ada kendaraan", satu kalimat penjelasan, FAB tetap aksi utama. Riwayat kosong: "Belum ada pembayaran dicatat." Pengingat kosong: "Tidak ada jatuh tempo dalam 30 hari ke depan. Paling dekat: AB 5512 XM, 22 Agu 2027."

## 5. Foto STNK & notifikasi (Android)
- Foto: `image_picker` dengan dua tombol, "Ambil foto" (kamera) dan "Pilih galeri". File disalin ke folder dokumen aplikasi lewat path_provider dan path-nya disimpan. File hilang/gagal dimuat: placeholder + "Foto tidak bisa dibuka. Ganti foto?". Kamera ditolak izinnya: "Izin kamera ditolak. Pakai galeri atau nyalakan di Setelan."
- Notifikasi: flutter_local_notifications, jadwal inexact, izin `POST_NOTIFICATIONS` diminta di layar 08 saat buka pertama (Android 13+), bisa diminta ulang dari tab Pengingat.

## 6. Aksesibilitas
Target sentuh ≥44/48 dp; status tidak hanya warna (selalu ada teks badge); plat dibaca screen reader sebagai "Nomor polisi B 4721 KJT" via `Semantics`; nominal dibaca "335 ribu rupiah"; urutan fokus form atas ke bawah; mendukung text scale 1.3 tanpa terpotong (kartu memakai Wrap). Layar sempit 360 dp tetap muat (strip status dan rincian bayar tidak scroll horizontal).

## 7. Default generik yang dihindari
Tanpa gradient, glassmorphism, atau ilustrasi 3D mobil; identitas visual datang dari plat nomor dan warna status. Tanpa emoji sebagai ikon (Material Symbols satu set). Tanpa Inter/Poppins: Barlow (bernuansa rambu jalan) dengan angka tabular. Semua data contoh dihitung dengan aturan brief dan konsisten (mis. D 1834 AFR: 3.000.000 + 143.000 + 180.000 = 3.323.000; telat 68 hari = 3 bulan). Hanya 2 radius utama dan 2 level elevasi.

## Data contoh (hari ini 10 Des 2026)
| Plat | Jenis | NJKB | Ke- | PKB | SWDKLLJ | Jatuh tempo | Status |
|---|---|---|---|---|---|---|---|
| B 4721 KJT | Motor | 20.000.000 | 1 | 300.000 | 35.000 | 15 Des 2026 | 5 hari lagi, total 335.000 |
| D 1834 AFR | Mobil | 150.000.000 | 2 | 3.000.000 | 143.000 | 3 Okt 2026 | telat 68 hari → denda 3 bln 180.000, total 3.323.000 |
| AB 5512 XM | Motor | 12.500.000 | 3 | 312.500 | 35.000 | 22 Agu 2027 | aman, total 347.500 |
