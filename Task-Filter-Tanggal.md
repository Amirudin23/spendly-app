# Task-Filter-Tanggal.md — Fitur Filter Transaksi Berdasarkan Rentang Tanggal

Dokumen ini berisi spesifikasi singkat dan daftar pekerjaan untuk fitur **filter transaksi berdasarkan rentang tanggal** di halaman Transaksi.

Fitur ini **melengkapi** `Task-Filter-Pencarian.md` dan sekaligus membuat filter kategori serta pencarian bisa bekerja **lintas bulan**, dengan batas rentang maksimal **4 bulan**.

Baca `AGENTS.md` lebih dulu. Untuk model data dan aturan umum, rujuk `Spec.md` (§4, §5.3). Untuk tampilan, rujuk `Design.md` dan `Task-UI-revisi.md`. Untuk filter kategori dan pencarian, rujuk `Task-Filter-Pencarian.md`. **Jika ada konflik, dokumen ini yang menang untuk fitur rentang tanggal.**

Fitur ini **tidak boleh mengubah** model data Firestore, `firestore.rules`, maupun perilaku Dashboard.

---

## 1. Tujuan

Pengguna bisa melihat transaksi pada rentang tanggal tertentu (misalnya 1 September – 31 Desember 2026) tanpa harus berpindah bulan satu per satu. Pemilihan tanggal memakai **date range picker** bawaan Flutter supaya input pengguna sesedikit mungkin (cukup mengetuk tanggal awal dan akhir).

---

## 2. Perilaku Fitur

### 2.1 Mode tampilan
Halaman Transaksi punya dua mode yang saling menggantikan:

| Mode | Cakupan data | Navigasi waktu |
|---|---|---|
| **Bulanan** (default) | Satu bulan terpilih | `MonthSelector` |
| **Rentang tanggal** | Dari tanggal awal sampai tanggal akhir (inklusif) | Bar rentang tanggal |

- Saat mode rentang aktif, `MonthSelector` **diganti** oleh bar rentang tanggal.
- Menghapus rentang (tombol x di bar) mengembalikan ke mode bulanan, dengan **bulan yang terakhir dilihat sebelumnya**.
- Mode rentang tidak disimpan permanen. Hilang saat aplikasi ditutup, dan di-reset saat logout atau ganti akun.
- **Dashboard tidak terpengaruh** sama sekali oleh mode rentang. Angka dan bulan di Dashboard tetap seperti biasa.

### 2.2 Batas rentang: maksimal 4 bulan
- Tanggal akhir **paling jauh sehari sebelum tanggal yang sama, 4 bulan setelah tanggal awal**.
  - Contoh: mulai 1 Sep 2026 → akhir paling jauh 31 Des 2026. Mulai 15 Sep 2026 → akhir paling jauh 14 Jan 2027.
  - Jika bulan tujuan lebih pendek dari tanggal awal, gunakan tanggal terakhir bulan tujuan sebagai pengganti sebelum dikurangi sehari (contoh: mulai 31 Okt 2026 → 4 bulan kemudian jatuh di Feb 2027 yang tidak punya tanggal 31, gunakan 28 Feb 2027, lalu kurangi sehari menjadi 27 Feb 2027). Tahun kabisat harus benar (contoh Feb 2028).
- Rentang **satu hari saja** (awal = akhir) diperbolehkan.
- Jika rentang yang dipilih **melebihi batas**, rentang **tidak diterapkan**. Munculkan **keterangan** dalam dialog (lihat 2.4), dan pengguna bisa memilih ulang.

### 2.3 Alur pengguna
1. Di header halaman Transaksi ada **tombol tanggal** (ikon kalender), di samping tombol cari dan filter.
2. Menekannya membuka **date range picker** (mode kalender saja, tanpa mode ketik, supaya ringkas). Judul picker menyebut batas: "Pilih rentang tanggal (Maks. 4 Bulan)".
3. Pengguna mengetuk tanggal awal lalu tanggal akhir, lalu menekan **Terapkan**.
4. Jika rentang valid, daftar menampilkan transaksi pada rentang itu, dan `MonthSelector` berganti menjadi bar rentang tanggal.
5. Mengetuk bar rentang membuka picker lagi (terisi rentang saat ini). Tombol x di bar menghapus rentang.

### 2.4 Keterangan saat rentang melebihi 4 bulan
Tampilkan **dialog** (gunakan gaya dialog global) dengan:
- Judul: "Rentang Terlalu Panjang"
- Isi: "Rentang tanggal maksimal 4 bulan. Jika mulai dari {tanggal awal}, pilih sampai paling jauh {batas akhir}." (tanggal ditulis seperti "1 Sep 2026")
- Tombol: **Batal** (outline, kiri) dan **Pilih ulang** (primary, kanan).
- "Pilih Ulang" membuka picker lagi dengan tanggal awal yang sama dan tanggal akhir diisi batas maksimal yang diperbolehkan, sehingga pengguna tinggal memperbaiki. "Batal" menutup dialog dan mempertahankan kondisi sebelumnya (mode bulanan atau rentang lama).

### 2.5 Interaksi dengan filter kategori dan pencarian
Filter kategori dan pencarian (dari `Task-Filter-Pencarian.md`) tetap berlaku dan digabung dengan **AND**, tetapi sekarang bekerja pada **data sumber yang aktif**:
- Mode bulanan → transaksi bulan terpilih.
- Mode rentang → transaksi di seluruh rentang.

Konsekuensinya:
- Pilihan kategori di sheet filter dibangun dari transaksi sumber yang aktif (termasuk kategori yatim di seluruh rentang).
- Hint kolom pencarian berubah menjadi "Cari di rentang tanggal ini" saat mode rentang aktif.
- Pilihan filter kategori dan kata kunci **tidak di-reset** saat berpindah antara mode bulanan dan rentang.
- Tombol "Reset" pada bar kondisi aktif hanya menghapus kategori dan kata kunci, **bukan** rentang tanggal. Rentang tanggal dihapus lewat tombol x pada bar rentang.

### 2.6 Tampilan hasil
- Daftar tetap dikelompokkan per hari (header sudah memuat tahun, contoh "Selasa, 8 Desember 2026"), urut dari terbaru, dengan total bersih harian.
- Saat **mode rentang aktif** (dengan atau tanpa filter/pencarian), tampilkan **kartu ringkasan hasil**: jumlah transaksi, total pemasukan, total pengeluaran untuk seluruh data tersaring.
- Rentang tanpa transaksi sama sekali: empty state "Belum ada transaksi pada rentang ini" / "Coba pilih tanggal lain." / tombol "Ubah tanggal".
- Rentang ada transaksi tetapi hasil filter/pencarian kosong: pakai empty state "Tidak ada transaksi yang cocok" yang sudah ada.
- State loading dan error tetap seperti biasa, karena rentang memuat data lebih banyak.

---

## 3. Keputusan Teknis

1. **Pengambilan data lewat Firestore dengan query rentang tanggal** pada field `date`: `date >= awal` dan `date < akhir + 1 hari`, `orderBy('date', descending: true)`. Ini query satu field yang sama dengan query bulanan, jadi **tidak butuh composite index baru** dan `firestore.rules` tidak berubah.
2. **Perluas repository yang ada**, jangan menulis akses data baru: generalisasikan metode query per bulan menjadi query per rentang `[start, endExclusive)`, lalu jadikan query bulanan kasus khusus yang memanggilnya. Perilaku bulanan tidak boleh berubah.
3. **Batas 4 bulan menjaga biaya baca.** Dengan skala ±100–300 transaksi per bulan, satu rentang maksimal memuat sekitar 1.200 dokumen. Karena itu:
   - Muat data rentang **sekali** saat rentang diterapkan. **Jangan** memuat ulang saat filter kategori atau pencarian berubah (itu penyaringan di sisi aplikasi).
   - Jangan memulai ulang langganan data jika pengguna menerapkan rentang yang sama persis.
   - Hentikan langganan data rentang saat rentang dihapus, saat halaman dibuang, dan saat ganti akun.
4. **Data bulanan dan data rentang dipisah.** Data bulanan yang dipakai Dashboard tidak boleh tergantikan oleh data rentang. Tambahkan sumber data rentang yang terpisah, dan buat getter "sumber aktif" (rentang jika aktif, bulanan jika tidak) yang dipakai oleh daftar transaksi, filter, dan pencarian.
5. **Tanggal dinormalisasi ke 00:00 waktu lokal** (sama dengan cara transaksi disimpan). Batas akhir inklusif dihitung sebagai awal hari berikutnya.
6. Logika aturan rentang (batas 4 bulan, normalisasi, label) ditulis sebagai **fungsi murni** dan diuji.
7. **Date picker memakai `showDateRangePicker` bawaan Flutter.** Dilarang membuat picker kustom atau menambah package picker.
8. **Lokalisasi picker.** Agar nama bulan, hari, dan tombol picker berbahasa Indonesia, `MaterialApp` perlu `locale: Locale('id', 'ID')`, `supportedLocales`, dan `localizationsDelegates` bawaan Flutter. Itu membutuhkan `flutter_localizations` (bagian dari Flutter SDK, bukan package pub eksternal). **Disetujui pemilik proyek** jika belum ada di proyek. Periksa dulu apakah sudah terpasang; jika sudah, jangan ditambah lagi.
9. Ikon tombol tanggal memakai Material Icons bawaan: `Icons.calendar_month_rounded`.

---

## 4. Tampilan (acuan)

Ikuti token theme dan gaya dari `Design.md` serta `Task-UI-revisi.md`. Jangan hardcode warna, font, atau jarak.

| Elemen | Aturan |
|---|---|
| Header halaman Transaksi | Judul di kiri; di kanan tiga tombol ikon berdampingan: tanggal, cari, filter. Jika header terasa sesak, boleh dirapatkan tetapi tiap tombol tetap ≥ 48 dp. |
| Tombol tanggal | `IconButton` `Icons.calendar_month_rounded`, `tooltip: 'Pilih rentang tanggal'`. Berwarna primary saat mode rentang aktif. |
| Bar rentang tanggal | Menggantikan `MonthSelector` saat mode rentang aktif. Bentuk pil seperti `MonthSelector` (radius 21, tinggi 42, latar `#F1F5FB` setara token surface-variant): ikon kalender kecil di kiri, teks rentang di tengah (contoh `1 Sep – 31 Des 2026`), tombol `Icons.close_rounded` di kanan (`tooltip: 'Kembali ke tampilan bulanan'`). Mengetuk area teks membuka picker. |
| Format label rentang | Tahun sama: `1 Sep – 31 Des 2026`. Beda tahun: `28 Des 2026 – 5 Jan 2027`. Satu hari: `8 Des 2026`. Format tanggal memakai locale `id_ID`. |
| Date range picker | Mode `calendarOnly`. Warna mengikuti theme (header dan pemilihan memakai primary, bagian tengah rentang memakai primary dengan transparansi rendah). Atur lewat `DatePickerThemeData` di `app_theme.dart`, bukan per pemanggilan. |
| Dialog batas rentang | Gaya dialog global (lihat `Task-UI-revisi.md` R7.3 – R7.5). |
| Ringkasan hasil | Kartu yang sama dengan di `Task-Filter-Pencarian.md` (jumlah transaksi, pemasukan, pengeluaran). |

### Teks (Bahasa Indonesia)
- Tooltip tombol: "Pilih rentang tanggal"
- Picker: `helpText` "Pilih rentang tanggal (maks. 4 bulan)", `cancelText` "Batal", `confirmText` dan `saveText` "Terapkan"
- Dialog batas: judul "Rentang terlalu panjang", isi "Rentang tanggal maksimal 4 bulan. Jika mulai dari {tanggal awal}, pilih sampai paling jauh {batas akhir}.", tombol "Batal" dan "Pilih ulang"
- Bar rentang (tooltip tombol x): "Kembali ke tampilan bulanan"
- Hint pencarian saat mode rentang: "Cari di rentang tanggal ini"
- Empty state rentang kosong: "Belum ada transaksi pada rentang ini" / "Coba pilih tanggal lain." / tombol "Ubah tanggal"

---

## 5. Daftar Pekerjaan

Kerjakan berurutan. Setelah tiap task: `flutter analyze` bersih, lalu centang `[x]`.

**Prasyarat:** `Task-Filter-Pencarian.md` fase F1 – F5 sudah selesai (filter kategori dan pencarian berfungsi di mode bulanan).

### Fase D0 — Persiapan

- [x] **D0.1** Periksa konfigurasi `MaterialApp`: apakah sudah memakai `localizationsDelegates` dan locale Indonesia. Jika belum, tambahkan `flutter_localizations` (SDK) di `pubspec.yaml`, lalu atur `locale`, `supportedLocales`, dan `localizationsDelegates` (`GlobalMaterialLocalizations.delegate`, `GlobalWidgetsLocalizations.delegate`, `GlobalCupertinoLocalizations.delegate`). Pastikan `initializeDateFormatting('id_ID')` sudah dipanggil (seharusnya sudah, lihat T0.6). Jangan menambah dependency lain.
- [x] **D0.2** Tambahkan konstanta di `core/constants/` untuk maksimal range `maxRangeMonths = 4`. Tidak ada angka mentah di widget.

### Fase D1 — Logika (fungsi murni)

- [x] **D1.1** Fungsi `normalizeRange(DateTimeRange)`: awal dan akhir dinormalisasi ke 00:00 waktu lokal.
- [x] **D1.2** Fungsi `maxRangeEnd(DateTime start)` sesuai bagian 2.2 (4 bulan kemudian, disesuaikan akhir bulan, dikurangi sehari).
- [x] **D1.3** Fungsi `validateRange(DateTimeRange)` yang mengembalikan hasil valid atau "terlalu panjang" beserta `maxRangeEnd`-nya. Rentang dengan awal setelah akhir dianggap tidak valid dan tidak boleh sampai ke UI (picker sudah mencegahnya, tetapi fungsi tetap aman).
- [x] **D1.4** Fungsi batas query: dari rentang yang sudah dinormalisasi hasilkan `start` dan `endExclusive` (akhir + 1 hari).
- [x] **D1.5** Fungsi label rentang sesuai bagian 4 (satu hari, tahun sama, beda tahun) dengan locale `id_ID`.
- [x] **D1.6** Unit test untuk D1.1 – D1.5. Minimal mencakup: tepat 4 bulan valid (1 Sep – 31 Des); lebih satu hari tidak valid (1 Sep – 1 Jan); mulai tanggal 15 (15 Sep – 14 Jan valid, 15 Jan tidak valid); mulai 31 Okt (batas 27 Feb 2027); tahun kabisat (mulai 31 Okt 2027 menuju Feb 2028); lintas tahun; satu hari; batas query inklusif akhir; label ketiga bentuk.

### Fase D2 — Data

- [x] **D2.1** Generalisasikan query transaksi di `TransactionRepository` menjadi query rentang `[start, endExclusive)` (stream), urut `date` menurun. Jadikan query bulanan memanggil versi rentang itu. Tidak ada perubahan perilaku untuk mode bulanan.
- [x] **D2.2** Pastikan query tetap hanya memakai field `date` (tanpa tambahan `where` pada field lain) sehingga tidak butuh composite index. Tidak ada perubahan di `firestore.rules`.

### Fase D3 — State

- [x] **D3.1** Tambahkan state `DateTimeRange? dateRange` ke provider transaksi (atau provider kecil terpisah jika lebih bersih, konsisten dengan keputusan di `Task-Filter-Pencarian.md` F2), dengan aksi `applyDateRange(DateTimeRange)` dan `clearDateRange()`. `applyDateRange` memanggil validasi D1.3 dan **menolak** rentang yang tidak valid.
- [x] **D3.2** Tambahkan sumber data rentang yang **terpisah** dari data bulanan (`rangeTransactions`, beserta status loading dan error). Mulai langganan saat rentang diterapkan, hentikan saat rentang dihapus, saat provider dibuang, dan saat ganti akun. Jangan mulai ulang jika rentangnya sama persis.
- [x] **D3.3** Buat getter "sumber aktif": `rangeTransactions` jika `dateRange != null`, selain itu data bulanan. Ubah `filteredTransactions` (dari `Task-Filter-Pencarian.md` F2.2) agar diturunkan dari sumber aktif ini. **Data bulanan yang dipakai Dashboard tidak boleh berubah.**
- [x] **D3.4** Pastikan `dateRange` **di-reset saat logout atau ganti akun** (ikuti mekanisme reset yang sama dengan filter), tetapi **tidak** di-reset saat pengguna berpindah tab. Pilihan kategori dan kata kunci tidak di-reset saat berganti mode.
- [x] **D3.5** Perbarui pembangunan pilihan filter kategori agar memakai sumber aktif (bukan selalu data bulanan).

### Fase D4 — Date Range Picker

- [x] **D4.1** Atur `DatePickerThemeData` di `app_theme.dart` agar picker mengikuti palet (primary, radius, teks) di light dan dark mode.
- [x] **D4.2** Buat fungsi pembantu reusable `showTransactionDateRangePicker(context, {initialRange})` (di `features/transactions/presentation/`): memanggil `showDateRangePicker` dengan `initialEntryMode: DatePickerEntryMode.calendarOnly`, `firstDate` dan `lastDate` dari konstanta D0.2, teks Indonesia sesuai bagian 4, dan `initialDateRange` (rentang aktif jika ada, selain itu rentang bulan yang sedang dilihat). Mengembalikan rentang yang sudah dinormalisasi, atau `null` jika dibatalkan.
- [x] **D4.3** Buat alur validasi: jika hasil picker tidak valid (D1.3), tampilkan **dialog keterangan** sesuai bagian 2.4. "Pilih ulang" membuka picker lagi dengan awal yang sama dan akhir = batas maksimal. "Batal" tidak mengubah apa pun. Gunakan widget aksi dialog yang sudah ada (satu baris, Batal outline dan aksi primary).

### Fase D5 — Integrasi di Halaman Transaksi

- [x] **D5.1** Tambahkan tombol tanggal di header (bersama tombol cari dan filter), berwarna primary saat mode rentang aktif.
- [x] **D5.2** Buat widget `DateRangeBar` (di `features/transactions/presentation/`) sesuai bagian 4: ikon, label rentang, tombol x. Saat mode rentang aktif, tampilkan bar ini **menggantikan** `MonthSelector`. Mengetuk teks membuka picker, tombol x memanggil `clearDateRange()`.
- [x] **D5.3** Perbarui hint kolom pencarian saat mode rentang aktif ("Cari di rentang tanggal ini").
- [x] **D5.4** Pastikan daftar, grouping per hari, total harian, dan filter/pencarian memakai sumber aktif. Tampilkan kartu ringkasan hasil saat mode rentang aktif.
- [x] **D5.5** Tambahkan empty state "rentang kosong" dengan tombol "Ubah tanggal", dan pastikan state loading dan error untuk data rentang tampil dengan benar.
- [x] **D5.6** Pastikan urutan susunan dari atas: header, bar rentang atau month selector, kolom pencarian (bila terbuka), bar kondisi aktif, ringkasan hasil, daftar. FAB tidak menutupi item terakhir.

### Fase D6 — Verifikasi

- [ ] **D6.1** Skenario manual: (a) pilih rentang 1 bulan; (b) pilih tepat 4 bulan (valid); (c) pilih rentang lebih dari 4 bulan, dialog muncul dan "Pilih ulang" bekerja; (d) pilih satu hari; (e) rentang lintas tahun; (f) rentang kosong; (g) hapus rentang dengan x, kembali ke bulan terakhir dilihat; (h) kategori dan pencarian di dalam rentang; (i) tambah, ubah, hapus transaksi saat mode rentang aktif, daftar ikut berubah; (j) logout lalu login, rentang kosong lagi.
- [ ] **D6.2** Cek **Dashboard tidak berubah** saat mode rentang aktif.
- [ ] **D6.3** Cek jumlah pembacaan data: mengubah filter kategori atau kata kunci di mode rentang **tidak** memicu pengambilan data baru dari Firestore. Laporkan cara pengecekannya.
- [ ] **D6.4** Cek picker berbahasa Indonesia (nama bulan, hari, tombol), tampilan di light dan dark mode, font sistem diperbesar, aksesibilitas (tooltip, area sentuh ≥ 48 dp), serta `flutter analyze` dan semua unit test bersih.
- [ ] **D6.5** Audit hardcode di file yang diubah: tidak ada `Color(0x`, `Colors.` (selain `transparent`), `fontSize:`, atau `EdgeInsets` bernilai mentah.

### Fase D7 — Sinkronisasi Dokumen

Khusus task ini, agent **diizinkan** mengubah `Spec.md`, `Design.md`, `Task.md`, dan `Task-Filter-Pencarian.md` **hanya pada bagian yang disebut**.

- [x] **D7.1** `Spec.md` §2: catat `flutter_localizations` (SDK) jika ditambahkan pada D0.1. §5.3: tambahkan poin "Filter rentang tanggal (maksimal 4 bulan, date range picker, berlaku bersama filter kategori dan pencarian, tidak memengaruhi Dashboard)".
- [x] **D7.2** `Design.md` §6.3: tambahkan tombol tanggal, bar rentang tanggal, dialog batas rentang, dan empty state rentang kosong.
- [x] **D7.3** `Task-Filter-Pencarian.md`: pada §2.1 ("Cakupan") dan §7 ("Di luar scope"), tambahkan keterangan bahwa pencarian/filter lintas bulan tersedia lewat rentang tanggal hingga 4 bulan (lihat `Task-Filter-Tanggal.md`). Jangan mengubah bagian lain.
- [x] **D7.4** `Task.md`: tambahkan catatan di backlog bahwa filter rentang tanggal selesai (lihat `Task-Filter-Tanggal.md`).

---

## 6. Kriteria Selesai Fitur

- Tombol tanggal di header membuka date range picker (kalender saja, berbahasa Indonesia).
- Rentang sampai 4 bulan diterima dan menampilkan transaksi di rentang itu, dengan bar rentang menggantikan month selector.
- Rentang lebih dari 4 bulan **tidak diterapkan** dan memunculkan dialog keterangan beserta batas akhir yang diperbolehkan, dengan opsi "Pilih ulang".
- Filter kategori dan pencarian bekerja di dalam rentang (AND), dan perubahan keduanya tidak memicu pembacaan Firestore baru.
- Menghapus rentang mengembalikan ke bulan yang terakhir dilihat. Rentang hilang saat logout atau ganti akun.
- Dashboard, `firestore.rules`, dan struktur index tidak berubah.
- Unit test aturan rentang lulus (termasuk kasus akhir bulan dan tahun kabisat), `flutter analyze` bersih, tampilan baik di light dan dark mode.

## 7. Di Luar Scope

- Rentang lebih dari 4 bulan, atau pencarian seluruh riwayat tanpa batas.
- Pilihan cepat (preset seperti "30 hari terakhir", "Bulan lalu", "Tahun ini").
- Picker tanggal kustom atau mode ketik tanggal manual.
- Menyimpan rentang tanggal secara permanen atau menyinkronkannya antar perangkat.
- Menerapkan rentang tanggal ke Dashboard.
- Mengubah struktur data, rules, atau index Firestore.

## 8. Format Laporan

Setelah selesai, beri ringkasan sesuai `AGENTS.md` §9. Sebutkan juga: apakah `flutter_localizations` ditambahkan, bagaimana data bulanan dan data rentang dipisahkan, cara memastikan perubahan filter/pencarian tidak memicu pembacaan Firestore, dan hal yang butuh keputusan pemilik proyek.
