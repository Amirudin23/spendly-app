# Task-Filter-Pencarian.md — Fitur Filter Kategori dan Pencarian Transaksi

Dokumen ini berisi spesifikasi singkat dan daftar pekerjaan untuk dua fitur di halaman Transaksi:

1. **Filter berdasarkan kategori** (multi-pilih).
2. **Pencarian berdasarkan kata kunci.**

Keduanya mengerjakan item backlog **B4** di `Task.md` dan **bisa dipakai bersamaan** (hasilnya adalah irisan keduanya).

Baca `AGENTS.md` lebih dulu. Untuk model data dan aturan umum, rujuk `Spec.md` (§4, §5.3). Untuk tampilan, rujuk `Design.md` dan `Task-UI-revisi.md`. **Jika ada konflik, dokumen ini yang menang untuk fitur filter dan pencarian.**

Ini hanya fitur tampilan dan penyaringan data di sisi aplikasi. **Tidak boleh mengubah** model data Firestore, query Firestore, `firestore.rules`, maupun perilaku Dashboard.

---

## 1. Tujuan

Pengguna bisa menemukan transaksi tertentu di bulan yang sedang dilihat dengan cara:
- memilih satu atau beberapa kategori (contoh: semua "Makanan & Minuman" dan "Transportasi"), dan/atau
- mengetik kata kunci (contoh: "kopi", "ojek", "45000").

---

## 2. Perilaku Fitur

### 2.1 Aturan umum
- **Cakupan:** bulan yang dipilih di halaman Transaksi atau rentang tanggal aktif. Pencarian dan filter lintas bulan tersedia melalui rentang tanggal hingga 4 bulan (lihat `Task-Filter-Tanggal.md`).
- **Tidak ada filter dan tidak ada kata kunci = semua transaksi tampil.**
- Filter kategori dan pencarian digabung dengan **AND**: transaksi harus memenuhi filter kategori **dan** cocok dengan kata kunci.
- Kondisi filter dan pencarian **bertahan saat pengguna berpindah bulan** (selama aplikasi terbuka), tetapi **tidak disimpan permanen**. Di-reset saat logout atau ganti akun.
- **Dashboard tidak terpengaruh.** Angka di Dashboard selalu dihitung dari semua transaksi bulan itu.

### 2.2 Aturan pencarian kata kunci
- Pencarian **tidak membedakan huruf besar dan kecil**, dan spasi di awal/akhir diabaikan.
- Kata kunci dipecah per spasi menjadi beberapa kata. **Setiap kata harus ditemukan** pada gabungan teks `description` dan `categoryName` transaksi (urutan kata bebas).
- Kata yang berupa angka juga dicocokkan sebagian terhadap **nominal** transaksi (nominal dibandingkan sebagai angka polos tanpa titik atau "Rp"). Contoh: "45000" cocok dengan nominal 45.000, dan "45" cocok dengan 45.000 maupun 145.000.
- Kata kunci kosong atau hanya spasi dianggap **tidak ada pencarian**.
- Hasil diperbarui **setiap kali teks berubah** (data kecil, tidak perlu debounce, kecuali terasa lambat).

### 2.3 Alur pengguna: pencarian
1. Di header halaman Transaksi ada **tombol cari**. Menekannya membuka **kolom pencarian** di bawah month selector, dan keyboard langsung muncul (fokus otomatis).
2. Pengguna mengetik. Daftar langsung tersaring.
3. Tombol **hapus (x)** di dalam kolom mengosongkan teks tanpa menutup kolom.
4. Menekan tombol cari lagi (yang sekarang berstatus aktif) **menutup kolom dan mengosongkan kata kunci**. Dengan begitu tidak pernah ada pencarian aktif yang tidak terlihat.
5. Menekan tombol "search/selesai" di keyboard menutup keyboard saja. Menggulir daftar juga menutup keyboard.

### 2.4 Alur pengguna: filter kategori
1. Di header ada **tombol filter**. Menekannya membuka **bottom sheet "Filter Kategori"** berisi kategori dalam dua kelompok: **Pengeluaran** dan **Pemasukan**.
2. Pengguna memilih kategori (chip), lalu menekan **Terapkan**. Sheet menutup dan daftar tersaring.
3. Tombol filter menampilkan **penanda aktif** (titik atau badge jumlah) saat ada kategori terpilih.

### 2.5 Sumber daftar kategori di sheet
Daftar pilihan = gabungan dari **Kategori master**: default (hardcode) + custom yang ada sekarang.

Aturan:
- Pencocokan dan penyimpanan pilihan memakai **`categoryId`**, bukan nama. Alasannya, "Lainnya" ada di Pengeluaran dan Pemasukan dengan ID berbeda.
- Kategori dikelompokkan per tipe, lalu diurutkan: default lebih dulu (urutan di konstanta), lalu custom berurutan abjad.

### 2.6 Bar kondisi aktif dan hasil
- Saat filter **atau** pencarian aktif, tampilkan **bar kondisi aktif** di bawah month selector (dan di bawah kolom pencarian bila terbuka). Teksnya merangkum kondisi yang aktif, dipisah " · ", contoh: `"kopi" · 2 kategori`. Di kanan ada tombol **Reset** yang menghapus **kedua** kondisi sekaligus (kategori dan kata kunci) dan menutup kolom pencarian.
- Saat salah satunya aktif, tampilkan juga **ringkasan hasil**: jumlah transaksi, total pemasukan, total pengeluaran dari hasil saringan.
- Daftar tetap dikelompokkan per hari. **Header hari dan total bersih harian dihitung dari transaksi yang sudah tersaring.** Hari tanpa hasil tidak ditampilkan.
- Jika bulan itu **memang kosong**: pakai empty state yang sudah ada ("Belum ada transaksi bulan ini").
- Jika bulan itu ada transaksi tetapi **hasil saringan kosong**: tampilkan empty state berbeda dengan ikon `ic_empty_transaction.svg`, judul "Tidak ada transaksi yang cocok", teks "Coba ubah kata kunci atau filter kategorimu.", dan tombol "Reset".

### 2.7 Saat data berubah
- Menambah, mengubah, atau menghapus transaksi saat filter/pencarian aktif: daftar langsung ikut diperbarui. Transaksi baru yang tidak memenuhi kondisi **tidak muncul** (wajar, tidak perlu penanganan khusus).
- Tombol tambah (FAB) tetap berfungsi seperti biasa.

---

## 3. Keputusan Teknis

1. **Penyaringan dan pencarian dilakukan di sisi aplikasi** (client-side) dari daftar transaksi bulan itu yang sudah dimuat. **Jangan** mengubah query Firestore. Alasannya: volume kecil (ratusan transaksi per bulan), tidak butuh composite index, dan Firestore tidak mendukung pencarian teks bebas.
2. **State** disimpan di memori (provider), bukan di Hive atau Firestore.
3. **Daftar tersaring adalah turunan terpisah.** Daftar penuh (`transactions`) tetap dipakai Dashboard. Jangan menimpa atau memfilter daftar sumber itu.
4. **Tanpa dependency baru.** Ikon memakai Material Icons bawaan (`Icons.search_rounded`, `Icons.filter_list_rounded`, `Icons.close_rounded`).
5. Logika penyaringan, pencarian, dan penyusunan pilihan ditulis sebagai **fungsi murni** (mudah diuji), bukan di dalam widget.
6. Kolom pencarian memakai `TextField` biasa dengan `InputDecoration` dari theme (bukan widget pencarian tambahan), agar konsisten dengan input lain.

---

## 4. Tampilan (acuan)

Ikuti token theme dan gaya dari `Design.md` serta `Task-UI-revisi.md`. Jangan hardcode warna, font, atau jarak.

| Elemen | Aturan |
|---|---|
| Header halaman Transaksi | Judul "Transaksi" di kiri; di kanan dua tombol ikon berdampingan: cari lalu filter. Jika halaman tidak punya header, letakkan keduanya di sebelah kanan `MonthSelector`. |
| Tombol cari | `IconButton` `Icons.search_rounded`, area sentuh ≥ 48 dp, `tooltip: 'Cari transaksi'`. Saat kolom terbuka, ikon berwarna primary (status aktif). |
| Tombol filter | `IconButton` `Icons.filter_list_rounded`, area sentuh ≥ 48 dp, `tooltip: 'Filter kategori'`. Penanda aktif: titik kecil atau badge angka berwarna secondary di pojok, tampil hanya saat ada kategori terpilih, dengan `semanticLabel` yang menyebut jumlahnya. |
| Kolom pencarian | `TextField` radius 8, tinggi nyaman (min 48), ikon `Icons.search_rounded` di awal, tombol hapus `Icons.close_rounded` di akhir (tampil hanya saat ada teks). `hintText`: "Cari di {Bulan Tahun}" (contoh: "Cari di Desember 2026"), supaya cakupan bulan jelas. `textInputAction: TextInputAction.search`. Muncul dengan transisi singkat bawaan (≤ 200 ms). |
| Bottom sheet filter | Sudut atas radius 24, drag handle, judul "Filter Kategori" (18 semibold, sama dengan judul dialog). Isi bisa di-scroll, tinggi maksimum ±70% layar, tombol aksi menempel di bawah. |
| Chip kategori | Radius 12, **tanpa ikon centang**. Terpilih = latar primary dengan teks `onPrimary` (putih). Tidak terpilih = latar netral dengan garis tepi tipis. |
| Judul kelompok | "Pengeluaran" dan "Pemasukan", gaya `titleMedium`. |
| Tombol sheet | Satu baris, lebar sama: **Reset** (outline, kiri) dan **Terapkan** (primary, teks putih, kanan). Pakai widget aksi dialog yang sudah ada jika bisa dipakai ulang. |
| Bar kondisi aktif | Satu baris: teks ringkasan (`bodySmall`) dan `TextButton` "Reset" di kanan. |
| Ringkasan hasil | Kartu kecil bergaya kartu biasa (radius 16, border tipis): jumlah transaksi, total pemasukan (warna income), total pengeluaran (warna expense). |
| Ikon kategori | Opsional. Jika ikon kategori berwarna sudah terpasang di aplikasi (`assets/icons/categories/{id}.svg`, cadangan `custom_category.svg`), boleh ditampilkan kecil (20 dp) di dalam chip. Jika belum, cukup teks. Jangan mengerjakan integrasi ikon kategori di dalam task ini. |

### Teks (Bahasa Indonesia)
- Tooltip: "Cari transaksi", "Filter kategori"
- Hint pencarian: "Cari di {Bulan Tahun}"
- Judul sheet: "Filter Kategori"; tombol sheet: "Reset", "Terapkan"
- Bar kondisi aktif: `"{kata kunci}" · {N} kategori`, dengan "Reset"
- Ringkasan: "{N} transaksi", "Pemasukan", "Pengeluaran"
- Empty state hasil kosong: "Tidak ada transaksi yang cocok" / "Coba ubah kata kunci atau filter kategorimu." / tombol "Reset"

---

## 5. Daftar Pekerjaan

Kerjakan berurutan. Setelah tiap task: `flutter analyze` bersih, lalu centang `[x]`.

### Fase F1 — Logika (fungsi murni dan model)

- [x] **F1.1** Buat model `TransactionFilter` (immutable) berisi `Set<String> categoryIds` dan `String keyword`. Sediakan getter `hasCategoryFilter`, `hasKeyword` (setelah di-trim), `isActive` (salah satunya true), `copyWith`, dan konstanta `TransactionFilter.none`. Letakkan di `features/transactions/` sesuai struktur di `Spec.md` §3.
- [x] **F1.2** Fungsi murni `matchesKeyword(Transaction, String keyword)` sesuai bagian 2.2: tidak peka huruf besar/kecil, dipecah per spasi, semua kata harus ditemukan di `description` + `categoryName`, kata angka juga dicocokkan ke nominal.
- [x] **F1.3** Fungsi murni `filterTransactions(List<Transaction>, TransactionFilter)`: terapkan filter kategori dan kata kunci dengan AND. Filter tidak aktif mengembalikan semua. Urutan asli dipertahankan.
- [x] **F1.4** Fungsi murni `buildFilterOptions({masterCategories, monthTransactions})` sesuai bagian 2.5: master + kategori yatim, tanpa duplikat berdasarkan `categoryId`, dikelompokkan per tipe dengan urutan yang ditentukan.
- [x] **F1.5** Fungsi murni ringkasan hasil: jumlah transaksi, total pemasukan, total pengeluaran dari daftar tersaring. Pakai ulang fungsi agregasi yang sudah ada bila tersedia, jangan menulis ulang.
- [x] **F1.6** Unit test untuk F1.2 – F1.5. Minimal mencakup: kata kunci tidak peka huruf besar/kecil; beberapa kata (AND, urutan bebas); cocok di nama kategori; cocok di nominal ("45" cocok dengan 145.000); kata kunci kosong atau hanya spasi tidak menyaring; filter kategori saja; kategori + kata kunci bersamaan; "Lainnya" pemasukan dan pengeluaran tidak tertukar; kategori yatim muncul di pilihan; tidak ada duplikat; hasil kosong menghasilkan total nol.

### Fase F2 — State

- [x] **F2.1** Tambahkan state ke provider transaksi (atau provider kecil terpisah jika lebih bersih, pilih satu dan konsisten): `TransactionFilter filter`, aksi `applyCategories(Set<String>)`, `setKeyword(String)`, dan `clearAll()` (mengosongkan kategori dan kata kunci).
- [x] **F2.2** Ekspos `filteredTransactions` sebagai getter turunan dari `transactions` dan `filter`. **`transactions` (daftar penuh) tidak boleh berubah dan tetap dipakai Dashboard.** Pastikan Dashboard tidak membaca `filteredTransactions`.
- [x] **F2.3** Pastikan state ini **tidak di-reset saat pindah bulan**, tetapi **di-reset saat logout atau ganti akun** (ikuti mekanisme reset provider per `uid` yang sudah ada, lihat T6.7 di `Task.md`).

### Fase F3 — Bottom Sheet Filter Kategori

- [x] **F3.1** Buat widget `CategoryFilterSheet` (di `features/transactions/presentation/`): menerima pilihan hasil `buildFilterOptions` dan pilihan saat ini, mengembalikan himpunan ID terpilih saat "Terapkan".
- [x] **F3.2** Pilihan di dalam sheet berupa **draf**: perubahan baru berlaku saat "Terapkan". Menutup sheet tanpa menekan "Terapkan" membuang perubahan. Tombol **Reset** hanya mengosongkan draf (termasuk ID tersimpan yang tidak terlihat), sheet tetap terbuka; pengguna lalu menekan "Terapkan" untuk menerapkan kondisi tanpa filter kategori. Reset di sheet **tidak** menghapus kata kunci.
- [x] **F3.3** Terapkan gaya chip dan tombol sesuai bagian 4. Bila sudah ada widget chip/toggle reusable di `core/widgets/` yang cocok, pakai itu; jika tidak, buat widget kecil `AppFilterChip` di `core/widgets/`.
- [ ] **F3.4** Uji tampilan di light dan dark mode, termasuk daftar panjang (scroll berfungsi, tombol tetap terlihat) dan font sistem diperbesar.

### Fase F4 — Kolom Pencarian

- [x] **F4.1** Buat widget `TransactionSearchField` (di `features/transactions/presentation/`): `TextField` dengan ikon awal, tombol hapus (tampil hanya saat ada teks), hint "Cari di {Bulan Tahun}", fokus otomatis saat muncul, `TextInputAction.search`. Mengirim perubahan teks ke `setKeyword`.
- [x] **F4.2** Buat logika buka/tutup: tombol cari membuka dan menutup kolom; **menutup kolom memanggil `setKeyword('')`**. Kolom otomatis terbuka saat halaman dibuat ulang jika `keyword` masih terisi (misalnya setelah pindah tab dan kembali), supaya tidak ada pencarian aktif yang tersembunyi.
- [x] **F4.3** Keyboard: menutup saat menekan tombol keyboard "search/selesai" dan saat daftar digulir (`keyboardDismissBehavior: onDrag`). Pastikan layar tidak overflow saat keyboard muncul.

### Fase F5 — Integrasi di Halaman Transaksi

- [x] **F5.1** Susun header: judul, tombol cari, dan tombol filter (dengan penanda aktif). Tombol filter membuka `CategoryFilterSheet` dan meneruskan hasilnya ke provider.
- [x] **F5.2** Tambahkan bar kondisi aktif (bagian 2.6) dengan tombol "Reset" yang memanggil `clearAll()` dan menutup kolom pencarian. Tampil hanya saat `filter.isActive`.
- [x] **F5.3** Tambahkan kartu ringkasan hasil (tampil hanya saat `filter.isActive` dan hasil tidak kosong).
- [x] **F5.4** Ubah daftar transaksi agar memakai `filteredTransactions`. Grouping per hari dan total harian dihitung dari daftar tersaring (pakai ulang fungsi grouping yang ada).
- [x] **F5.5** Tambahkan empty state "hasil saringan kosong" (berbeda dari "bulan kosong") dengan tombol "Reset", sesuai bagian 2.6.
- [x] **F5.6** Pastikan padding bawah daftar tetap cukup agar FAB tidak menutupi item terakhir saat kolom, bar, dan ringkasan tampil bersamaan. Pastikan urutan susunan dari atas: header, month selector, kolom pencarian (bila terbuka), bar kondisi aktif, ringkasan hasil, daftar.

### Fase F6 — Verifikasi

- [ ] **F6.1** Skenario manual: (a) cari satu kata; (b) cari dua kata dengan urutan terbalik; (c) cari angka nominal; (d) filter satu kategori; (e) filter beberapa kategori lintas tipe; (f) filter + pencarian bersamaan; (g) pindah bulan, kondisi tetap; (h) tambah, ubah, hapus transaksi saat kondisi aktif; (i) hapus kategori custom yang sedang dipakai filter, lalu cek kategori yatim; (j) tutup kolom pencarian, kata kunci hilang; (k) logout lalu login, semuanya kosong lagi.
- [ ] **F6.2** Cek **Dashboard tidak berubah** saat filter/pencarian aktif di halaman Transaksi.
- [ ] **F6.3** Cek light dan dark mode, aksesibilitas (tooltip, area sentuh ≥ 48 dp, `semanticLabel` penanda aktif), font sistem diperbesar, serta `flutter analyze` dan semua unit test bersih.
- [ ] **F6.4** Audit hardcode di file yang diubah: tidak ada `Color(0x`, `Colors.` (selain `transparent`), `fontSize:`, atau `EdgeInsets` bernilai mentah.

### Fase F7 — Sinkronisasi Dokumen

Khusus task ini, agent **diizinkan** mengubah `Spec.md`, `Design.md`, dan `Task.md` **hanya pada bagian yang disebut**.

- [x] **F7.1** `Spec.md` §5.3: tambahkan poin "Filter kategori dan pencarian" yang merangkum bagian 2 dokumen ini (multi-pilih, pencarian per bulan, AND, client-side, tidak memengaruhi Dashboard, tidak disimpan permanen).
- [x] **F7.2** `Design.md` §6.3: tambahkan tombol cari dan filter di header, kolom pencarian, bar kondisi aktif, ringkasan hasil, dan empty state hasil kosong. Tambahkan gaya chip filter di §5.
- [x] **F7.3** `Task.md` backlog **B4**: ubah menjadi "Selesai: filter kategori dan pencarian kata kunci (lihat `Task-Filter-Pencarian.md`)."

---

## 6. Kriteria Selesai Fitur

- Header halaman Transaksi punya tombol cari dan tombol filter yang berfungsi.
- Pencarian menemukan transaksi lewat deskripsi, nama kategori, dan nominal; mendukung beberapa kata.
- Filter menyaring berdasarkan kategori terpilih, termasuk kategori yatim dari data bulan itu.
- Pencarian dan filter bekerja bersamaan (AND), dan daftar, header hari, serta ringkasan hasil mengikuti hasil saringan.
- Kondisi bertahan saat pindah bulan, dan hilang saat logout atau ganti akun. Menutup kolom pencarian mengosongkan kata kunci.
- Dashboard dan query Firestore tidak berubah.
- Ada dua empty state yang berbeda (bulan kosong vs hasil saringan kosong).
- Unit test fungsi murni lulus, `flutter analyze` bersih, tampilan baik di light dan dark mode.

## 7. Di Luar Scope

- Pencarian atau filter seluruh riwayat tanpa batas atau untuk rentang lebih dari 4 bulan. Pencarian dan filter lintas bulan hingga 4 bulan tersedia melalui filter rentang tanggal (lihat `Task-Filter-Tanggal.md`).
- Filter berdasarkan tipe saja atau rentang nominal.
- Penyorotan (highlight) kata kunci di hasil.
- Riwayat pencarian, saran otomatis, atau penyimpanan filter permanen.
- Mengubah query Firestore atau menambah index.
- Integrasi ikon kategori berwarna ke seluruh aplikasi (dikerjakan terpisah).

## 8. Format Laporan

Setelah selesai, beri ringkasan sesuai `AGENTS.md` §9. Sebutkan juga: letak tombol cari/filter yang dipilih, apakah ikon kategori ditampilkan di chip, dan hal yang butuh keputusan pemilik proyek.
