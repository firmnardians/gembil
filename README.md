<p align="center"><img src="Resources/Mascot/mascot-full.png" alt="Gembil, hamster berpipi tembam" width="150"></p>

# Gembil

Kustomisasi menu bar untuk macOS 27, tanpa izin apa pun.

- **Ringkas:** hanya ikon pilihan yang tampil. Klik Gembil untuk melihat sisanya.
- **Mode:** beberapa kumpulan ikon, masing-masing dengan pintasan keyboard.
- **Pemisah:** garis, titik, jarak, atau label di antara ikon.
- **Warna:** satu warna atau gradasi di belakang menu bar.
- **Buka otomatis** saat Mac menyala.
- **Pembaruan** diunduh sendiri dan dipasang setelah Anda klik.

Maskotnya hamster yang menyimpan ikon di pipinya: pipi penuh saat menu bar ringkas, mulut terbuka saat ikon ditampilkan, tidur saat semua ikon tampil.

Butuh macOS 27 di Mac dengan Apple silicon. Untuk sekarang tampilannya hanya berbahasa Indonesia.

## Memasang

1. [Unduh Gembil.dmg](https://github.com/firmnardians/gembil/releases/latest/download/Gembil.dmg).
2. Buka, lalu seret Gembil ke **Applications**. Dari folder lain, macOS menyembunyikan ikon Gembil sendiri.
3. Buka Gembil dari Applications.

### Pertama kali dibuka

Apple hanya memeriksa aplikasi dari akun pengembang berbayar, dan Gembil belum punya. Karena itu macOS memblokirnya sekali di awal:

1. Buka Gembil sekali, lalu tutup peringatannya. Jangan pilih **Move to Trash**.
2. Buka **System Settings → Privacy & Security**, lalu gulir ke pesan tentang Gembil.
3. Klik **Open Anyway** dan setujui.

Pembaruan yang dipasang lewat Gembil tidak perlu langkah ini. Unduh Gembil hanya dari halaman ini. Untuk memeriksa unduhan, cocokkan hasil perintah berikut dengan `Gembil.dmg.sha256` di [rilisnya](https://github.com/firmnardians/gembil/releases/latest):

```bash
shasum -a 256 ~/Downloads/Gembil.dmg
```

### Menghapus

Matikan **Buka otomatis** di pengaturan, keluar dari Gembil, lalu pindahkan ke Trash. Semua ikon tampil lagi begitu Gembil berhenti.

## Mengembangkan

Cukup Command Line Tools, tanpa Xcode.

| Perintah | Kegunaan |
|---|---|
| `swift test` | Menjalankan tes |
| `SNAPSHOT_DIR=/tmp/gembil swift test` | Juga menyimpan gambar tiap halaman (foldernya harus sudah ada) |
| `scripts/build-app.sh` | Membuat `build/Gembil.app` |
| `scripts/package.sh` | Membuat `build/Gembil.dmg` |
| `design/export.sh` | Menggambar ulang ikon dan maskot dari `design/mascot.py` |

Salin aplikasinya ke `/Applications` untuk memakainya. Cara merilis ada di [CONTRIBUTING.md](CONTRIBUTING.md).

## Batasan

- Menyembunyikan ikon memakai API internal macOS (`Sources/MenuBarPrivate`), jadi pembaruan macOS bisa menghentikannya. Versi beta macOS 27.4 dilaporkan memblokirnya. Kalau ditolak, semua ikon tetap tampil dan fitur lain tetap bekerja.
- Aplikasi di luar `/Applications` selalu ikut tersembunyi selama menu bar diringkas.
- Karena API internal itu, Gembil tidak bisa masuk App Store.

Cara memanggil API-nya dipelajari dari [Hidden Bar](https://github.com/consolelabs/hidden) (MIT).

## Data dan lisensi

Gembil tidak mengumpulkan data. Satu-satunya koneksinya adalah ke GitHub, untuk pembaruan. Lihat [PRIVACY.md](PRIVACY.md).

Kodenya memakai [PolyForm Noncommercial License 1.0.0](LICENSE): bebas dipakai dan diubah untuk keperluan nonkomersial.
