# Jeda — Peta Dosis‑ke‑OFF Pribadi untuk Parkinson di Apple Watch

*Product concept dan riset · sumber diakses 30 November 2026 · nama “Jeda” hanyalah nama kerja, belum dicek merek dagangnya*

## Catatan jujur tentang riset ini

- Saya meriset dokumentasi Apple, literatur klinis, App Store, dan publikasi industri. Pencarian umum di Reddit, Hacker News, dan Product Hunt **tidak menghasilkan thread primer yang bisa saya verifikasi**, jadi bukti “suara pengguna” di bawah berasal dari literatur klinis, materi organisasi pasien, dan ulasan App Store, bukan kutipan Reddit. Wawancara langsung menjadi langkah pertama Fase 1.
- Beberapa detail teknis saya ambil dari sumber sekunder (blog, gist) karena halaman Apple tertentu tidak saya buka langsung. Ditandai **\[belum diverifikasi resmi\]**.
- Ide ini **tidak unik secara mutlak**. Apple Watch dan Parkinson sudah punya pemain (StrivePD, PKG). Klaim saya lebih sempit: ada celah pada *estimasi OFF yang berpusat pada dosis obat, personal, berbiaya rendah, dan diproses di perangkat*. Ini hipotesis yang harus dibuktikan, bukan fakta.
- Saya hanya mendalami dua kandidat masalah. Ini bukan survei lengkap semua peluang.

## Proses pemilihan

| Kandidat | Temuan riset | Penilaian |
| --- | --- | --- |
| Pendamping kunjungan dokter (rekam → ringkasan) | Masalahnya nyata: pasien hanya mengingat sekitar 49% rekomendasi dokter tanpa dipancing ([AARP](https://www.aarp.org/health/healthy-living/doctor-patient-study-2018/)). Tetapi pasarnya sudah ramai: AI Doctor Notes (mengklaim transkripsi on-device), Patiently, Kin, Medcorder; Abridge menutup app pasiennya setelah 18 Agustus 2025 ([Kin](https://www.meetkin.com/guides/doctor-visits/abridge-for-patients-alternatives), [AI Doctor Notes](https://aidoctornotes.app/)) | **Ditolak.** Diferensiasi rendah, mudah ditiru, berisiko menjadi pembungkus AI |
| Peta OFF‑time Parkinson | Masalah klinis diakui, alat catat yang ada membebani (diary 30 menit) atau mahal (PKG sekitar £225 per laporan), dan API gerak Apple tidak mencakup bradykinesia | **Dipilih**, dengan risiko validasi dan regulasi yang tinggi |

## A. Executive Summary

- **Nama:** Jeda
- **Tagline:** “Lihat apa yang terjadi di antara dua dosis.”
- **Deskripsi singkat:** App iPhone dan Apple Watch yang menggabungkan jadwal dosis obat dari Apple Health, sinyal gerak pergelangan tangan, dan ketukan label satu‑tap, lalu menyusun *kurva respons dosis pribadi*: kapan obat mulai bekerja, berapa lama baik, dan kapan mulai habis.
- **Konsep inti:** Mengubah keluhan samar “obat saya cepat habis” menjadi peta jam‑ke‑jam yang bisa dibawa ke dokter saraf.
- **Masalah utama:** Fluktuasi ON/OFF pada penyandang Parkinson sulit dijelaskan di ruang periksa singkat, sementara alat objektifnya mahal atau melelahkan.
- **Target pengguna:** Penyandang Parkinson yang sudah minum levodopa dengan fluktuasi, pemilik Apple Watch, dan pendamping (*care partner*) mereka.
- **Mengapa layak dibangun:** Beban penyakit besar dan naik, ada bukti klinis bahwa pemantauan berkelanjutan mengisi celah ini, dan tiga bahan Apple baru bertemu: Medications di HealthKit, sensor Watch, dan model bahasa on‑device untuk merangkum.

## B. Problem Discovery

**Masalah spesifik.** Pada Parkinson, periode “OFF” adalah saat efek obat menurun dan gejala kembali; “ON” adalah saat obat bekerja baik ([Parkinson’s Foundation](https://www.parkinson.org/sites/default/files/documents/Managing-off-time-2024.pdf)). Neurolog menyesuaikan dosis dan waktu minum berdasarkan pola ini, tetapi pola itu terjadi di rumah, bukan di klinik.

**Siapa dan seberapa serius.**

- Studi DEEP (survei lebih dari 600 orang) menemukan wearing‑off bisa muncul dalam 2,5 tahun pertama dan pada sekitar separuh pasien di tahun kelima ([ulasan Empatica](https://www.empatica.com/blog/beyond-the-clinic-using-continuous-monitoring-to-better-manage-off-in-parkinson-s/); angka berasal dari ringkasan mereka atas studi tersebut).
- Protokol studi PKG menyebut sekitar 40% pasien mengalami fluktuasi dan diskinesia setelah 4–6 tahun terapi, dan 70% setelah lebih dari 9 tahun ([ClinicalTrials.gov NCT05251701](https://cdn.clinicaltrials.gov/large-docs/01/NCT05251701/Prot_SAP_000.pdf)).
- Skala: sekitar 11,77 juta orang hidup dengan Parkinson pada 2021 ([GBD 2021](https://www.frontiersin.org/journals/aging-neuroscience/articles/10.3389/fnagi.2024.1498756/full)), diproyeksikan 25,2 juta pada 2050 ([BMJ](https://bmjgroup.com/?p=10446)).

**Bukti celah komunikasi.** Pasien bisa tampak stabil di klinik lalu berjam‑jam kesulitan bangun dari kursi di rumah; cara pasien menjelaskan OFF sering tidak “mendarat” bagi klinisi yang punya waktu singkat ([Empatica](https://www.empatica.com/blog/beyond-the-clinic-using-continuous-monitoring-to-better-manage-off-in-parkinson-s/)).

**Mengapa solusi sekarang belum cukup.**

- Diary Hauser mencatat gejala tiap 30 menit; beban ini bisa mengganggu rutinitas normal (sumber yang sama). Diary kertas rawan “kelelahan mengisi” dan pengisian retrospektif; diary digital terbukti lebih patuh dan akurat dalam satu studi ([Frontiers in Neurology, 2025](https://www.frontiersin.org/journals/neurology/articles/10.3389/fneur.2025.1522721/pdf)).
- API gerak Apple mengukur tremor istirahat 3–7 Hz dan diskinesia koreiform ([dokumentasi Apple](https://developer.apple.com/documentation/coremotion/cmmovementdisordermanager.md)). Tidak ada bradykinesia (kelambatan), padahal itu inti OFF. Sebuah makalah akademik menyatakan hal yang sama tentang sistem Apple Watch ([ResearchGate](https://www.researchgate.net/publication/384771501_Wearable-Enabled_Algorithms_for_the_Estimation_of_Parkinson's_Symptoms_Evaluated_in_a_Continuous_Home_Monitoring_Setting_Using_Inertial_Sensors)).
- PKG (jam tangan klinis) sudah mengukur bradykinesia, tetapi dipakai 6–10 hari atas permintaan klinik dan dihargai sekitar £225 per laporan ([FDA K140086](https://www.accessdata.fda.gov/cdrh_docs/pdf14/K140086.pdf), [Frontiers 2024](https://www.frontiersin.org/journals/neurology/articles/10.3389/fneur.2024.1470928/full)).

**Skenario ilustratif (fiktif).** Pak Hendra, 67 tahun, minum levodopa empat kali sehari. Di klinik ia ditanya, “Kapan obatnya habis?” Ia menjawab, “Kadang sore.” Dokter tidak punya data jam, jadi dosis tidak diubah. Dengan Jeda, ia membawa grafik yang menunjukkan kekakuan hampir selalu mulai 40–60 menit sebelum dosis ketiga.

## C. The Big Idea

Bayangkan pitch kepada investor dan tim pengembang: **PKG adalah jam yang dipinjamkan klinik; Jeda adalah jam yang sudah ada di pergelangan pasien.**

Empat mekanisme:

1. **Jangkar dosis.** Setiap analisis berpusat pada jam minum obat yang dibaca dari Apple Health Medications, bukan pada jam dinding.
2. **Penginderaan senyap.** Apple Watch merekam akselerometer di latar belakang; app mengekstrak fitur gerak (kecepatan, amplitudo, intensitas) tanpa pasien berbuat apa pun.
3. **Label mikro adaptif.** Pasien mengetuk satu tombol (“Lancar / Kaku‑lambat / Gerak berlebih”) hanya saat berguna, misalnya mendekati perkiraan transisi atau saat model ragu. Tujuannya puluhan ketukan per minggu, bukan 48 isian per hari.
4. **Model personal.** Label itu melatih ambang dan pola milik pasien itu sendiri, bukan rata‑rata populasi.
5. **Brief klinik.** Satu halaman “peta OFF” plus pertanyaan untuk neurolog.

**Dasar ilmiah dan batasnya.** Pada 20 pasien, model yang dilatih individual lebih andal daripada model kelompok untuk klasifikasi bradykinesia per menit memakai akselerometer satu pergelangan ([Sensors 2021](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC8659489/)). Namun akurasi per menit di rumah hanya moderat: sebuah studi CNN pada 30 pasien melaporkan sensitivitas/spesifisitas 0,64/0,89 untuk OFF ([PMC7125162](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC7125162/)). Karena itu Jeda **tidak** mengklaim diagnosis per menit; ia mengagregasi pola lintas hari dan minggu, di mana derau per menit lebih bisa ditoleransi.

**Nilai dibanding cara lama:** dari ingatan samar atau diary kertas, menjadi peta berbasis data dengan beban pencatatan rendah, tersimpan di perangkat pasien.

## D. Core Features

### 1. Core MVP

| Fitur | Tujuan dan cara kerja | Teknologi | Prioritas | Dependensi |
| --- | --- | --- | --- | --- |
| **Jangkar Dosis** | Membaca obat dan peristiwa dosis dari Health agar tidak ada pencatatan ganda. Karena data Medications **read‑only** untuk app pihak ketiga ([forum Apple](https://developer.apple.com/forums/thread/803954)), tersedia tombol “sudah minum” internal sebagai cadangan | HealthKit (HKUserAnnotatedMedication, HKMedicationDoseEvent; [WWDC25 sesi 321](https://developer.apple.com/wwdc25/321/)), otorisasi per obat | P0 | iOS 26+; pasien mencatat dosis di Health atau di Jeda |
| **Penginderaan Senyap** | Watch memulai perekaman akselerometer berblok 12 jam; data diambil kemudian, lalu fitur dihitung | CMSensorRecorder: 50 Hz, maksimal 12 jam per perintah, data tersedia 3 hari, tunda hingga sekitar 3 menit ([dokumentasi](https://developer.apple.com/documentation/coremotion/cmsensorrecorder.md), [WWDC15](https://developer.apple.com/videos/play/wwdc2015/705/)) | P0 | App Watch harus menjadwal ulang perekaman; celah data mungkin terjadi |
| **Label Mikro** | Satu ketukan di Watch/komplikasi, dengan batas jumlah prompt harian yang bisa diatur; prompt lebih sering pada minggu‑minggu awal | WidgetKit/komplikasi, SwiftUI watchOS | P0 | Fitur 2 |
| **Linimasa Dosis** | Per dosis: jeda sampai efek (*delayed‑ON*), lama ON, awal wearing‑off, dengan pita ketidakpastian. Dihitung secara deterministik, bukan oleh LLM | Swift, SwiftData/Charts | P0 | Fitur 1–3 |
| **Brief Klinik** | PDF satu halaman dan ringkasan bahasa sederhana, dirender lokal; LLM hanya menyusun kalimat dari angka yang sudah dihitung | PDFKit, Foundation Models (opsional, dengan templat cadangan) | P0 | Fitur 4 |

### 2. Advanced

| Fitur | Tujuan | Teknologi | Prioritas |
| --- | --- | --- | --- |
| Integrasi tremor/diskinesia Apple | Menambah sinyal objektif untuk tremor dan diskinesia | CMMovementDisorderManager; butuh entitlement khusus ([9to5Mac](https://9to5mac.com/2018/06/06/apple-watch-researchkit-parkinsons-movement-disorder-api/), perlu dicek prosesnya sekarang) | P1 |
| Berbagi dengan pendamping | Pendamping melihat ringkasan baca‑saja | CloudKit sharing | P1 |
| Penanda konteks | Tombol cepat untuk makan tinggi protein, tidur buruk, olahraga; menguji korelasi dengan OFF | SwiftData, App Intents | P2 |
| Label suara | “Hei Siri, Jeda: kaku” | App Intents/Shortcuts | P2 |

### 3. Future Innovations

- **Peringatan prediktif** (“OFF kemungkinan dalam sekitar 20 menit”). **Hanya** setelah validasi klinis, karena keliru memberi sinyal bisa menyesatkan.
- Portal klinisi di iPad/Mac untuk meninjau brief.
- Pertukaran data ke rekam medis (FHIR); **\[belum diverifikasi kelayakannya\]**.

Sengaja **tidak** ada: saran mengubah dosis, skor diagnosis, chatbot, atau gamifikasi.

## E. UX dan User Journey

1. **Menemukan.** Lewat rekomendasi neurolog, komunitas pasien, atau pencarian App Store “Parkinson OFF diary Apple Watch”.
2. **Mengunduh dan membuka.** Layar pertama menjelaskan satu janji: “Kami tidak mengubah obat Anda. Kami membantu Anda menjelaskan.”
3. **Onboarding (sekitar 3 menit).** Izin Health untuk obat yang dipilih, izin gerak, pilih pergelangan yang paling terdampak, dan opsional mengundang pendamping.
4. **Pengaturan awal.** Konfirmasi jadwal obat; pilih seberapa sering boleh ditanya.
5. **Menggunakan fitur utama.** Watch bergetar halus 30–45 menit setelah dosis: “Bagaimana sekarang?” Pasien mengetuk **Lancar**. Sore hari, mendekati waktu OFF biasanya, ia mengetuk **Kaku‑lambat**.
6. **Mendapat manfaat.** Setelah sekitar dua minggu, tab Linimasa menampilkan, misalnya, “OFF mulai rata‑rata 50 menit (rentang 35–75) setelah dosis ketiga, 5 dari 7 hari.” Seminggu sebelum jadwal kontrol, app menyiapkan Brief.
7. **Kembali.** Ringkasan mingguan yang tenang, kini lebih akurat karena model belajar dari koreksi.

**Struktur navigasi iPhone:** Hari Ini · Linimasa · Brief · Pendamping · Pengaturan. **Watch:** komplikasi, tiga tombol label besar (cocok untuk tangan bergetar), dan konfirmasi dosis. **Prinsip UI:** huruf besar, area ketuk besar, tanpa notifikasi beruntun, bahasa Indonesia dan Inggris, bahasa yang tidak klinis.

## F. Apple Ecosystem dan Technical Architecture

**Platform utama: watchOS + iOS.** Sensor ada di Watch, dan hanya ekosistem Apple yang memberi kombinasi Medications di HealthKit, CMSensorRecorder, dan API tremor. iPad/Mac cocok kemudian untuk klinisi. visionOS tidak relevan.

| Komponen | Pilihan | Alasan | Lokasi pemrosesan |
| --- | --- | --- | --- |
| Bahasa/UI | Swift, SwiftUI | Standar Apple | Perangkat |
| Data dosis | HealthKit Medications | Menghindari pencatatan ganda | Perangkat; butuh izin per obat |
| Sinyal gerak | CMSensorRecorder (+ metrik jalan HealthKit) | Fitur bradykinesia tidak disediakan Apple | Perangkat |
| Model personal | Mulai dari statistik terhadap baseline pribadi (tanpa model berat); pertimbangkan Core ML yang bisa diperbarui nanti | Sederhana, bisa dijelaskan, cocok untuk tim kecil | Perangkat |
| Ringkasan bahasa | Foundation Models (model sekitar 3 miliar parameter, di perangkat) | Privasi; perlu perangkat yang mendukung Apple Intelligence, disebut iPhone 15 Pro ke atas di sumber sekunder ([DEV](https://dev.to/arshtechpro/apples-foundation-models-framework-run-ai-on-device-with-just-a-few-lines-of-swift-lbp)); dukungan bahasa Indonesia **\[belum diverifikasi\]**; cadangan: templat teks | Perangkat |
| Penyimpanan/sinkron | SwiftData + CloudKit (private & shared database) | Tanpa backend sendiri; **\[verifikasi batasan sinkron\]** | iCloud pengguna |
| Autentikasi | Akun iCloud, tanpa akun baru | Mengurangi data pribadi yang dipegang | Apple |
| Notifikasi | Lokal | Bekerja offline | Perangkat |
| Backend | **Tidak ada di MVP** | Biaya dan risiko privasi lebih rendah | – |

**Mampu penuh di perangkat:** perekaman, fitur, linimasa, brief, label. **Perlu izin/API khusus Apple:** data dosis (per‑obat), tremor/diskinesia (entitlement). **Perlu server (nanti, opsional):** pertukaran data riset atau portal klinisi.

**Keamanan dan privasi:** akselerometer mentah tidak meninggalkan perangkat; hanya fitur turunan yang disinkronkan. Kepatuhan UU PDP Indonesia, GDPR, dan HIPAA tergantung pasar dan **belum saya verifikasi**.

**Batas teknis yang harus diuji lebih awal:** tunda 3 menit (jadi tidak real‑time), perekaman harus dijadwal ulang tiap 12 jam, baterai Watch, dan pemakaian jam di pergelangan yang benar.

## G. Competitive Analysis

| Produk | Platform | Fungsi utama | Kelebihan | Kekurangan | Kesenjangan | Keunggulan Jeda (hipotesis) |
| --- | --- | --- | --- | --- | --- | --- |
| [StrivePD](https://apps.apple.com/us/app/id1275051699) (Rune Labs) | iPhone + Watch | Tremor/diskinesia pasif via API Apple, catatan obat/aktivitas; mengklaim FDA‑cleared untuk pengumpulan data di Watch ([TechCrunch](https://techcrunch.com/2022/06/16/brain-data-startup-rune-labs-gets-fda-clearance-for-apple-watch-based-parkinsons-tracker)) | Gratis, matang, ekosistem klinis | Fokus tremor/diskinesia; satu ulasan App Store melaporkan tremor tidak terekam | Estimasi OFF/bradykinesia berbasis dosis belum saya temukan di listing | Peta berpusat dosis dan label adaptif; **belum diverifikasi** apakah StrivePD menambah ini |
| PKG ([FDA](https://www.accessdata.fda.gov/cdrh_docs/pdf14/K140086.pdf)) | Jam khusus | Skor bradykinesia/diskinesia, laporan klinis | Tervalidasi paling banyak; bukti klinis terkuat ([HTA](https://database.inahta.org/article/31933)) | Pakai 6–10 hari, atas permintaan klinik, sekitar £225 per laporan | Tidak berkelanjutan, tidak dimiliki pasien | Murah, kontinu, milik pasien, tetapi **jauh kurang tervalidasi** |
| Kinesia 360 | Sensor tangan/pergelangan + kaki | Pengukuran motorik di rumah | Korelasi baik untuk beberapa gejala | Perangkat khusus; bukti klinis terbatas menurut HTA | Akses | Memakai perangkat yang sudah dimiliki |
| [Parkinson’s Diary](https://play.google.com/store/apps/details?id=com.ilyas.ilyasapps.parkinsonsdiary&hl=en) | Android (listing yang saya temukan) | Log ON/OFF/obat manual, grafik persen OFF per jam | Sederhana | Manual sepenuhnya | Tanpa sensor | Sinyal pasif mengurangi beban |
| Diary kertas (Hauser, ParkiTrack) | Kertas | Catatan tiap 30 menit | Diterima klinis | Melelahkan, sering diisi belakangan | Kepatuhan | Label adaptif |

Untuk Android/ekosistem lain saya tidak menemukan hal yang setara, tetapi pencarian saya terbatas. **Jangan menyimpulkan “tidak ada kompetitor lain.”**

## H. Business Model dan Monetisasi

- **Target pasar:** penyandang Parkinson dengan fluktuasi dan pemilik Apple Watch. Berapa banyak dari 11,77 juta yang memiliki Apple Watch **tidak saya ketahui**; ini angka yang harus dicari lewat survei.
- **Model:** *freemium* — gratis: pelabelan, linimasa 14 hari, satu brief. Berbayar (langganan): tren jangka panjang, brief tanpa batas, berbagi pendamping. Pola serupa dipakai Parkinson’s Diary (tren jangka panjang dan ekspor PDF/CSV di versi premium, per listing‑nya).
- **Jalur B2B (hipotesis):** klinik saraf atau sponsor studi; PKG menjadi jangkar harga sisi klinik (£225 per laporan). Kemitraan dengan organisasi pasien untuk distribusi.
- **Biaya utama:** pengembang, penasihat neurolog, studi validasi, konsultasi regulasi, keanggotaan Apple Developer. Sinkron iCloud relatif murah karena memakai kuota pengguna.
- **Ketergantungan pihak ketiga:** entitlement Apple untuk API tremor, perubahan HealthKit, Apple Intelligence untuk ringkasan.
- **Angka:** saya sengaja **tidak** membuat proyeksi pendapatan. Titik awal yang jujur: uji bersedia‑membayar dengan 20–30 pasien pada Fase 1–2.

## I. Development Roadmap

| Fase | Target dan pekerjaan | Hasil | Indikator berhasil |
| --- | --- | --- | --- |
| 1. Riset dan validasi | Wawancara 15–20 pasien/pendamping dan 5–8 neurolog; cek entitlement API; konsultasi regulasi awal | Keputusan jalan/tidak | ≥60% pasien menyebut “menjelaskan OFF” sebagai masalah nyata; neurolog bersedia melihat prototipe |
| 2. UI/UX dan prototipe | Prototipe Watch dan Linimasa; uji keterbacaan dengan tangan gemetar | Prototipe interaktif | Pasien menyelesaikan label tanpa bantuan |
| 3. MVP | Fitur P0, pengambilan data uji terbatas | Build TestFlight | Perekaman ≥80% jam terjadwal; app stabil |
| 4. Uji dan validasi | Studi kecil terhadap label klinisi/PKG dengan persetujuan etik; uji kepatuhan 4 minggu | Laporan kesesuaian | Pola OFF terbaca konsisten; kepatuhan label bertahan |
| 5. Rilis App Store | Berkas peninjauan, disclaimer, metodologi dipublikasikan | Rilis terbatas | Lolos peninjauan Pedoman 1.4.1 |
| 6. Iterasi | Pendamping, tremor API, penanda konteks | Rilis berkala | Retensi 12 minggu |

Angka ambang di atas adalah **target usulan saya**, bukan standar yang saya temukan di riset.

## J. Risks, Challenges dan Limitations

| Risiko | Mitigasi |
| --- | --- |
| **Akurasi/validasi.** Akurasi per menit hanya moderat | Hanya tampilkan pola agregat dengan rentang ketidakpastian; validasi terhadap PKG/klinisi sebelum klaim apa pun |
| **Regulasi dan App Review.** Pedoman 1.4.1 memberi pengawasan lebih pada app medis yang bisa memberi data tidak akurat dan meminta pengungkapan metodologi ([forum Apple](https://developer.apple.com/forums/thread/708478)); aturan FDA/BPOM/CE per negara belum saya verifikasi | Posisikan sebagai alat catat dan komunikasi, tanpa diagnosis/saran terapi; konsultasi regulasi di Fase 1; batasi negara rilis |
| **Batas API Apple.** Data Medications read‑only; API tremor butuh entitlement; perekaman terbatas 12 jam dan tertunda | Cadangan pencatatan dosis internal; Jeda tetap bernilai tanpa API tremor |
| **Privasi/keamanan.** Data kesehatan sensitif | Data tetap di perangkat dan iCloud pribadi; tanpa backend di MVP; kebijakan privasi jelas |
| **Persaingan.** StrivePD bisa menambah fitur serupa | Kecepatan, kedekatan dengan komunitas dan klinisi, kualitas label adaptif |
| **Mendapatkan pengguna.** Segmen sempit dan sebagian pasien tidak memakai Watch | Distribusi lewat neurolog dan organisasi pasien; pertimbangkan iPhone‑only (label manual) sebagai pintu masuk |
| **Pengguna menafsirkan grafik sebagai saran dosis.** | Teks eksplisit di UI dan Brief; Brief diarahkan ke diskusi dengan dokter |
| **Ketergantungan eksternal.** Apple Intelligence tidak ada di semua perangkat | Templat teks cadangan |

## K. Impact Measurement

- **Manfaat bagi pengguna:** skor “saya bisa menjelaskan OFF saya kepada dokter” (Likert, sebelum dan sesudah); jumlah kunjungan yang memakai Brief.
- **Metrik produk:** jumlah label per minggu, persentase jam terekam, jumlah brief dibuat dan dibagikan.
- **Perubahan yang diharapkan:** diskusi waktu minum obat lebih konkret; **hasil klinis** (mis. berkurangnya jam OFF) hanya boleh diklaim bila diuji dalam studi, bukan ditebak dari data app.
- **Retensi:** minggu 4 dan minggu 12, serta penggunaan menjelang jadwal kontrol.
- **Menguji apakah masalah selesai:** survei ke neurolog tentang kegunaan Brief dan, pada studi terkontrol, apakah penyesuaian terapi lebih tepat sasaran.
- **Kualitas model:** kesesuaian dengan label pasien dan rujukan klinis (bukan klaim akurasi medis).

## L. Final Verdict

- **Mengapa layak:** masalah klinis nyata, bukti diary yang membebani, dan celah antara jam klinis mahal dan app catat manual.
- **Mengapa sekarang:** Medications di HealthKit baru tersedia sejak iOS 26 (WWDC25); model on‑device memungkinkan ringkasan tanpa kirim data ke cloud; prevalensi naik.
- **Keunggulan terbesar:** memakai perangkat yang sudah ada di pergelangan, berpusat pada dosis, dan privasi di perangkat.
- **Kelemahan terbesar:** belum ada bukti bahwa estimasi dari Apple Watch cukup baik; pesaing kuat dan lebih tervalidasi.
- **Paling sulit diwujudkan:** validasi klinis dan jalur regulasi dengan tim kecil.
- **Yang harus dibuktikan sebelum investasi besar:** (1) kesesuaian pola OFF dengan rujukan klinis pada sampel kecil; (2) pasien mau memberi label 4+ minggu; (3) neurolog menilai Brief berguna; (4) entitlement API dan lolos App Review; (5) kesediaan membayar.

| Aspek | Skor | Alasan |
| --- | --- | --- |
| Impact | 8 | Menyentuh keputusan terapi nyata, tapi dampak klinis belum terbukti |
| Originality | 5 | Ruang Parkinson + Watch sudah diisi; kebaruan ada pada pendekatan, bukan kategori |
| Feasibility | 5 | Teknis bisa untuk MVP; validasi dan regulasi berat |
| Market potential | 6 | Beban penyakit besar, tetapi segmen pemilik Watch tak diketahui |
| Apple ecosystem fit | 8 | HealthKit Medications, sensor Watch, privasi on‑device sangat cocok |

## Daftar Sumber (diakses 30 November 2026)

**Apple dan teknis:** [CMMovementDisorderManager](https://developer.apple.com/documentation/coremotion/cmmovementdisordermanager.md) · [Changelog algoritma](https://developer.apple.com/documentation/coremotion/movement-disorder-algorithm-changelog.md) · [CMSensorRecorder](https://developer.apple.com/documentation/coremotion/cmsensorrecorder.md) · [recordAccelerometer](https://developer.apple.com/tutorials/data/documentation/coremotion/cmsensorrecorder/recordaccelerometer%28forduration:%29.md) · [WWDC15 sesi 705](https://developer.apple.com/videos/play/wwdc2015/705/) · [WWDC25 sesi 321](https://developer.apple.com/wwdc25/321/) · [Forum: Medications read‑only](https://developer.apple.com/forums/thread/803954) · [9to5Mac](https://9to5mac.com/2018/06/06/apple-watch-researchkit-parkinsons-movement-disorder-api/) · [Ringkasan Foundation Models (sekunder)](https://gist.github.com/koher/214301df47eeeb5c426cbcfd72700a8e)

**Klinis dan penelitian:** [Parkinson’s Foundation](https://www.parkinson.org/sites/default/files/documents/Managing-off-time-2024.pdf) · [Empatica](https://www.empatica.com/blog/beyond-the-clinic-using-continuous-monitoring-to-better-manage-off-in-parkinson-s/) · [Frontiers diary 2025](https://www.frontiersin.org/journals/neurology/articles/10.3389/fneur.2025.1522721/pdf) · [Sensors 2021](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC8659489/) · [CNN motor state](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC7125162/) · [PKG protokol](https://cdn.clinicaltrials.gov/large-docs/01/NCT05251701/Prot_SAP_000.pdf) · [GBD 2021](https://www.frontiersin.org/journals/aging-neuroscience/articles/10.3389/fnagi.2024.1498756/full) · [BMJ 2050](https://bmjgroup.com/?p=10446)

**Kompetitor dan pasar:** [StrivePD](https://apps.apple.com/us/app/id1275051699) · [TechCrunch](https://techcrunch.com/2022/06/16/brain-data-startup-rune-labs-gets-fda-clearance-for-apple-watch-based-parkinsons-tracker) · [PKG FDA](https://www.accessdata.fda.gov/cdrh_docs/pdf14/K140086.pdf) · [Frontiers 2024](https://www.frontiersin.org/journals/neurology/articles/10.3389/fneur.2024.1470928/full) · [HTA](https://database.inahta.org/article/31933) · [Parkinson’s Diary](https://play.google.com/store/apps/details?id=com.ilyas.ilyasapps.parkinsonsdiary&hl=en) · [AARP](https://www.aarp.org/health/healthy-living/doctor-patient-study-2018/) · [Kin](https://www.meetkin.com/guides/doctor-visits/abridge-for-patients-alternatives) · [AI Doctor Notes](https://aidoctornotes.app/) · [Forum Pedoman 1.4.1](https://developer.apple.com/forums/thread/708478)
