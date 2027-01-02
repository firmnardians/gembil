<p align="center">
  <img src="Resources/Mascot/mascot-full.png" alt="Gembil, hamster berpipi penuh" width="150">
</p>

<h1 align="center">Gembil</h1>

<p align="center">
  <strong>Hamster berpipi tembam yang merapikan menu bar Mac.</strong><br>
  Sembunyikan ikon yang jarang dipakai, kelompokkan sisanya, dan putar film kecil di belakangnya. Tanpa izin apa pun.
</p>

<p align="center">
  <a href="README.md">English</a>
  &nbsp;·&nbsp;
  <strong>Bahasa Indonesia</strong>
  &nbsp;·&nbsp;
  <a href="README.ja.md">日本語</a>
  &nbsp;·&nbsp;
  <a href="README.ko.md">한국어</a>
  &nbsp;·&nbsp;
  <a href="README.zh-CN.md">简体中文</a>
</p>

<p align="center">
  <a href="https://github.com/molabi-lab/gembil/releases/latest/download/Gembil.dmg"><img src="docs/images/download.png" alt="Unduh untuk Mac" width="260"></a>
  <br><a href="https://molabi-lab.pages.dev/apps/gembil/"><strong>Kunjungi situs Gembil</strong></a> (bahasa Inggris)
</p>

<p align="center">
  Gratis, kodenya terbuka untuk dilihat &nbsp;·&nbsp; macOS 27 &nbsp;·&nbsp; Apple silicon
</p>

<p align="center">
  <a href="#install">Pasang</a>
  &nbsp;·&nbsp;
  <a href="https://github.com/molabi-lab/gembil/releases">Semua rilis</a>
  &nbsp;·&nbsp;
  <a href="CHANGELOG.md">Riwayat perubahan</a>
  &nbsp;·&nbsp;
  <a href="https://github.com/molabi-lab/gembil/issues">Laporkan bug</a>
</p>

![Menu bar yang rapi dengan desa bersalju di belakangnya, di atas dua jendela pengaturan Gembil](docs/images/hero.png)

> [!NOTE]
> Gembil belum disahkan (notarized) oleh Apple, jadi macOS akan memblokirnya saat pertama kali dibuka.
> [Cara membukanya](#first-open) hanya perlu beberapa klik.

Aplikasinya masih berbahasa Inggris, jadi nama tombol dan halaman Gembil di sini ditulis persis seperti di layar.

## Kenalan dengan Gembil

Gembil adalah hamster yang tinggal di menu bar dan menyimpan ikon-ikonmu di pipinya. Dari wajahnya, kamu langsung tahu keadaan menu bar.

| <img src="Resources/Mascot/mascot-full.png" width="110" alt="Pipi penuh"> | <img src="Resources/Mascot/mascot-open.png" width="110" alt="Mulut terbuka"> | <img src="Resources/Mascot/mascot-asleep.png" width="110" alt="Tidur"> |
| :---: | :---: | :---: |
| **Pipi penuh** | **Mulut terbuka** | **Tidur** |
| Menu bar sedang ringkas | Ikon tersembunyi sedang tampil | Semua ikon terlihat |

## Cara kerjanya

![Tiga gambar menu bar: semua ikon sebelum ada Gembil, hanya dua ikon pilihan saat ringkas, dan ikon tersembunyi setelah satu klik](docs/images/before-after.png)

*Dari atas: sebelum ada Gembil, saat ringkas, dan setelah Gembil diklik.*

1. Buka Gembil. Sambutan singkat membantumu memilih aplikasi yang ikonnya harus selalu terlihat.
2. Klik **Hide the Others** (sembunyikan yang lain). Pilihannya bisa diubah nanti di **Settings → Modes**.
3. Klik hamsternya kapan pun kamu perlu ikon lainnya. Ikon tersembunyi menggantikan ikon yang terlihat, jadi tetap muat walau ada notch, lalu bersembunyi lagi setelah beberapa detik.

Klik kanan hamsternya untuk berganti mode, membuka pengaturan, atau keluar.

## Tema yang punya cerita

<p align="center">
  <picture>
    <source media="(prefers-reduced-motion: reduce)" srcset="docs/images/story.png">
    <img src="docs/images/story.webp" alt="Enam menu bar yang bergerak: desa bersalju, terumbu karang, hutan, jalan dengan lentera, luar angkasa, dan kota di dalam komputer" width="830">
  </picture>
</p>

Setiap tema adalah satu babak dari film yang sama. Pilih satu babak saja, atau nyalakan **Play as a movie** untuk menonton semuanya berurutan dalam sekitar empat menit.

| Tema | Ceritanya |
| --- | --- |
| **Winter** (musim dingin) | Santa terbang terlalu rendah, dan bintang emas jatuh dari pohon Natal. Gembil mengejarnya. |
| **Ocean** (laut) | Seekor gurita lebih dulu menemukan bintangnya. Kapal selam dan paus yang lapar ikut terlibat. |
| **Forest** (hutan) | Rubah membawa kabur bintangnya, tiga burung merebutnya dari si rubah, dan Gembil meminjam seekor rusa. |
| **Fight Night** (malam pertarungan) | Seorang ninja mencuri bintangnya, dan kejar-kejaran di atas atap berakhir dengan kembang api. |
| **Space** (luar angkasa) | Piring terbang mengangkut bintangnya, dan seekor sapi. |
| **Night Shift** (sif malam) | Bintangnya menjadi sumber listrik kota di dalam komputer, sampai seekor bug menggigitnya. Bersambung… |

- **Teks tetap terbaca.** Tema punya versi gelap untuk teks menu bar putih, dan versi terang untuk teks hitam.
- **Tahu letak notch.** Tidak ada bagian penting yang diam di balik kamera MacBook.
- **Istirahat saat Mac membutuhkannya.** Tema berhenti bergerak dalam Mode Daya Rendah dan saat Kurangi Gerakan menyala, atau kapan pun kamu mematikan **Move**.

## Fitur

- **Ringkas.** Hanya ikon pilihanmu yang terlihat. Yang lain cukup satu klik.
- **Tanpa izin.** Gembil tidak pernah meminta izin Aksesibilitas atau Perekaman Layar. macOS sendiri yang menyembunyikan ikonnya.
- **Mode.** Simpan beberapa kumpulan ikon, misalnya untuk kerja dan untuk presentasi, lalu berganti di antaranya.
- **Pintasan keyboard.** Satu untuk menampilkan ikon tersembunyi, dan satu untuk tiap mode. Berfungsi di semua aplikasi.
- **Bersembunyi lagi sendiri.** Setelah 5, 8, 15, atau 30 detik, atau hanya saat kamu klik. Gembil menunggu selama kamu memakai sebuah menu.
- **Tahu ada aplikasi baru.** Titik biru di hamster berarti aplikasi yang baru dipasang mungkin punya ikon tersembunyi. Klik hamsternya untuk memilih: tetap terlihat atau disembunyikan.
- **Pemisah.** Kelompokkan ikon dengan garis, titik, spasi, atau label buatanmu.
- **Latar belakang.** Pasang tema bergerak, satu warna, atau gradasi di belakang menu bar, sekuat yang kamu mau. Kalau memakai lebih dari satu monitor, pilih monitor mana yang menampilkannya.
- **Terbuka saat login.** Menu bar sudah rapi begitu Mac menyala.
- **Memperbarui sendiri.** Titik merah di hamster berarti versi baru sudah siap. Pemasangan hanya dimulai kalau kamu klik.

## Tampilan

| Mode dengan ikon dan pintasannya sendiri | Pemisah untuk mengelompokkan ikon |
| :---: | :---: |
| ![Halaman Modes dengan tiga mode dan aplikasi yang tetap terlihat](docs/images/modes.png) | ![Halaman Separators dengan label, garis, spasi, dan titik](docs/images/separators.png) |

<p align="center">
  <img src="docs/images/background.png" alt="Halaman Background dengan enam pilihan tema" width="560"><br>
  Enam tema, satu warna, atau gradasi di belakang menu bar, di sini dengan tampilan gelap
</p>

<a id="install"></a>

## Pasang

1. [Unduh Gembil.dmg](https://github.com/molabi-lab/gembil/releases/latest/download/Gembil.dmg).
2. Buka filenya, lalu seret Gembil ke folder **Aplikasi** (Applications). Ini penting: dari folder lain, macOS menyembunyikan ikon Gembil sendiri.
3. Buka Gembil dari folder Aplikasi.

<a id="first-open"></a>

### Saat pertama kali dibuka

Apple hanya memeriksa aplikasi dari akun pengembang berbayar, dan Gembil belum memilikinya. Karena itu macOS mengatakan tidak dapat memverifikasi Gembil. Untuk tetap membukanya:

1. Buka Gembil sekali, lalu tutup peringatannya. Jangan pilih **Pindahkan ke Tong Sampah**.
2. Buka **Pengaturan Sistem → Privasi & Keamanan**, lalu gulir ke pesan tentang Gembil.
3. Klik **Tetap Buka** dan konfirmasi.

Ini hanya perlu untuk versi yang kamu unduh sendiri, bukan untuk pembaruan yang dipasang Gembil. Unduh Gembil hanya dari halaman ini. Untuk memeriksa unduhanmu, cocokkan SHA-256-nya dengan file `Gembil.dmg.sha256` di [halaman rilis](https://github.com/molabi-lab/gembil/releases/latest):

```bash
shasum -a 256 ~/Downloads/Gembil.dmg
```

Lebih suka membuatnya sendiri? Lihat [Build dari kode sumber](#build).

### Perbarui atau hapus

- **Perbarui:** Gembil mengunduh versi baru sendiri dan bertanya dulu sebelum memasangnya. Kamu juga bisa memeriksanya di **Settings → About**. Pengaturanmu tetap ada.
- **Hapus:** matikan **Open at login**, keluar dari Gembil, lalu pindahkan ke Tong Sampah. Semua ikon kembali begitu Gembil berhenti. Untuk menghapus pengaturannya juga, jalankan `defaults delete app.gembil.mac`.

## Yang perlu diketahui

- **Pembaruan macOS bisa menghentikan penyembunyian ikon.** Gembil memakai fitur internal macOS yang tidak didokumentasikan Apple. macOS 27.4 beta dilaporkan memblokirnya. Kalau macOS menolak, semua ikon tetap terlihat, Gembil memberi tahu kamu, dan fitur lainnya tetap berfungsi.
- **Aplikasi di luar folder Aplikasi selalu tersembunyi** selama menu bar ringkas. Ini ditentukan oleh macOS.
- **Semua ikon tampil saat layar direkam atau musik diputar.** Selama ada ikon yang disembunyikan, macOS juga menyembunyikan kontrol rekaman dan musiknya sendiri. Karena itu Gembil menampilkan semuanya sampai sekitar 10 detik setelah rekaman selesai, atau 30 detik setelah suara berhenti. Klik hamsternya kalau tetap mau menyembunyikan ikon, atau matikan ini di **Settings → Compact**.
- **macOS juga menyembunyikan beberapa ikonnya yang lain,** misalnya Fokus, dan jam mungkin tidak bisa diklik selama menu bar ringkas.
- **Tema bergerak memakai sedikit daya.** Di MacBook dengan chip M2, macOS memakai sekitar sepersepuluh dari satu inti prosesor untuk menggambarnya. Matikan **Move** untuk menghindarinya.
- **Tidak ada di App Store.** Aplikasi yang memakai fitur internal tidak diizinkan di sana.

## Datamu

Gembil tidak punya akun, server, iklan, atau pelacakan. Gembil hanya terhubung ke GitHub, untuk mencari dan mengunduh versi baru. Ini bisa dimatikan di **Settings → About**. Pengaturanmu tersimpan di Mac:

```text
~/Library/Preferences/app.gembil.mac.plist
```

Selengkapnya ada di [PRIVACY.md](PRIVACY.md) (bahasa Inggris).

## Pertanyaan umum

<details>
<summary><strong>Aplikasinya sudah saya pilih, tapi ikonnya masih tersembunyi</strong></summary>

Cek letak aplikasinya. macOS hanya mempertahankan ikon dari aplikasi di folder **Aplikasi**. Pindahkan aplikasinya ke sana, lalu buka lagi. Beberapa aplikasi juga punya pengaturan sendiri untuk menyembunyikan ikonnya.
</details>

<details>
<summary><strong>Bagaimana cara mengubah urutan ikon?</strong></summary>

Tahan <kbd>⌘</kbd>, lalu seret ikon atau pemisah Gembil ke tempat barunya. Ini fitur bawaan macOS, yang juga mengingat urutannya.
</details>

<details>
<summary><strong>Kenapa Gembil menampilkan aplikasi yang tidak punya ikon menu bar?</strong></summary>

Tanpa izin, Gembil tidak bisa melihat aplikasi mana yang punya ikon. Jadi Gembil menampilkan semua aplikasi yang berjalan, dan mungkin bertanya tentang aplikasi baru yang tidak punya ikon. Memilih aplikasi tanpa ikon tidak berakibat apa-apa.
</details>

<details>
<summary><strong>Hamsternya tidak ketemu</strong></summary>

Buka lagi Gembil dari folder **Aplikasi**. Kalau Gembil sudah berjalan, pengaturannya akan terbuka. Kalau tidak ada tempat untuk ikonnya, nyalakan **Compact menu bar** di sana.
</details>

<details>
<summary><strong>Teks menu bar susah dibaca</strong></summary>

macOS memilih teks hitam atau putih berdasarkan wallpaper. Tema menyesuaikan diri, dan paling mudah dibaca kalau **Strength** dipasang paling tinggi. Warna tidak menyesuaikan diri: turunkan **Strength** di **Settings → Background**, atau pilih warna yang lebih dekat dengan wallpaper.
</details>

<details>
<summary><strong>Bisa dipakai oleh beberapa akun di satu Mac?</strong></summary>

Bisa. Cukup pasang sekali di folder **Aplikasi**. Setiap akun punya pengaturannya sendiri.
</details>

<a id="build"></a>

## Build dari kode sumber

Perlu macOS 27 dan Command Line Tools dari Apple dengan Swift 6 (`xcode-select --install`). Tidak perlu Xcode.

```bash
git clone https://github.com/molabi-lab/gembil.git
cd gembil
./scripts/build-app.sh
cp -R build/Gembil.app /Applications/
open /Applications/Gembil.app
```

| Perintah | Fungsinya |
| --- | --- |
| `swift test` | Menjalankan tes |
| `./scripts/build-app.sh` | Membuat `build/Gembil.app` |
| `./scripts/package.sh` | Membuat `build/Gembil.dmg` |
| `./design/screenshots.sh` | Membuat ulang gambar README dari aplikasi aslinya |
| `./design/story.sh` | Merekam tema dari aplikasi aslinya |
| `./design/export.sh` | Menggambar ulang maskot dan ikon aplikasi |

| Folder | Isi |
| --- | --- |
| `Sources/GembilCore` | Pengaturan, mode, dan ikon mana yang tetap terlihat |
| `Sources/MenuBarPrivate` | Pemanggilan fitur internal macOS yang menyembunyikan ikon |
| `Sources/Gembil` | Aplikasinya: menu bar, pengaturan, pintasan, dan pembaruan |
| `Sources/Gembil/Scenery` | Tema: gambar, tokoh, dan ceritanya |
| `Tests/GembilTests` | Tes logika dan tampilan |

## Ikut membantu

Laporan bug, ide, dan perbaikan terjemahan sangat diterima. Kalau ikon berhenti tersembunyi setelah macOS diperbarui, [buat issue](https://github.com/molabi-lab/gembil/issues) dan sebutkan versi macOS-mu. Mulai dari [CONTRIBUTING.md](CONTRIBUTING.md) (bahasa Inggris). Untuk masalah keamanan, ikuti [SECURITY.md](SECURITY.md).

Kalau Gembil membantumu, beri bintang di repo ini supaya lebih mudah ditemukan orang lain. Kamu juga bisa mentraktir kami kopi lewat [Ko-fi](https://ko-fi.com/molabilab) atau [Saweria](https://saweria.co/molabilab). Dari pembuat yang sama: [Bonbil](https://github.com/molabi-lab/bonbil/blob/main/README.id.md), pengingat langganan yang lucu, [Kumit](https://github.com/molabi-lab/kumit/blob/main/README.id.md), yang menunjukkan apa yang diubah AI-mu, dan [Busil](https://github.com/molabi-lab/busil/blob/main/README.id.md), sabun batang yang membantu membersihkan Mac yang penuh.

## Lisensi

Gembil dibuat dan dimiliki oleh [Molabi Lab](https://github.com/molabi-lab). Kodenya tersedia dengan [Lisensi PolyForm Noncommercial 1.0.0](LICENSE). Kamu boleh memakai, mengubah, dan membagikannya untuk tujuan nonkomersial, misalnya pemakaian pribadi. Menjualnya atau pemakaian komersial lain perlu izin dulu: [buat issue](https://github.com/molabi-lab/gembil/issues) untuk bertanya.

Cara memanggil fitur internal macOS dipelajari dari [Hidden Bar](https://github.com/consolelabs/hidden), dan pembaruan dipasang oleh [Sparkle](https://sparkle-project.org). Keduanya punya [lisensinya sendiri](THIRD-PARTY-LICENSES.txt).

Nama, maskot, dan ikon Gembil **tidak** termasuk dalam lisensi itu, dan semua haknya milik Molabi Lab. Ini mencakup gambar di `Resources/Mascot` dan `docs/images`, `Resources/AppIcon.icns`, serta gambar maskot di `design/mascot.py` dan `Sources/Gembil/Scenery`.

Kamu boleh memakainya tanpa diubah untuk membuat dan menjalankan Gembil, atau untuk ikut mengembangkan proyek ini. Kalau menerbitkan versimu sendiri, pakai nama, maskot, dan ikon lain.

Halaman ini adalah terjemahan. Kalau ada perbedaan, yang berlaku adalah [README bahasa Inggris](README.md#license).
