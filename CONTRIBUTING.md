# Mengembangkan dan merilis Gembil

Butuh macOS 27 dan Command Line Tools dengan Swift 6 (`xcode-select --install`). Jalankan `swift test` sebelum mengirim perubahan. Tulis komentar kode, nama, dan pesan commit dalam bahasa Inggris.

## Merilis

1. Ubah versi di `Resources/Info.plist` dan jelaskan perubahannya di `CHANGELOG.md`.
2. Push tag dengan versi yang sama, misalnya `v0.4.0`.

GitHub Actions lalu menjalankan tes, membuat `Gembil.dmg`, menandatangani pembaruannya, dan menerbitkan rilis. Gembil yang sudah terpasang membaca `appcast.xml` dari rilis terbaru.

## Kunci pembaruan (sekali saja)

Gembil hanya memasang pembaruan yang ditandatangani dengan satu kunci privat. Rahasiakan, dan simpan salinannya di pengelola kata sandi. Kalau hilang, tidak ada yang bisa memperbarui dari dalam aplikasi lagi.

1. Jalankan `swift package resolve`, lalu `.build/artifacts/sparkle/Sparkle/bin/generate_keys --account gembil`. Kunci privat tersimpan di Keychain, dan kunci publiknya ditampilkan.
2. Tulis kunci publik itu sebagai `SUPublicEDKey` di `Resources/Info.plist`. Tanpa itu, Gembil tetap jalan tetapi tidak mencari pembaruan, dan alur rilis berhenti.
3. Ekspor kunci privat dengan `generate_keys --account gembil -x <berkas>`. Isikan sebagai secret `SPARKLE_PRIVATE_KEY` di repositori (**Settings → Secrets and variables → Actions**), lalu hapus berkasnya.

Fork perlu kunci dan `SUFeedURL` sendiri.

## Lisensi

Dengan berkontribusi, Anda setuju kode Anda diterbitkan di bawah [PolyForm Noncommercial License 1.0.0](LICENSE), dan pemilik repositori ini boleh menawarkannya dengan ketentuan lain, termasuk komersial.
