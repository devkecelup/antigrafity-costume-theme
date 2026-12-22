# Thunder Theme — Paket Tema Custom Antigravity IDE (Zenitsu / Black-Gold)

[![Repo](https://img.shields.io/badge/GitHub-devkecelup%2Fantigrafity--costume--theme-181717?logo=github)](https://github.com/devkecelup/antigrafity-costume-theme)

Paket tema lengkap untuk **Antigravity IDE** dengan gaya *Thunder*: kanvas obsidian `#15130E`, permukaan `#1E1B16` / `#221F1A`, aksen emas petir `#F7C948` / `#FFE9B7`, status bar emas `#BD8B00`, plus aksesoris pixel-lightning di header tab, Explorer, dan chat.

Semua bagian bisa di-custom — palet, hero/artwork, nama tema, ikon status bar, aksesoris, font — lalu dipasang ulang dengan satu installer. Cocok juga diserahkan ke AI bersama gambar referensi.

## Mulai Cepat

**Pasang / update semua lapisan** (skin + color theme + agent plugin):

- klik 2x **`INSTALL.cmd`**, atau
- jalankan di PowerShell:

  ```powershell
  powershell -ExecutionPolicy Bypass -File "D:\tema-antigrafity\install.ps1"
  ```

Lalu **tutup SEMUA jendela Antigravity IDE dan buka lagi** (restart penuh, bukan `Developer: Reload Window`).

| Aksi | Perintah |
| --- | --- |
| Cek status pemasangan (tanpa mengubah apa pun) | klik **`VERIFY.cmd`** atau `install.ps1 -Verify` |
| Uninstall / balik ke tampilan asli | klik **`UNINSTALL.cmd`** atau `install.ps1 -Uninstall` |
| Pasang hanya skin / tema / plugin | tambah `-SkipTheme -SkipAgentPlugin`, `-SkipSkin -SkipAgentPlugin`, dst. |
| IDE / folder profil di lokasi lain | `-IdeDir`, `-ExtensionsDir`, `-ProfileDir`, `-PluginsDir` |

Contoh output verifikasi sukses: semua baris `[OK]`, termasuk `product.json checksum: 11 cocok, 0 beda (total 11)` dan `[HASIL] Semua lapisan (skin, color theme, agent plugin) terpasang & checksum valid.`

## Yang Dipasang

| Lapisan | Isi | Sumber di kit |
| --- | --- | --- |
| **UI Skin** | Tampilan penuh workbench: title bar, activity bar, tab strip + artwork header, hero welcome, explorer + petir di Outline, status bar, terminal, petir di composer chat | `ide-skin\` |
| **Color Theme** | Warna VS Code (310 color keys, 23 token syntax, 11 semantic token) — label **Thunder Theme** | `ide-theme\` |
| **Agent Plugin** | Tema panel chat agen (`thunder-theme`) | `agent-plugin\` |

Installer otomatis:
- mem-backup file asli workbench (`.thunder.bak`) dan memperbarui checksum `product.json`, jadi peringatan *"installation appears to be corrupt"* tidak muncul setelah restart penuh;
- menulis label/ikon status bar dari `theme.config.json` ke salinan terinstal `thunder-skin.js`;
- mendaftarkan extension tema di `extensions.json` + set `workbench.colorTheme` di `settings.json` tanpa menghapus setting/extension lain;
- menyalin plugin chat ke `%USERPROFILE%\.gemini\config\plugins\<nama-plugin>`.

Butuh Windows 10/11 + PowerShell 5.1 (bawaan Windows) + Antigravity IDE terpasang. Tidak butuh internet. Python hanya opsional untuk konversi gambar ke WebP saat custom.

## Isi Folder

```
├─ INSTALL.cmd / UNINSTALL.cmd / VERIFY.cmd   ← launcher klik-2x
├─ install.ps1                                ← installer semua lapisan
├─ theme.config.json                          ← label + ikon status bar
├─ README.md                                  ← file ini
├─ PANDUAN-CUSTOM.md                          ← panduan lengkap custom (untuk manusia & AI)
├─ PROMPT-UNTUK-AI.md                         ← prompt siap tempel untuk AI + tips referensi
├─ ide-skin\                                  ← CSS/JS/hero WebP/fonts + installer skin
├─ ide-theme\                                 ← source extension color theme (+ VSIX manual)
├─ agent-plugin\                              ← plugin tema chat agen
└─ referensi\
   ├─ stitch-mockups\                         ← 3 mockup HTML + PNG asli
   └─ hasil\                                  ← screenshot hasil terpasang
```

## Custom Tema (Manual atau lewat AI)

Ringkasnya:

- **Palet warna** → `:root` di `ide-skin\thunder-skin.css`, lalu samakan hex di `ide-theme\themes\thunder-black-gold-theme.json` dan `agent-plugin\themes\thunder-dark.json`.
- **Hero / artwork** → timpa `ide-skin\thunder-hero.webp` (wajib WebP, target < 300 KB, lebar ≤ 1600px).
- **Nama tema** → `ide-theme\package.json` (`displayName` + `contributes.themes[0].label`), `name` di JSON tema, `agent-plugin\plugin.json`, dan `theme.config.json`.
- **Label + ikon status bar** → `theme.config.json` (`statusLabel`, `statusIcon` = nama Codicon seperti `zap`, `flame`, `heart`, `sparkle`).
- **Aksesoris pixel** → bagian 6 `ide-skin\thunder-skin.css`.

Setelah edit, jalankan `INSTALL.cmd` lalu restart penuh. Detail lengkap, peta token, resep, batasan teknis, checklist QA, dan troubleshooting ada di **[`PANDUAN-CUSTOM.md`](PANDUAN-CUSTOM.md)**.

### Menyerahkan ke AI

1. Berikan seluruh folder kit ini ke AI (atau tunjuk path-nya).
2. Lampirkan gambar referensi (screenshot UI, palet/moodboard, gambar hero, atau mockup di `referensi\stitch-mockups\`).
3. Copy prompt dari **[`PROMPT-UNTUK-AI.md`](PROMPT-UNTUK-AI.md)**, ganti bagian keinginan + referensi, lalu kirim.
4. AI akan membaca `PANDUAN-CUSTOM.md`, mengedit file di kit, memvalidasi JSON, menjalankan `install.ps1` + `-Verify`, dan melaporkan hasilnya. Kamu tinggal restart penuh Antigravity IDE.

## Uninstall

```powershell
powershell -ExecutionPolicy Bypass -File "D:\tema-antigrafity\install.ps1" -Uninstall
```

Menghapus aset skin, mengembalikan 4 file workbench asli dari backup + checksum, menghapus extension tema dari `extensions.json`/folder extensions, mengembalikan `workbench.colorTheme` (dihapus dari settings), dan menghapus plugin chat. Restart penuh setelahnya.

## Catatan

- **Kenapa harus restart penuh?** Antigravity IDE memeriksa keaslian file workbench dengan checksum di `resources\app\product.json` dan menyimpannya di memori saat startup. Installer memperbarui checksum di disk; restart penuh membuat proses baru membacanya.
- Kalau Antigravity IDE update versi, jalankan `INSTALL.cmd` lagi (backup otomatis diperbarui saat file workbench kembali bersih).
- `ide-theme\thunder-black-gold-theme-1.0.0.vsix` hanya artefak instal manual lewat Extensions → *Install from VSIX*; installer utama tidak memakainya dan tidak ikut memperbaruinya kalau kamu mengubah JSON tema.
- UI panel chat berjalan di dalam `agy.exe` (webview cross-origin) — jangan patch binary-nya. Warna chat diatur lewat `agent-plugin\`, sedangkan aksesoris petir chat dipasang sebagai overlay CSS di workbench.
- Dokumentasi per lapisan: [`ide-skin\README.md`](ide-skin/README.md), [`ide-theme\README.md`](ide-theme/README.md).
