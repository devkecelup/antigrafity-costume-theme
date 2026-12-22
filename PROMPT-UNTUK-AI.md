# Prompt untuk AI — Custom Tema Antigravity IDE

Cara pakai singkat:

1. Salin seluruh folder kit ini (mis. `D:\tema-antigrafity`) ke komputer kamu, atau lampirkan foldernya ke AI.
2. Siapkan **gambar referensi** (screenshot UI, palet warna, gambar hero/artwork, mockup HTML — terserah).
3. Copy salah satu prompt di bawah, ganti bagian dalam `<...>`, tempel ke AI, dan lampirkan gambar referensinya.
4. Setelah AI selesai, jalankan `INSTALL.cmd` (atau minta AI menjalankannya), lalu **restart penuh** Antigravity IDE.

> AI yang dipakai harus punya akses ke file & terminal (mis. Claude Code, Codex CLI, Gemini CLI, Cursor Agent, OpenCode, atau agent lain yang bisa membaca/menulis file dan menjalankan PowerShell).

---

## Prompt Lengkap (rekomendasi)

```text
Kamu adalah AI yang bertugas meng-custom tema Antigravity IDE di folder kit ini.

LOKASI KIT
- Folder kit: <PATH_FOLDER_KIT, mis. D:\tema-antigrafity>
- Kamu hanya boleh mengedit file di dalam folder kit ini.

KEINGINAN SAYA
<JELASKAN KEINGINANMU DI SINI, mis.:
"Ubah tema jadi nuansa biru malam + perak (ganti semua emas jadi #7DD3FC / #BAE6FD, background jadi #0B1020),
ganti gambar hero dengan gambar yang saya lampirkan, ganti nama tema jadi 'Midnight Frost',
label status bar jadi 'Midnight Frost' dengan ikon 'snowflake', dan petir di Explorer/Chat tetap ada tapi warnanya ikut palet baru.">

REFERENSI
- Gambar/mockup yang saya lampirkan: <SEBUTKAN NAMA FILE ATAU "lihat lampiran">
- Referensi bawaan kit: folder referensi\stitch-mockups\ (mockup HTML + screen.png) dan referensi\hasil\ (screenshot hasil terpasang saat ini).
- Palet acuan dari referensi: <SEBUTKAN HEX ATAU "ambil dari gambar referensi">.

LANGKAH WAJIB
1. Baca PANDUAN-CUSTOM.md sampai selesai sebelum mengubah apa pun. Patuhi semua aturan di bagian "Aturan Wajib untuk AI".
2. Periksa file kit yang relevan: ide-skin\thunder-skin.css, ide-skin\thunder-skin.js, ide-theme\package.json,
   ide-theme\themes\thunder-black-gold-theme.json, agent-plugin\plugin.json, agent-plugin\themes\thunder-dark.json,
   dan theme.config.json.
3. Lihat gambar referensi. Kalau ada bagian penting yang ambigu (mis. hex warna tidak jelas, gambar mana yang dipakai untuk hero,
   apakah aksesoris pixel dipertahankan), TANYA SAYA dulu sebelum mengedit.
4. Kerjakan perubahan HANYA di folder kit:
   - Palet warna: ubah :root di ide-skin\thunder-skin.css, lalu samakan semua hex terkait di
     ide-theme\themes\thunder-black-gold-theme.json dan agent-plugin\themes\thunder-dark.json.
     Jangan lupa nilai literal di CSS (rgba scrim header, rgba hover tab, warna di SVG data URI petir/ikon).
   - Nama tema: ide-theme\package.json (displayName + contributes.themes[0].label), field "name" di JSON tema,
     agent-plugin\plugin.json (name + description), dan theme.config.json (statusLabel + statusIcon).
   - Gambar hero: konversi gambar saya ke WebP (lebar <= 1600px, target < 300 KB, kualitas ~82) dan timpa
     ide-skin\thunder-hero.webp. Jika perlu pakai Python + Pillow; kalau tidak ada, gunakan alat lain yang tersedia.
   - Aksesoris pixel & layout: edit bagian 6 ide-skin\thunder-skin.css; pertahankan posisi/ukurannya kecuali saya minta diubah.
   - Font (jika saya minta): timpa file di ide-skin\fonts\ dengan nama sama, atau sesuaikan @font-face + variabel font.
5. Jangan pernah mengedit langsung file terinstal (folder Antigravity IDE, extensions.json, settings.json, product.json),
   jangan patch agy.exe, dan jangan hapus backup .thunder.bak.
6. Validasi semua JSON yang diubah (ConvertFrom-Json harus sukses).
7. Jalankan installer: powershell -NoProfile -ExecutionPolicy Bypass -File "<PATH_FOLDER_KIT>\install.ps1"
   lalu jalankan verifikasi: powershell -NoProfile -ExecutionPolicy Bypass -File "<PATH_FOLDER_KIT>\install.ps1" -Verify
   dan pastikan semua baris [OK], termasuk "product.json checksum: 11 cocok, 0 beda".
8. Jika Antigravity IDE sedang berjalan, JANGAN restart paksa; cukup ingatkan saya menutup semua jendela IDE lalu membukanya lagi.
9. Laporkan ringkasan perubahan: file yang diubah, palet lama -> baru, nama baru, hasil verifikasi,
   dan hal yang perlu saya cek manual setelah restart (welcome, header tab, explorer, chat, terminal).
```

---

## Prompt Singkat

```text
Custom tema Antigravity IDE di folder <PATH_FOLDER_KIT> sesuai keinginan saya: <KEINGINAN>.
Referensi ada di lampiran dan di folder referensi\. Baca PANDUAN-CUSTOM.md dulu dan patuhi aturannya.
Edit hanya file di folder kit, validasi JSON, lalu jalankan install.ps1 dan install.ps1 -Verify sampai semua [OK].
Jangan edit file terinstal, jangan patch agy.exe, dan jangan hapus .thunder.bak. Laporkan perubahan + sisa cek manual.
```

---

## Tips Referensi agar Hasil Akurat

| Referensi yang dilampirkan | Gunanya untuk AI |
| --- | --- |
| Screenshot UI lengkap (editor + sidebar + chat + status bar) | Menentukan palet per area dan memastikan aksesoris tetap di tempat |
| Gambar hero / artwork (rasio landscape) | Sumber `thunder-hero.webp` untuk welcome + header tab |
| Palet warna (hex) atau gambar moodboard | Mengganti `:root`, theme JSON, dan plugin JSON secara konsisten |
| Mockup HTML (`referensi\stitch-mockups\...\code.html`) | Sumber kelas Tailwind, token warna, dan SVG petir asli |
| Screenshot hasil sekarang (`referensi\hasil\`) | Pembanding sebelum/sesudah, memastikan tidak ada regresi |

Kalau cuma punya satu gambar referensi, itu cukup — minta AI mengekstrak 6–8 warna dominan dari gambar, lalu memetakannya ke token di `PANDUAN-CUSTOM.md` §4.1 dan §5.1.

---

## Contoh Keinginan

- "Ganti nuansa jadi ungu-biru (obsidian #0F0B1A, aksen #A78BFA / #EDE9FE), hero pakai lampiran `hero.png`, nama jadi 'Violet Storm', ikon status `cloud-lightning`."
- "Pertahankan warna emas, ganti hero dengan artwork karakter lain di lampiran, ganti font judul pakai file `judul.woff2` yang saya lampirkan, label status jadi 'Zenitsu ⚡'."
- "Bikin versi terang dari palet yang sama (krem hangat + cokelat keemasan) — kalau ternyata skin ini tidak cocok untuk terang, jelaskan bagian mana yang perlu diubah."
- "Jangan ubah palet; hanya ganti nama tema jadi 'Thunder Theme — Edisi Biru', ganti ikon status jadi `flame`, dan geser petir chat 6px ke kiri."
