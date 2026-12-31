# Muse Browser (iOS)

Browser khusus 1 situs: langsung membuka https://muse.ai full-screen.
Tanpa address bar / bar pencarian. Ada tombol back/forward/reload/home
minimal di bawah, swipe back, pull-to-refresh, loading bar tipis di atas,
cookie/session persisten (login tidak hilang), user agent Safari iOS.
Bundle: com.lidap.musebrowser

## Build IPA di GitHub (tanpa Mac)
1. Buat repo GitHub baru, upload semua isi folder ini (termasuk folder .github).
2. Buka tab **Actions** di repo > workflow "Build IPA Muse Browser" > **Run workflow**.
3. Tunggu build selesai, download artifact **MuseBrowser-ipa-unsigned** (isi MuseBrowser.ipa).
4. IPA ini unsigned: sign pakai ESign (import IPA > sign dengan sertifikat kamu) lalu install.

Catatan: kalau push ke branch main/master, workflow jalan otomatis juga.
