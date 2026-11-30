# Jeda (iPhone-only MVP)

Jeda membantu penyandang Parkinson mencatat kondisi **Lancar (ON)**, **Kaku/lambat (OFF)**, dan **Gerak berlebih** dengan satu ketukan, mengaitkannya dengan jam minum obat dari Apple Health atau pencatatan manual, serta menyusun Brief PDF satu halaman untuk dibawa ke dokter.

Jeda adalah alat catat pribadi. Aplikasi ini tidak mendiagnosis, tidak mendeteksi kondisi secara otomatis, dan tidak menyarankan perubahan obat.

## Cara Build & Uji

- **Xcode:** 27.2+ (iOS 26+ SDK)
- **Dependensi pihak ketiga:** Tidak ada
- **Jaringan:** Tidak ada (seluruh data tersimpan lokal di perangkat lewat SwiftData tanpa iCloud sync)

Menjalankan unit test (`JedaTests`) dan UI test (`JedaUITests`) dari terminal:

```bash
DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer xcodebuild test \
  -project Jeda.xcodeproj -scheme Jeda \
  -destination 'platform=iOS Simulator,name=iPhone 18 Pro' \
  -only-testing:JedaTests -jobs 1

DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer xcodebuild test \
  -project Jeda.xcodeproj -scheme Jeda \
  -destination 'platform=iOS Simulator,name=iPhone 18 Pro' \
  -only-testing:JedaUITests -jobs 1
```

## Izin yang Diminta

1. **Apple Health (`NSHealthShareUsageDescription`):** membaca obat (`HKUserAnnotatedMedication`) dan peristiwa dosis (`HKMedicationDoseEvent`) secara *read-only* dengan otorisasi per obat. Bisa dilewati; app tetap berjalan penuh dengan pencatatan dosis manual.
2. **Notifikasi Lokal (`UNUserNotificationCenter`):** menjadwalkan pengingat setelah dosis beserta 3 tombol aksi (`Lancar`, `Kaku/lambat`, `Gerak berlebih`) yang menghormati batas harian dan jam tenang. Bisa dimatikan kapan saja di Pengaturan.

## Keterbatasan yang Diketahui (PRD Bagian 13)

- Data Medications di HealthKit bersifat *read-only*; pasien harus mencatat dosis di app Kesehatan atau di Jeda.
- Dosis dari Health baru terbaca saat app sempat dibuka atau kembali aktif (*foreground*), sehingga pengingat untuk dosis dari Health bisa tertunda atau terlewat.
- Pengiriman notifikasi bergantung pada izin sistem dan pengaturan Fokus pengguna.
- Aplikasi diposisikan sebagai alat catat/komunikasi pribadi (Pedoman App Review 1.4.1), bukan alat diagnosis.

## Daftar `VERIFY` Terbuka & Uji Perangkat Fisik (PRD Bagian 12 & 14)

1. Uji sinkronisasi `HKUserAnnotatedMedication` & `HKMedicationDoseEvent` dari app Kesehatan di iPhone fisik.
2. Uji ketuk aksi notifikasi dari layar kunci (*lock screen*) dan saat app di latar belakang.
3. Uji perubahan zona waktu dan jam perangkat pada Linimasa.
4. Uji Dynamic Type terbesar dan VoiceOver di perangkat fisik pada layar Hari Ini.
5. Uji bagikan Brief PDF (`Jeda-Brief.pdf`) ke Mail dan Files, serta verifikasi keterbacaan cetak A4.
6. Uji "Hapus Semua Data" di perangkat fisik untuk memastikan seluruh notifikasi lama tidak muncul kembali.
7. Validasi batas ember jam kelompok dosis (`05–10`, `10–15`, `15–19`, `19–05`) dan offset pengingat default (`45` menit) bersama neurolog/pasien.
