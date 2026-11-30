# Rencana MVP Jeda versi iPhone saja (tanpa Apple Watch)

*Tab ini turunan dari tab pertama. Urutan kerja dan estimasi waktu adalah saran saya, bukan hasil riset.*

## Tujuan versi ini

Membuktikan dua hal murah sebelum membeli perangkat atau membangun sensor: (1) pasien mau mencatat kondisi ON/OFF kalau caranya sangat mudah, dan (2) neurolog menganggap halaman ringkasan hasilnya berguna.

Catatan jujur: tanpa sensor, aplikasi ini **tidak mendeteksi** apa pun. Ia hanya merapikan laporan pasien sendiri dan mengaitkannya dengan jam minum obat. Diary digital serupa sudah ada (misalnya [Parkinson’s Diary](https://play.google.com/store/apps/details?id=com.ilyas.ilyasapps.parkinsonsdiary&hl=en) di Android), jadi versi ini adalah **alat uji**, bukan produk final yang unggul.

## Yang dipertahankan dan yang ditunda

| Dipertahankan | Ditunda |
| --- | --- |
| Baca jam minum obat dari Apple Health | Sensor gerak Apple Watch |
| Label ON/OFF satu ketukan | Model personal / estimasi otomatis |
| Linimasa dosis | Ringkasan oleh Foundation Models |
| Brief PDF untuk dokter | Berbagi dengan pendamping (CloudKit) |
| Semua data di perangkat | Backend, akun, notifikasi prediktif |

## Fitur MVP

1. **Jangkar dosis.** Membaca obat dan peristiwa dosis dari Health (butuh iOS 26 ke atas; data Medications hanya bisa dibaca, tidak ditulis, per [forum Apple](https://developer.apple.com/forums/thread/803954) dan [WWDC25](https://developer.apple.com/wwdc25/321/)). Cadangan: tombol “sudah minum” di dalam app untuk pasien yang tidak memakai Health.
2. **Pertanyaan setelah dosis.** Notifikasi lokal beberapa menit setelah dosis, dengan tiga tombol aksi: *Lancar*, *Kaku/lambat*, *Gerak berlebih*. Jumlah per hari bisa dibatasi pasien. Notifikasi dengan tombol aksi adalah fitur standar iOS; detail teknisnya perlu saya atau kamu cek di dokumentasi sebelum dibangun.
3. **Label kapan saja.** Satu layar dengan tiga tombol besar untuk mencatat saat tiba-tiba kaku.
4. **Linimasa dosis.** Grafik per hari: garis waktu dosis dengan blok warna label di antaranya, plus rata-rata “berapa menit setelah dosis kondisi mulai kaku”, lengkap dengan jumlah data yang mendasarinya (misalnya “berdasarkan 9 label”). Dihitung dengan aritmetika biasa, tanpa AI.
5. **Brief klinik.** PDF satu halaman: grafik, angka ringkas, dan dua kalimat teks tetap bahwa ini catatan pasien yang dibawa untuk diskusi dengan dokter, bukan saran pengubahan dosis.

## Urutan kerja (saran, sekitar 8 minggu paruh waktu)

| Minggu | Pekerjaan | Hasil |
| --- | --- | --- |
| 1–2 | Wawancara minimal 5 orang (pasien, pendamping, atau neurolog); tanyakan cara mereka mencatat OFF sekarang dan apa yang dokter minta | Daftar masalah nyata; keputusan lanjut atau berhenti |
| 3 | Rancang layar (kertas atau Figma) lalu layar SwiftUI statis; uji ke 2–3 orang dengan tombol besar | Alur layar disetujui |
| 4–5 | HealthKit baca dosis, penyimpanan lokal (SwiftData), notifikasi dengan tombol aksi | App bisa mencatat label dan dosis |
| 6 | Linimasa (Swift Charts) dan Brief PDF | Satu halaman yang bisa dibawa ke dokter |
| 7 | TestFlight ke 3–5 pengguna nyata selama 1–2 minggu | Data pemakaian dan umpan balik |
| 8 | Evaluasi terhadap kriteria di bawah | Keputusan: lanjut ke Watch, ubah arah, atau berhenti |

## Prasyarat

- Mac dengan Xcode dan iPhone fisik dengan iOS 26 ke atas. Apakah simulator mendukung data Medications **belum saya verifikasi**.
- Akun Apple Developer untuk TestFlight; biaya dan syarat terkini **belum saya verifikasi**, cek di situs Apple.
- Untuk data pasien sungguhan: persetujuan tertulis yang jelas, data hanya di perangkat, dan tidak ada klaim medis di App Store maupun di layar. Pedoman 1.4.1 menyoroti app medis yang bisa memberi data tidak akurat ([forum Apple](https://developer.apple.com/forums/thread/708478)); regulasi untuk Indonesia belum saya telusuri.

## Kriteria lanjut atau berhenti (usulan ambang, bukan standar)

- Lanjut jika sebagian besar pengguna uji masih memberi label di minggu kedua, dan setidaknya beberapa neurolog atau pasien menyebut Brief berguna untuk kunjungan berikutnya.
- Ubah arah jika label jarang diisi: berarti beban pencatatan masih terlalu tinggi dan sensor Watch mungkin memang diperlukan.
- Berhenti jika wawancara minggu 1–2 menunjukkan masalahnya tidak dirasakan sebagai masalah.

## Langkah berikutnya setelah lolos

Baru pada tahap ini kamu butuh Apple Watch: uji apakah gerakan pergelangan tangan bisa menebak label yang sudah terkumpul. Label dari versi iPhone ini menjadi data pembanding yang berharga untuk uji tersebut.
