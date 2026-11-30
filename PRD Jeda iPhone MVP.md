# PRD: Jeda (iPhone-only MVP)

> Dokumen ini ditulis untuk dieksekusi oleh AI agent (coding agent) dengan pengawasan manusia.
> Status: draft v0.1 · Nama "Jeda" adalah nama kerja (merek dagang belum dicek).
> Konteks riset dan alasan produk: lihat dokumen "Jeda — Product Concept" (tab 1 dan tab 2).

---

## 0. Aturan kerja untuk AI agent (baca dulu)

1. **Jangan mengarang API.** Setiap pemakaian HealthKit (Medications), UserNotifications, SwiftData, Swift Charts, dan PDF harus dicocokkan dengan dokumentasi resmi Apple sebelum dipakai. Jika tidak yakin, tulis `// VERIFY:` dan berhenti bertanya, jangan menebak.
2. **Satu milestone per sesi.** Kerjakan sesuai urutan di bagian 11. Jangan melompat ke fitur "Ditunda" (bagian 3).
3. **Tidak ada jaringan.** Jangan menambah SDK analitik, crash reporter pihak ketiga, atau panggilan HTTP. Semua data tinggal di perangkat.
4. **Tidak ada klaim medis.** Semua teks yang tampil ke pengguna harus mengikuti bagian 9 (aturan teks).
5. **Setiap logika perhitungan wajib punya unit test** (bagian 12). Perhitungan tidak boleh memakai LLM.
6. **Tanya manusia** jika ada konflik antar requirement, ada bagian di bagian 14 yang menghalangi pekerjaan, atau kamu perlu mengubah ruang lingkup.
7. Commit kecil dengan pesan jelas. Jangan menyentuh berkas di luar tugas milestone.

---

## 1. Ringkasan produk

**Satu kalimat:** Jeda membantu penyandang Parkinson mencatat kondisi ON/OFF dengan satu ketukan, mengaitkannya dengan jam minum obat dari Apple Health, dan menyusun ringkasan satu halaman untuk dibawa ke dokter.

**Masalah:** Fluktuasi ON/OFF terjadi di rumah, tetapi dokter hanya bertemu pasien sebentar. Pasien sulit menjelaskan *kapan* efek obat habis. Diary kertas melelahkan dan sering diisi belakangan.

**Hipotesis yang diuji MVP ini:**
- H1: Pasien mau mencatat kondisi jika prosesnya sangat mudah (target ≤ 2 ketukan).
- H2: Neurolog atau pasien menganggap ringkasan satu halaman berguna untuk kunjungan.

**Penting:** versi ini **tidak mendeteksi** apa pun. Ia hanya merapikan catatan pasien sendiri. Sensor Apple Watch dan estimasi otomatis ada di luar ruang lingkup (bagian 3).

---

## 2. Pengguna

| Persona | Deskripsi | Kebutuhan utama |
|---|---|---|
| Pasien | Penyandang Parkinson yang minum levodopa dan mengalami fluktuasi; punya iPhone (iOS 26+). Mungkin ada tremor tangan, penglihatan atau ketangkasan terbatas | Mencatat cepat tanpa mengetik; teks besar; tidak membingungkan |
| Pendamping | Keluarga yang membantu pasien (tanpa akun terpisah di MVP; memakai iPhone pasien) | Melihat linimasa dan membagikan PDF ke dokter |
| Neurolog (penerima) | Menerima PDF, tidak memakai app | Halaman satu lembar yang jelas dan jujur tentang jumlah datanya |

---

## 3. Ruang lingkup

### Dalam ruang lingkup (MVP)
1. Membaca obat dan peristiwa dosis dari Apple Health (read-only).
2. Pencatatan dosis manual sebagai cadangan.
3. Label kondisi: **Lancar (ON)**, **Kaku/lambat (OFF)**, **Gerak berlebih**.
4. Pengingat label berupa notifikasi lokal dengan tombol aksi.
5. Linimasa dosis dan statistik sederhana.
6. Brief PDF satu halaman.
7. Ekspor dan hapus semua data.
8. Lokalisasi Indonesia dan Inggris.

### Di luar ruang lingkup (JANGAN dibangun)
- Apple Watch, CMSensorRecorder, Movement Disorder API, sensor gerak apa pun.
- Model ML, estimasi OFF otomatis, prediksi.
- Foundation Models / Apple Intelligence / chatbot.
- CloudKit, akun, backend, berbagi dengan pendamping secara daring.
- Saran dosis, diagnosis, skor penyakit, gamifikasi.
- Integrasi rekam medis (FHIR) dan analitik.

---

## 4. Platform dan teknologi

| Item | Keputusan |
|---|---|
| Platform | iPhone saja |
| OS minimum | iOS 26 (karena API Medications di HealthKit tersedia sejak iOS 26; lihat WWDC25 sesi 321) |
| Bahasa/UI | Swift, SwiftUI |
| Penyimpanan | SwiftData (lokal). **VERIFY:** pastikan konfigurasi tanpa sinkron iCloud |
| Grafik | Swift Charts |
| Notifikasi | UserNotifications (lokal) dengan `UNNotificationAction`. **VERIFY:** perilaku aksi di layar kunci dan di latar belakang |
| PDF | Pilih satu: `ImageRenderer` ke PDF atau `UIGraphicsPDFRenderer`. **VERIFY** hasil di perangkat nyata |
| Health | HealthKit: `HKUserAnnotatedMedication`, `HKMedicationDoseEvent`, otorisasi per obat. Data ini **read-only** (tidak bisa ditulis oleh app pihak ketiga) |
| Pengujian | XCTest untuk logika; XCUITest untuk alur utama |
| Dependensi pihak ketiga | **Tidak ada** |

---

## 5. Model data

Semua entitas disimpan di SwiftData. Nama dapat disesuaikan, tetapi relasi dan semantiknya harus dipertahankan.

**Medication**
- `id: String` (concept identifier dari Health, atau UUID untuk obat manual)
- `displayName: String`
- `source: enum { health, manual }`
- `isTracked: Bool` (default true)
- `isArchived: Bool`

**DoseEvent**
- `id: UUID`
- `healthUUID: UUID?` (untuk dedup dengan Health)
- `medicationId: String`
- `takenAt: Date`
- `scheduledAt: Date?`
- `source: enum { health, manual }`
- `status: enum { taken, skipped }` (hanya `taken` yang dipakai pada statistik)

**StateLabel**
- `id: UUID`
- `createdAt: Date`
- `state: enum { on, off, dyskinesia }`
- `origin: enum { reminder, quick }`
- `doseEventId: UUID?` (dosis terdekat sebelum label; dihitung saat disimpan)
- `minutesSinceDose: Int?`

**AppSettings** (satu baris)
- `promptOffsetMinutes: [Int]` (default `[45]`)
- `maxPromptsPerDay: Int` (default 4)
- `quietHoursStart/End` (default 22:00–07:00)
- `language: enum { system, id, en }`
- `hasAcceptedDisclaimer: Bool`

---

## 6. Persyaratan fungsional

Format: **ID — Persyaratan.** Lalu *Kriteria penerimaan* (AC) yang harus lulus.

### FR-1 Onboarding dan disclaimer
- Layar pertama menjelaskan bahwa Jeda adalah catatan pasien, bukan alat diagnosis atau saran pengobatan, memakai teks wajib dari bagian 9.
- Pengguna harus mengetuk "Saya mengerti" untuk lanjut.
- AC: tanpa persetujuan, tab utama tidak bisa diakses. Persetujuan tersimpan di `AppSettings`.

### FR-2 Izin Health dan sumber dosis
- Setelah onboarding, app meminta otorisasi Health untuk membaca obat (otorisasi per obat).
- Pengguna bisa memilih melewati; app tetap berfungsi dengan dosis manual.
- AC: (a) jika izin diberikan, obat yang dipilih muncul di daftar dan dosis tersinkron; (b) jika ditolak, tidak ada crash dan tampil ajakan memakai pencatatan manual; (c) dosis yang sama tidak masuk dua kali (dedup lewat `healthUUID`).

### FR-3 Sinkron dosis
- Saat app dibuka dan saat kembali aktif, ambil dosis baru dari Health (gunakan pendekatan anchored/incremental sesuai dokumentasi; **VERIFY**).
- Hanya dosis berstatus *taken* yang dihitung pada statistik.
- AC: dosis yang dicatat di app Kesehatan muncul di Jeda saat dibuka (diuji di perangkat nyata, bukan hanya unit test).

### FR-4 Pencatatan dosis manual
- Tombol "Sudah minum obat": pilih obat (atau tambah obat manual), waktu default sekarang, bisa diubah.
- AC: dosis manual muncul di linimasa dengan penanda sumber; bisa diedit/dihapus.

### FR-5 Label cepat
- Layar "Hari Ini" menampilkan tiga tombol besar: **Lancar**, **Kaku/lambat**, **Gerak berlebih**. Satu ketukan menyimpan label dengan waktu sekarang dan memberi umpan balik (haptic + teks konfirmasi "Tercatat").
- Ada tombol "Urungkan" selama 5 detik setelah ketukan.
- AC: label tersimpan dengan `createdAt` benar; `doseEventId` dan `minutesSinceDose` diisi dari dosis *taken* terdekat sebelumnya dalam 8 jam, atau kosong jika tidak ada.

### FR-6 Pengingat label (notifikasi lokal)
- Setelah setiap dosis *taken* terdeteksi/dicatat, jadwalkan notifikasi pada `promptOffsetMinutes` setelah `takenAt`, dengan tiga aksi sesuai FR-5.
- Hormati `maxPromptsPerDay` dan jam tenang.
- Mengetuk aksi pada notifikasi menyimpan label tanpa membuka app (`origin = reminder`).
- AC: (a) notifikasi tidak dijadwalkan di jam tenang atau melebihi batas harian; (b) membatalkan atau mengubah dosis membatalkan notifikasi terkait; (c) pengguna bisa mematikan pengingat di Pengaturan.
- Catatan: dosis dari Health hanya diketahui saat app sempat sinkron. Jika dosis ditemukan terlambat, jangan jadwalkan notifikasi untuk waktu yang sudah lewat. **VERIFY** apakah ada mekanisme latar belakang yang sah; jika tidak, dokumentasikan keterbatasannya di Pengaturan.

### FR-7 Linimasa dosis
- Tampilan per hari (Swift Charts): sumbu waktu 00:00–24:00, penanda dosis, blok/titik warna untuk label.
- Navigasi hari sebelumnya/berikutnya. Warna **tidak** boleh menjadi satu-satunya pembeda (tambahkan bentuk atau teks) untuk aksesibilitas.
- AC: data hari tertentu tampil benar; hari tanpa data menampilkan keadaan kosong yang ramah.

### FR-8 Statistik ringkas
Definisi (wajib diikuti persis):
- **Jendela dosis:** dari `takenAt` sebuah dosis sampai dosis berikutnya dari obat yang sama, maksimum 6 jam.
- **Awal kaku (menit):** untuk satu jendela, selisih menit antara `takenAt` dan label `off` pertama **yang didahului minimal satu label `on` di jendela yang sama**. Jendela tanpa pola itu tidak dihitung.
- **Kelompok dosis:** kelompokkan dosis berdasarkan ember jam (misalnya pagi, siang, sore, malam; batas ditetapkan di konstanta dan diuji).
- **Ringkasan:** per kelompok tampilkan median awal kaku dan jumlah jendela (`n`) yang mendasarinya.
- **Ambang minimum:** jika `n < 3`, tampilkan "Data belum cukup" dan **jangan** tampilkan angka.
- AC: unit test untuk jendela kosong, satu label, label urutan terbalik, dua dosis berdekatan, dan `n` tepat 2 dan 3.

### FR-9 Brief PDF
- Satu halaman A4: judul, rentang tanggal, daftar obat yang dilacak, grafik ringkasan (rata-rata per kelompok dosis atau linimasa terakhir), tabel statistik dengan `n`, dan teks tetap dari bagian 9.
- Bisa dibagikan lewat share sheet.
- AC: PDF terbaca di Files/Mail, teks tidak terpotong pada Dynamic Type default, mengikuti bahasa yang dipilih, dan **tidak** memuat kalimat yang dilarang bagian 9.

### FR-10 Ekspor dan hapus data
- Ekspor semua label dan dosis sebagai CSV (berkas lokal lewat share sheet).
- "Hapus semua data" dengan konfirmasi dua langkah.
- AC: setelah hapus, semua entitas dan notifikasi terjadwal hilang; app kembali ke keadaan onboarding data.

### FR-11 Pengaturan
- Pengingat (on/off, jumlah, offset menit, jam tenang), obat yang dilacak, bahasa, ekspor/hapus, tentang dan disclaimer.

---

## 7. Layar dan navigasi

Tab bar dengan 4 tab:
1. **Hari Ini:** tiga tombol label besar, tombol "Sudah minum obat", daftar dosis dan label hari ini.
2. **Linimasa:** grafik harian + statistik ringkas (FR-7, FR-8).
3. **Brief:** pilih rentang tanggal, pratinjau, bagikan PDF (FR-9).
4. **Pengaturan** (FR-11).

Prinsip UI:
- Target ketuk minimal 60 pt untuk tombol label; mendukung Dynamic Type terbesar; kontras tinggi.
- Tanpa pengetikan untuk alur harian.
- Bahasa sederhana, tidak klinis.
- Tidak ada pop-up beruntun; tidak ada gamifikasi.

---

## 8. Persyaratan non-fungsional

- **Privasi:** semua data lokal; tidak ada jaringan; tidak ada pelacakan. Dokumentasikan akses Health yang diminta dan alasannya di string izin.
- **Offline penuh.**
- **Aksesibilitas:** VoiceOver label di semua kontrol; Dynamic Type; tidak bergantung warna saja.
- **Kinerja:** layar Hari Ini muncul < 1 detik dengan data 90 hari (target usulan).
- **Lokalisasi:** semua string lewat String Catalog (id, en); tanpa string keras di kode.
- **Stabilitas:** tidak crash saat izin ditolak, data kosong, atau zona waktu berubah.

---

## 9. Aturan teks yang tampil ke pengguna

**Teks wajib (disclaimer, versi Indonesia):**
> "Jeda adalah catatan pribadi untuk membantu Anda berdiskusi dengan dokter. Jeda tidak mendiagnosis dan tidak menyarankan perubahan obat. Jangan mengubah jam atau dosis obat tanpa bicara dengan dokter Anda."

**Dilarang** (di UI, PDF, notifikasi, App Store): kata atau kalimat yang menyiratkan diagnosis, deteksi otomatis, akurasi medis, atau saran terapi; contoh "Jeda mendeteksi OFF", "Sebaiknya majukan dosis", "tingkatkan dosis".

**Boleh:** "Berdasarkan 9 catatan Anda…", "Data belum cukup".

Buat satu berkas konstanta teks dan tes sederhana yang memindai string untuk frasa terlarang.

---

## 10. Metrik keberhasilan MVP (untuk uji TestFlight)

Ambang di bawah adalah **usulan**, bukan standar. Diukur secara manual dari wawancara dan ekspor, bukan lewat analitik.

| Hipotesis | Indikator | Usulan ambang |
|---|---|---|
| H1 | Jumlah label per pengguna di minggu ke-2 | Sebagian besar pengguna uji masih mencatat |
| H1 | Persentase pengingat yang direspons | Dicatat; evaluasi kualitatif |
| H2 | Pasien atau neurolog menyatakan PDF berguna | Setidaknya beberapa pernyataan "akan saya bawa ke kunjungan" |
| Kualitas | Kesalahan/crash saat uji | Nol crash yang menghalangi pencatatan |

---

## 11. Milestone (urutan wajib)

| M | Isi | Selesai jika |
|---|---|---|
| M0 | Proyek Xcode, struktur folder, String Catalog, konstanta teks, model SwiftData | Build bersih; unit test model lulus |
| M1 | Onboarding + disclaimer + Pengaturan dasar | FR-1, FR-11 (dasar) lulus |
| M2 | Dosis: Health read + manual + dedup | FR-2, FR-3, FR-4 lulus di perangkat nyata |
| M3 | Label cepat + pengingat notifikasi | FR-5, FR-6 lulus |
| M4 | Linimasa + statistik | FR-7, FR-8 lulus (termasuk semua unit test) |
| M5 | Brief PDF + ekspor/hapus | FR-9, FR-10 lulus |
| M6 | Polesan aksesibilitas, lokalisasi, uji semua skenario bagian 12, siap TestFlight | Semua AC lulus; daftar bagian 14 dilaporkan |

---

## 12. Rencana pengujian

**Unit test (wajib, XCTest):**
- Perhitungan jendela dosis, awal kaku, kelompok dosis, median, ambang `n < 3`.
- Penentuan `doseEventId` dan `minutesSinceDose`.
- Penjadwalan notifikasi: jam tenang, batas harian, pembatalan.
- Dedup dosis Health vs manual.
- Pemindai frasa terlarang.

**UI test (XCUITest):** onboarding → izin ditolak → catat dosis manual → label cepat → buka linimasa → buat PDF.

**Uji manual di perangkat nyata (checklist untuk manusia):**
1. Catat dosis di app Kesehatan lalu buka Jeda; dosis muncul.
2. Notifikasi tiba, ketuk aksi dari layar kunci, label tersimpan.
3. Ubah zona waktu dan jam; linimasa tetap benar.
4. Dynamic Type terbesar dan VoiceOver pada layar Hari Ini.
5. Bagikan PDF ke Mail dan Files; periksa isi.
6. Hapus semua data; notifikasi lama tidak muncul.

---

## 13. Risiko dan batas yang diketahui

- Data Medications di HealthKit hanya bisa dibaca; pasien harus mencatat dosis di Health atau di Jeda.
- Dosis dari Health baru diketahui saat app sempat sinkron, sehingga pengingat bisa tertunda atau terlewat.
- Notifikasi bergantung pada izin dan pengaturan Fokus pengguna.
- App medis dapat ditinjau lebih ketat oleh App Review (Pedoman 1.4.1); posisikan sebagai alat catat/komunikasi dan ikuti bagian 9.
- Regulasi untuk Indonesia (dan negara lain) belum ditelusuri; jangan merilis publik sebelum konsultasi.
- Data pasien sungguhan memerlukan persetujuan tertulis yang jelas untuk uji TestFlight.
- Versi ini adalah alat uji; fitur serupa sudah ada di app diary lain, sehingga diferensiasi baru muncul setelah sensor ditambahkan di tahap berikutnya.

---

## 14. Pertanyaan terbuka (VERIFY, manusia memutuskan)

1. Apakah Medications HealthKit dapat diuji di simulator, atau wajib perangkat fisik?
2. Mekanisme sah untuk mengetahui dosis baru dari Health saat app tidak aktif (agar pengingat tepat waktu)?
3. Batas ember jam untuk kelompok dosis: usulan awal pagi 05–10, siang 10–15, sore 15–19, malam 19–24 (ubah setelah wawancara).
4. Offset pengingat awal: 45 menit setelah dosis hanya usulan; sesuaikan setelah wawancara dengan neurolog.
5. Nama akhir, ikon, dan pemeriksaan merek dagang.
6. Bahasa Indonesia dan Inggris saja, atau ada bahasa lain untuk uji?

---

## 15. Definition of Done (MVP)

- Semua AC di bagian 6 lulus.
- Semua unit test dan UI test hijau.
- Checklist uji manual bagian 12 selesai dan dilaporkan.
- Tidak ada panggilan jaringan; tidak ada dependensi pihak ketiga.
- Tidak ada frasa terlarang (bagian 9).
- README berisi cara build, izin yang diminta, keterbatasan (bagian 13), dan daftar `VERIFY` yang masih terbuka.