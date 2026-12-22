# Thunder Theme — Antigravity IDE Color Theme

Tema gelap (*dark theme*) bergaya **Thunder / Zenitsu** ala Stitch untuk Antigravity IDE: kanvas obsidian `#15130E`, panel `#1E1B16`, tab `#221F1A`, garis tepi `#4E4635`, aksen emas petir `#F7C948` / `#FFE9B7` / `#F6BE40`, seleksi `#BD8B00`, dan status bar emas `#BD8B00` dengan teks `#3B2900`.

## Cara Pasang Tema di Antigravity IDE

Cara utama — **installer root** di folder induk kit (sekaligus memasang UI Skin + plugin chat, mendaftarkan extension, dan set `workbench.colorTheme`):

```powershell
powershell -ExecutionPolicy Bypass -File "D:\tema-antigrafity\install.ps1"
```

Atau klik 2x `INSTALL.cmd` di folder induk, lalu restart penuh Antigravity IDE. Installer membaca `package.json` di folder ini (`publisher`, `name`, `version`, `label`, `path`), menyalin folder ke `%USERPROFILE%\.antigravity-ide\extensions\<publisher>.<name>-<version>`, dan memperbarui `extensions.json` + `settings.json`.

### Cara Manual (VSIX)

1. Buka panel **Extensions** (`Ctrl+Shift+X`).
2. Klik ikon `...` (More Actions) di pojok kanan atas panel Extensions, lalu pilih **Install from VSIX...**.
3. Pilih file `thunder-black-gold-theme-1.0.0.vsix`.
4. Aktifkan temanya lewat `Ctrl+K` lalu `Ctrl+T`, pilih **Thunder Theme**.

> Catatan: VSIX hanyalah artefak manual. Kalau kamu mengubah `package.json` atau JSON tema, installer root tetap memakai source folder ini; VSIX tidak ikut diperbarui otomatis.

## Tampilan Penuh (Hero Banner + Layout Thunder)

Tema ini mengatur warna workbench. Untuk tampilan penuh ala mockup Stitch (hero banner Zenitsu WebP di halaman Welcome, artwork di header tab, petir pixel di Explorer & chat, tombol & kartu workspace gelap-emas, pill aktivitas emas, logo titlebar), pasang **UI Skin** di folder `../ide-skin` — installer root di atas sudah memasangnya sekaligus.

Setelah install/uninstall, **tutup semua jendela Antigravity IDE dan buka lagi** (restart penuh, bukan hanya Reload Window).

## Custom Warna

File `themes/thunder-black-gold-theme.json` berisi `colors` (310 key), `tokenColors` (23 aturan syntax), dan `semanticTokenColors` (11 token). Padanan token dengan `:root` di `../ide-skin/thunder-skin.css` ada di [`../PANDUAN-CUSTOM.md`](../PANDUAN-CUSTOM.md) §5. Untuk menyerahkan custom ke AI, pakai [`../PROMPT-UNTUK-AI.md`](../PROMPT-UNTUK-AI.md).

> Catatan: tidak perlu extension `background` (`shalldie.background`) lagi. Hero banner sekarang bagian dari UI Skin (WebP ~126 KB, bukan PNG 1,69 MB) dan tidak memakai wallpaper fullscreen. Jangan edit file tema yang sudah terpasang di folder extensions — edit source di folder ini lalu jalankan installer root.
