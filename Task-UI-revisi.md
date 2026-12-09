# Task-UI-revisi.md — Revisi UI/UX Spendly

Dokumen ini berisi perbaikan tampilan atas hasil implementasi yang sudah berjalan.
Ini hanya **perubahan tampilan**. Jangan mengubah logika bisnis, model data, repository, atau rules Firestore.

Baca `AGENTS.md` lebih dulu. Rujukan desain ada di `Design.md`, **kecuali** bagian yang diubah oleh dokumen ini (dokumen ini yang menang jika bertentangan).

---

## Cara Kerja

- Kerjakan **berurutan per fase** (R0 → R1 → ... → R9). Fase R0 dan R7 sengaja di depan karena banyak halaman bergantung padanya.
- Satu sesi boleh mengerjakan satu fase atau beberapa task kecil yang saling terkait.
- Cari file dengan search (`rg`), jangan membaca seluruh repo. Nama file di bawah hanya perkiraan berdasarkan struktur di `Spec.md` §3.
- Perubahan yang berlaku untuk semua halaman **dilakukan di satu tempat** (theme atau widget reusable di `core/`), bukan disalin ke tiap halaman.
- Warna, font, dan jarak tetap lewat token theme. Dilarang hardcode `Color(0x...)` atau `Colors.xxx` di widget fitur (satu-satunya pengecualian: warna putih untuk teks/ikon di atas latar primary, gunakan `colorScheme.onPrimary`, bukan `Colors.white`).
- Setiap task selesai: jalankan `flutter analyze`, cek light dan dark mode, lalu centang `[x]`.

---

## Keputusan Pemilik Proyek (berlaku untuk dokumen ini)

1. **`flutter_svg` disetujui** sebagai dependency tambahan, khusus untuk menampilkan ikon SVG. Ini pengecualian dari daftar dependency di `Spec.md` §2. Tidak ada dependency lain yang boleh ditambah.
2. **Lokasi ikon: `assets/icons/`** (bukan `assets/icon/`). Isinya:
   `ic_dashboard.svg`, `ic_dashboard_filled.svg`, `ic_transaction.svg`, `ic_transaction_filled.svg`, `ic_settings.svg`, `ic_settings_filled.svg`, `ic_income.svg`, `ic_expense.svg`, `ic_category.svg`, `ic_import.svg`, `ic_logout.svg`, `ic_profile.svg`.
3. Semua SVG memakai `currentColor`, jadi warnanya diatur dari Flutter (lihat R0.3).
4. Ikon yang tidak ada di folder itu (panah kembali, gembok, tambah) tetap memakai Material Icons bawaan.

---

## Fase R0 — Fondasi Ikon SVG

- [x] 👤 **R0.1** Pastikan folder `assets/icons/` berisi 12 file SVG di atas.
- [x] **R0.2** Tambahkan `flutter_svg` dengan `flutter pub add flutter_svg`, lalu daftarkan folder aset di `pubspec.yaml` (`assets: - assets/icons/`). Jangan menambah dependency lain.
- [x] **R0.3** Buat `core/constants/app_icons.dart` berisi konstanta path ikon (satu konstanta per file SVG), supaya tidak ada string path yang tersebar di widget.
- [x] **R0.4** Buat widget reusable `core/widgets/app_svg_icon.dart` (`AppSvgIcon`):
  - Parameter: `asset`, `size` (default 24), `color` (opsional).
  - Jika `color` kosong, ambil dari `IconTheme.of(context).color` agar otomatis ikut warna di `NavigationBar`, `ListTile`, dan lainnya.
  - Pewarnaan lewat `ColorFilter.mode(color, BlendMode.srcIn)`.
  - Mendukung `semanticsLabel`.

---

## Fase R7 — Perubahan Global (dikerjakan setelah R0, sebelum R1)

Semua ini dilakukan **terpusat** di `app_theme.dart` dan `core/widgets/`, lalu diterapkan ke semua halaman.

### AppBar
- [x] **R7.1** Samakan warna AppBar dan body di semua halaman. Di `AppBarTheme` (`app_theme.dart`): `backgroundColor` sama dengan `scaffoldBackgroundColor`, `surfaceTintColor: Colors.transparent`, `scrolledUnderElevation: 0`, `elevation: 0`. Hapus override warna AppBar atau warna body per halaman yang membuatnya berbeda. Berlaku di light dan dark.
- [x] **R7.2** Ikon tombol kembali di semua AppBar: `Icon(Icons.chevron_left)`. Cara yang diutamakan: atur sekali di theme lewat `ActionIconThemeData(backButtonIconBuilder: (context) => const Icon(Icons.chevron_left))` pada `ThemeData.actionIconTheme`. Jika API itu tidak tersedia di versi Flutter yang terpasang, buat widget `AppBackButton` di `core/widgets/` (berisi `IconButton` dengan `Icons.chevron_left`, `tooltip: 'Kembali'`, `Navigator.maybePop`) dan pakai di semua AppBar yang punya tombol kembali. Tidak boleh ada halaman yang masih memakai panah kembali bawaan.

### Dialog / popup
- [x] **R7.3** Atur tampilan dialog di `DialogTheme`:
  - Border radius **16**.
  - Ukuran judul dikurangi menjadi **18, semibold** (sebelumnya lebih besar). Tambahkan peran "Judul dialog" ini di bagian tipografi `Design.md`.
- [x] **R7.4** Buat/ubah widget reusable untuk aksi dialog (misalnya `DialogActions` atau perluasan `ConfirmDialog` di `core/widgets/`):
  - **Dua tombol dalam satu baris**, kiri dan kanan, lebar sama (`Expanded`), jarak 12. Tidak lagi atas-bawah.
  - Kiri: **Batal**, `OutlinedButton` (tanpa warna latar, hanya garis tepi/outline).
  - Kanan: **Simpan / Konfirmasi / aksi lain**, `FilledButton` berlatar **primary** dengan teks `onPrimary` (putih).
- [x] **R7.5** Audit **semua popup** di aplikasi (cari `showDialog`, `AlertDialog`, `ConfirmDialog`, dan dialog kustom). Terapkan R7.3 dan R7.4 ke semuanya: konfirmasi hapus transaksi, konfirmasi hapus kategori, konfirmasi keluar, popup Tambah Kategori, dan lainnya yang ditemukan. Tombol konfirmasi hapus dan keluar juga memakai gaya primary di atas (keputusan pemilik proyek). Laporkan daftar popup yang diubah.

### Tombol Simpan
- [x] **R7.6** Hilangkan ikon pada semua tombol Simpan (ganti `FilledButton.icon` menjadi `FilledButton`), dan jadikan label "Simpan" **bold** (`FontWeight.w700`). Berlaku di form transaksi, profil, popup, dan tempat lain. Indikator loading di dalam tombol tetap boleh ada.

### Toggle pilihan (segmented)
- [x] **R7.7** Buat widget reusable `core/widgets/app_segmented_toggle.dart` (`AppSegmentedToggle<T>`) yang dipakai di Master Kategori (tab), popup Tambah Kategori, dan form Tambah Transaksi:
  - Border radius **12**.
  - **Tanpa ikon centang** (selected icon) bawaan.
  - Opsi terpilih: latar **primary**, teks (dan ikon, bila ada) `onPrimary` putih.
  - Opsi tidak terpilih: latar transparan/surface, teks dan ikon warna netral (`onSurfaceVariant`), dengan garis tepi tipis.
  - Setiap opsi boleh punya ikon opsional (`Widget? icon`) untuk kebutuhan form transaksi.
  - Cukup dibangun di atas `SegmentedButton` dengan `showSelectedIcon: false` dan `style` kustom, atau widget sederhana sendiri, pilih yang paling ringkas.

---

## Fase R1 — Navigasi Bawah

- [x] **R1.1** Hapus label di `NavigationBar`: `labelBehavior: NavigationDestinationLabelBehavior.alwaysHide`. Isi `NavigationDestination` hanya ikon.
- [x] **R1.2** Gunakan `AppSvgIcon` untuk tiga tab (ikon normal dan ikon saat terpilih):
  - Dashboard: `ic_dashboard.svg` → terpilih `ic_dashboard_filled.svg`
  - Transaksi: `ic_transaction.svg` → terpilih `ic_transaction_filled.svg`
  - Pengaturan: `ic_settings.svg` → terpilih `ic_settings_filled.svg`
- [x] **R1.3** Karena label dihilangkan, isi `tooltip` pada tiap `NavigationDestination` ("Dashboard", "Transaksi", "Pengaturan") agar tetap aksesibel (`Design.md` §9). Pastikan warna ikon terpilih dan tidak terpilih sesuai theme dan terbaca di light dan dark.

---

## Fase R2 — Halaman Dashboard

- [x] **R2.1** **Hapus kartu "Saldo bulan ini"** (kartu hero berlatar primary). Rapikan tata letak sesudahnya: sapaan, month selector, dua kartu Pemasukan dan Pengeluaran berdampingan, lalu Rincian Kategori. Jarak antar bagian tetap konsisten dengan token spacing. Hapus widget dan import yang jadi tidak terpakai. Fungsi agregasi saldo di util/provider boleh dibiarkan jika masih diuji, tapi tidak boleh ada kode mati di UI.
- [x] **R2.2** Pada kartu ringkasan, ganti ikon panah dengan `ic_income.svg` (Pemasukan) dan `ic_expense.svg` (Pengeluaran) lewat `AppSvgIcon`. Warna ikon mengikuti token: pemasukan = `AppColors.income`, pengeluaran = `AppColors.expense`, dengan lingkaran latar `incomeContainer` / `expenseContainer`. Pastikan kontras baik di dark mode.

---

## Fase R3 — Halaman Transaksi

- [x] **R3.1** Ubah FAB menjadi tombol **bulat berisi ikon tambah saja**: hapus label "Tambah" (bukan `FloatingActionButton.extended`), `shape: const CircleBorder()`, ikon `Icons.add_rounded` berwarna **putih** (`onPrimary`). Pertahankan warna latar FAB yang sekarang.
- [x] **R3.2** Pastikan FAB bulat tidak menutupi item terakhir pada daftar (padding bawah list tetap cukup).

---

## Fase R4 — Halaman Pengaturan

- [x] **R4.1** Ganti ikon menu memakai `AppSvgIcon`:
  - Profil Pengguna → `ic_profile.svg`
  - Master Kategori → `ic_category.svg`
  - Import Transaksi → `ic_import.svg`
  - Keluar → `ic_logout.svg`, berwarna `error` (sama dengan teksnya)
- [x] **R4.2** Samakan warna AppBar dan body halaman ini. Seharusnya sudah tercakup R7.1; verifikasi dan hapus override lokal jika masih ada.

---

## Fase R5 — Halaman Master Kategori

- [x] **R5.1** Samakan warna AppBar dan body (verifikasi hasil R7.1).
- [x] **R5.2** Tab **Pengeluaran | Pemasukan**: pakai `AppSegmentedToggle` (radius 12, tanpa ikon apa pun, tanpa ikon centang, terpilih = primary dengan teks putih).
- [x] **R5.3** Label kategori bawaan: gabungkan ikon gembok **ke dalam label**, dan ganti teks **"Bawaan" menjadi "Default"**. Susunan: `Row` berisi ikon gembok kecil lalu teks "Default" dalam satu chip/label. Ukuran ikon gembok **sama dengan ukuran font label** (ambil dari `fontSize` style teks, bukan angka mentah), jarak ke teks ±4. Hapus ikon gembok yang berdiri sendiri di sisi lain item. Cari juga teks "Bawaan" di tempat lain (UI dan pesan) dan samakan menjadi "Default".
- [x] **R5.4** Popup **Tambah Kategori**:
  - Gunakan gaya dialog global (R7.3 – R7.5): radius 16, judul lebih kecil (18), tombol Batal dan Simpan dalam satu baris.
  - Pilihan tipe **Pemasukan | Pengeluaran** memakai `AppSegmentedToggle`: radius 12, tanpa ikon centang, terpilih = primary dengan teks putih.

---

## Fase R6 — Halaman Tambah/Ubah Transaksi

- [x] **R6.1** Samakan warna AppBar dan body (verifikasi hasil R7.1).
- [x] **R6.2** Pilihan tipe **Pengeluaran | Pemasukan** memakai `AppSegmentedToggle` dengan ikon:
  - Pemasukan: `ic_income.svg`
  - Pengeluaran: `ic_expense.svg`
  - Radius **12**. Terpilih = latar **primary**, teks dan ikon **putih** (`onPrimary`).
  - Ukuran ikon di dalam toggle ±20, sejajar dengan teks.
- [x] **R6.3** Pastikan tombol **Simpan** di halaman ini mengikuti R7.6 (tanpa ikon, label bold) dan tombol hapus di AppBar mode ubah tetap berfungsi dengan dialog konfirmasi gaya baru.

---

## Fase R8 — Sinkronisasi Dokumen

Khusus task ini, agent **diizinkan** mengubah `Spec.md` dan `Design.md` **hanya pada bagian yang disebut di bawah**. Jangan mengubah bagian lain.

- [x] **R8.1** `Spec.md` §2: tambahkan `flutter_svg` ke daftar dependency (dengan catatan: untuk ikon SVG di `assets/icons/`). Tambahkan juga di bagian tersebut bahwa aset ikon ada di `assets/icons/`.
- [x] **R8.2** `Spec.md` §5.2 (Dashboard): hapus poin "Kartu ringkasan Saldo", sisakan Pemasukan dan Pengeluaran. §5.4c (Master Kategori): label "Bawaan" menjadi "Default".
- [x] **R8.3** `Design.md`:
  - §5.2 Navigasi: tanpa label, hanya ikon SVG (outline saat normal, filled saat terpilih), tooltip wajib.
  - §5.1 Tombol: FAB bulat berisi ikon tambah putih saja; tombol Simpan tanpa ikon dengan label bold.
  - §5.5 Dialog: radius 16, judul 18, tombol Batal (outline) dan Konfirmasi (primary) dalam satu baris.
  - §5.6 Ikon: ikon SVG di `assets/icons/` dipakai untuk navigasi, pemasukan/pengeluaran, dan menu Pengaturan; ikon lain tetap Material Icons.
  - §6.2 Dashboard: hapus kartu hero Saldo.
  - §6.4 dan §6.7: gaya toggle baru (radius 12, tanpa ikon centang, terpilih primary dengan teks putih).
  - AppBar: warna sama dengan body, ikon kembali `chevron_left`.
- [x] **R8.4** `Task-UI.md`/`Task.md`: tidak perlu diubah. Cukup centang task di dokumen ini.

---

## Fase R9 — Verifikasi Akhir

- [x] **R9.1** Jalankan `flutter analyze` dan semua unit test. Semuanya harus bersih.
- [x] **R9.2** Audit hardcode: cari `Color(0x`, `Colors.` (selain `Colors.transparent`), `BorderRadius.circular(` dengan angka mentah, dan `fontSize:` di `lib/features/`. Ganti dengan token atau konstanta dari `core/theme`. Laporkan sisa yang memang disengaja.
- [x] **R9.3** Pastikan tidak ada `FilledButton.icon` untuk aksi Simpan, tidak ada panah kembali bawaan, dan tidak ada dialog dengan tombol bertumpuk atas-bawah.
- [x] **R9.4** Beri ringkasan sesuai format di `AGENTS.md`, termasuk daftar popup yang diubah dan hal yang butuh keputusan pemilik proyek.

---

## Ringkasan Perubahan Gaya (acuan cepat)

| Elemen | Aturan baru |
|---|---|
| Navigasi bawah | Ikon saja, tanpa label, SVG outline/filled |
| AppBar | Warna sama dengan body, tombol kembali `Icons.chevron_left` |
| Dialog | Radius 16, judul 18 semibold, tombol 1 baris (Batal outline kiri, Konfirmasi primary kanan) |
| Tombol Simpan | Tanpa ikon, label bold |
| Toggle pilihan | Radius 12, tanpa ikon centang, terpilih = primary + teks putih |
| FAB transaksi | Bulat, hanya ikon tambah putih |
| Label kategori bawaan | "Default" dengan ikon gembok kecil di dalam label |
| Dashboard | Tanpa kartu Saldo, ikon pemasukan/pengeluaran SVG berwarna sesuai tipe |
