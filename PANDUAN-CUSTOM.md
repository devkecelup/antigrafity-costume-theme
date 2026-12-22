# Panduan Custom — Tema Antigravity IDE (Thunder Theme)

Panduan ini untuk **manusia** dan **AI** yang mau mengubah tema ini sesuai selera: palet warna, gambar hero, nama tema, aksesoris pixel, font, atau label status bar. Semua perubahan dilakukan di **folder kit ini**, lalu dipasang dengan satu installer (`install.ps1` / `INSTALL.cmd`).

> Kalau kamu mau langsung menyerahkan pekerjaan ke AI, pakai prompt siap-tempel di [`PROMPT-UNTUK-AI.md`](PROMPT-UNTUK-AI.md) dan lampirkan gambar referensi.

---

## 1. Arsitektur Singkat (3 Lapisan)

| Lapisan | Isi | File di kit | Terpasang ke |
| --- | --- | --- | --- |
| **UI Skin** | Tampilan penuh workbench: title bar, activity bar, tab strip + artwork header, explorer + petir di Outline, welcome hero, status bar, terminal, aksesoris petir chat | `ide-skin\` | `<Antigravity>\resources\app\out\vs\code\electron-browser\workbench\` (+ patch `workbench.html`, `workbench.js`, `workbench-jetski-agent.html`, `jetskiAgent.js`, checksum `product.json`) |
| **Color Theme** | Warna VS Code: 310 color keys, 23 token syntax, 11 semantic token | `ide-theme\` | `%USERPROFILE%\.antigravity-ide\extensions\<publisher>.<name>-<version>\` + `extensions.json` + `settings.json` (`workbench.colorTheme`) |
| **Agent Plugin** | Tema panel chat agen (seed warna + syntax) | `agent-plugin\` | `%USERPROFILE%\.gemini\config\plugins\<name-from-plugin.json>\` |

Tiga lapisan ini independen: kalau hanya mau ganti warna syntax editor, cukup edit `ide-theme`; kalau mau ganti tampilan workbench, edit `ide-skin`.

**Prinsip kerja:** jangan pernah mengedit file yang sudah terpasang di folder Antigravity IDE. Selalu edit file di kit, lalu jalankan installer. Installer yang menyalin aset, menyisipkan CSS/JS, mendaftarkan extension, dan memperbarui checksum `product.json` (SHA-256 base64 tanpa padding) supaya tidak muncul peringatan *"installation appears to be corrupt"*.

---

## 2. Peta File Kit

```
tema-antigrafity\
├─ INSTALL.cmd              ← klik 2x untuk pasang / update semua lapisan
├─ UNINSTALL.cmd            ← klik 2x untuk kembalikan ke original
├─ VERIFY.cmd               ← klik 2x untuk cek status pemasangan
├─ install.ps1              ← installer utama (dipanggil .cmd di atas)
├─ theme.config.json        ← label & ikon status bar (custom tanpa edit kode)
├─ README.md                ← ringkasan + cara pakai
├─ PANDUAN-CUSTOM.md        ← file ini
├─ PROMPT-UNTUK-AI.md       ← prompt siap tempel untuk AI
├─ ide-skin\
│  ├─ install.ps1           ← installer skin saja (dipanggil oleh install.ps1 root)
│  ├─ thunder-skin.css      ← SEMUA tampilan UI workbench (7 bagian, lihat §4)
│  ├─ thunder-skin.js       ← label status bar (default; label asli diatur installer)
│  ├─ thunder-hero.webp     ← gambar hero welcome + artwork tab strip (wajib WebP)
│  ├─ fonts\                ← mona-sans-600.woff2, commissioner.woff2, reddit-mono.woff2
│  └─ README.md
├─ ide-theme\
│  ├─ package.json          ← identitas extension (publisher, name, version, label)
│  ├─ themes\
│  │  └─ thunder-black-gold-theme.json  ← warna VS Code (colors, tokenColors, semanticTokenColors)
│  ├─ LICENSE, README.md
│  └─ thunder-black-gold-theme-1.0.0.vsix  ← artefak manual (TIDAK dipakai installer root)
├─ agent-plugin\
│  ├─ plugin.json           ← nama plugin (folder tujuan di plugins\ diambil dari sini)
│  └─ themes\thunder-dark.json  ← seeds + syntax chat agen
└─ referensi\
   ├─ stitch-mockups\       ← 3 mockup HTML + screen.png + image_1.png (referensi desain asli)
   └─ hasil\                ← screenshot hasil terpasang (referensi "kondisi sekarang")
```

**Nama teknis yang jangan diubah sembarangan** (dipakai installer & marker): `thunder-skin.css`, `thunder-skin.js`, `thunder-hero.webp`, folder `thunder-fonts`, link id `thunder-skin-css`, marker `// THUNDER-SKIN`, backup `.thunder.bak`.

---

## 3. Identitas Tema (Nama, Label, Ikon)

| Yang mau diganti | Edit di | Catatan |
| --- | --- | --- |
| Nama tampilan di Extension & `workbench.colorTheme` | `ide-theme\package.json` → `displayName` **dan** `contributes.themes[0].label` | Installer membaca `label` ini dan menulisnya ke `settings.json` |
| Nama tema di dalam JSON warna | `ide-theme\themes\thunder-black-gold-theme.json` → `name` | Samakan dengan `label` |
| ID extension (folder & entri `extensions.json`) | `ide-theme\package.json` → `publisher` dan `name` | Installer otomatis menghapus folder versi lama dengan id yang sama |
| Versi | `ide-theme\package.json` → `version` | Folder lama `id-versiLama` dihapus otomatis |
| Path file JSON tema | `ide-theme\package.json` → `contributes.themes[0].path` | Boleh rename file, asal path di sini ikut diubah |
| Nama folder plugin chat | `agent-plugin\plugin.json` → `name` | Huruf kecil, pakai tanda hubung, tanpa spasi |
| Deskripsi plugin chat | `agent-plugin\plugin.json` → `description` | Bebas |
| Label + ikon status bar kanan bawah | `theme.config.json` → `statusLabel`, `statusIcon` | `statusIcon` = nama ikon Codicon (mis. `zap`, `flame`, `heart`, `sparkle`) |
| Label cadangan di JS | `ide-skin\thunder-skin.js` → `THEME_STATUS_LABEL` / `THEME_STATUS_ICON` | Default saja; installer menimpa konstanta ini di file terinstal sesuai `theme.config.json` |

Contoh `theme.config.json`:

```json
{
  "statusLabel": "Sakura Theme",
  "statusIcon": "heart"
}
```

> Setelah ganti nama, jalankan installer. Jangan edit `extensions.json` atau `settings.json` manual.

---

## 4. UI Skin — `ide-skin\thunder-skin.css`

### 4.1 Token Warna di `:root`

Semua warna skin diambil dari variabel ini. Ganti nilainya di sini dulu, lalu samakan warna di `ide-theme` dan `agent-plugin` (lihat §5) supaya tidak belang.

| Variabel | Default | Peran |
| --- | --- | --- |
| `--th-bg` | `#15130E` | Kanvas editor / tab aktif |
| `--th-surface-lowest` | `#100E09` | Menu, input, dropdown |
| `--th-surface-low` | `#1E1B16` | Sidebar, panel, terminal, activity bar |
| `--th-surface` | `#221F1A` | Title bar, tab strip, surface container |
| `--th-surface-high` | `#2C2A24` | Hover / elevasi |
| `--th-surface-highest` | `#37342F` | Elevasi tertinggi |
| `--th-outline` | `#4E4635` | Garis tepi / border |
| `--th-outline-strong` | `#9A907B` | Teks redup |
| `--th-fg` | `#E8E2D9` | Teks utama |
| `--th-fg-muted` | `#D1C5AE` | Teks sekunder |
| `--th-fg-dim` | `#9A907B` | Teks paling redup |
| `--th-primary` | `#FFE9B7` | Aksen terang (link, highlight, judul) |
| `--th-on-primary` | `#3E2E00` | Teks di atas aksen terang |
| `--th-primary-container` | `#F7C948` | Aksen utama (fokus, tombol emas, garis tab aktif) |
| `--th-on-primary-container` | `#6D5400` | Teks di atas aksen utama |
| `--th-secondary` | `#F6BE40` | Aksen sekunder (keyword) |
| `--th-secondary-container` | `#BD8B00` | Pill aktif, status bar, seleksi |
| `--th-on-secondary-container` | `#3B2900` | Teks di atas status bar emas |
| `--th-star-gold` | `#FFD670` | Kilau bintang / angka |
| `--th-orange` | `#FF8D3E` | Percikan oranye |
| `--th-font` | Commissioner | Font UI |
| `--th-headline` | Mona Sans | Font judul |
| `--th-mono` | Reddit Mono | Font kode / path |
| `--th-hero` | `url("./thunder-hero.webp")` | Gambar hero welcome + header tab |

Warna error/sukses sintaks (`#FFB4AB`, `#B5CE8A`, `#D9B8E8`, `#FFE6D8`) ada di JSON tema, bukan di `:root`.

### 4.2 Struktur Bagian CSS

| Bagian | Baris (±) | Isi |
| --- | --- | --- |
| `@font-face` | 13–33 | Definisi 3 font dari `./thunder-fonts/` |
| `:root` | 35–60 | Token warna + font + hero |
| `1. WORKBENCH BASE` | 62–77 | Background dasar editor |
| `2. TITLE BAR` | 78–144 | Title bar, logo kotak emas (SVG data URI), menu, window title |
| `3. ACTIVITY BAR` | 145–221 | Tombol activity bar, pill aktif emas, badge |
| `4. SIDEBARS / AUX PANE / EDITOR SURFACES / STATUS BAR` | 222–314 | Sidebar, tab strip + artwork header + scrim, breadcrumb, status bar emas |
| `5. WELCOME / EMPTY EDITOR — THUNDER HERO` | 315–687 | Hero welcome, badge, judul, tombol Open Folder / Clone, kartu Workspaces & Google Extensions |
| `6. PIXEL LIGHTNING ACCESSORIES` | 688–736 | Petir pixel di atas divider **Outline** (kiri 26×14, kanan 40×32) dan overlay petir di kartu composer **chat** (64×36) |
| `7. SMALL POLISH` | 737–akhir | Scrollbar, detail kecil lain |

### 4.3 Detail Aksesoris (Bagian 6)

- **Header / tab strip** ada di bagian 4: `.tabs-and-actions-container:not(.empty)` memakai `background-image` 3 lapis — scrim kiri→kanan `rgba(34,31,26,.85/.6/.4)`, lapisan gelap 50%, lalu `var(--th-hero)` dengan `background-position: 50% 20%`, `background-size: cover`. Tab nonaktif `rgba(34,31,26,.88)`, tab aktif solid `#15130E` (dari token tema) + garis atas emas.
- **Petir di folder/Explorer**: dipasang sebagai `::before` (petir besar 40×32) dan `::after` (petir kecil 26×14) pada `.split-view-view:has(> .pane > .pane-header[aria-label="Outline Section"])`, `bottom: 100%`, `right/left: 8px`. Tidak mengubah layout pane.
- **Petir di chat**: UI chat berjalan di iframe webview cross-origin (`http://127.0.0.1:<port>` dari `agy.exe`), jadi TIDAK bisa di-style langsung. Overlay dipasang di `.part.auxiliarybar::after` (64×36, `right: 29px`, `bottom: 89px`, `z-index: 100`, `pointer-events: none`) — hasil hitungan dari posisi kartu composer (iframe lokal: kartu kanan ≈ 17px dari tepi, bolt `-right-3` = 12px, padding pane 16px → 29px; bawah ≈ 89px). Kalau ukuran/posisi composer berubah karena update Antigravity, angka ini yang disetel.
- SVG petir ditulis sebagai `data:image/svg+xml,...` (URL-encoded). Warna di dalamnya memakai `%23RRGGBB`; `shape-rendering='crispEdges'` bikin pixel-nya tajam. Kalau mau ganti warna petir, ganti semua `fill='%23XXXXXX'` di URL tersebut (atau buat ulang SVG-nya).

### 4.4 Mengganti Gambar Hero / Artwork

1. Siapkan gambar (PNG/JPG/WebP). Rekomendasi lebar ≤ 1600px, rasio landscape, area penting di tengah-atas (karena `object-position: 50% 20%`).
2. Konversi ke **WebP** dan timpa `ide-skin\thunder-hero.webp`. Target ukuran < 300 KB (sekarang ±126 KB). Contoh dengan Python + Pillow:

   ```python
   from PIL import Image
   img = Image.open("gambar-baru.png").convert("RGB")
   img.save(r"D:\tema-antigrafity\ide-skin\thunder-hero.webp", "WEBP", quality=82, method=6)
   ```

   Tanpa Python: pakai Squoosh (web), `magick`, atau `cwebp`.
3. File yang sama dipakai untuk hero welcome **dan** artwork header tab strip — tidak perlu file terpisah.
4. Installer menyalin file ini apa adanya; tidak ada konversi otomatis.

---

## 5. Color Theme — `ide-theme\`

- `themes\thunder-black-gold-theme.json` berisi:
  - `name` (string) — samakan dengan label di `package.json`.
  - `type` — biarkan `"dark"` (skin ini didesain untuk gelap).
  - `colors` — **310** key warna workbench VS Code.
  - `tokenColors` — **23** aturan syntax (comment, keyword, string, number, function, type, variable, property, punctuation, dll.).
  - `semanticTokenColors` — **11** token semantik (`function`, `method`, `class`, `type`, `interface`, `enumMember`, `property`, `parameter`, `namespace`, `variable.readonly`, `decorator`).
- File ini harus JSON valid (tanpa komentar/trailing comma).

### 5.1 Padanan Warna UtamaSkin ↔ Theme JSON

Saat mengganti palet, ganti **semua** hex lama di ketiga file (CSS, theme JSON, plugin JSON). Peta hex → jumlah key di `colors`:

| Hex | Token | Jumlah key `colors` | Contoh key |
| --- | --- | --- | --- |
| `#15130E` | `--th-bg` | 11 | `editor.background`, `tab.activeBackground`, `editorGutter.background`, `breadcrumb.background`, `editorGroup.emptyBackground` |
| `#100E09` | `--th-surface-lowest` | 9 | `menu.background`, `input.background`, `dropdown.background`, `quickInput.background` |
| `#1E1B16` | `--th-surface-low` | 16 | `activityBar.background`, `sideBar.background`, `sideBarSectionHeader.background`, `titleBar.inactiveBackground`, `terminal.background` |
| `#221F1A` | `--th-surface` | 14 | `titleBar.activeBackground`, `editorGroupHeader.tabsBackground`, `tab.inactiveBackground`, `textCodeBlock.background` |
| `#2C2A24` | `--th-surface-high` | 10 | `tab.hoverBackground`, `list.hoverBackground`, `menubar.selectionBackground` |
| `#37342F` | `--th-surface-highest` | 2 | `window.inactiveBorder`, `editorWhitespace.foreground` |
| `#4E4635` | `--th-outline` | 40 | `titleBar.border`, `activityBar.border`, `sideBar.border`, `tab.border`, `panel.border`, `menu.border` |
| `#9A907B` | `--th-fg-dim` / `--th-outline-strong` | 13 | `descriptionForeground`, `tab.inactiveForeground`, `breadcrumb.foreground` |
| `#E8E2D9` | `--th-fg` | 26 | `foreground`, `titleBar.activeForeground`, `sideBar.foreground`, `editor.foreground` |
| `#D1C5AE` | `--th-fg-muted` | 4 | `icon.foreground`, `activityBar.foreground`, `tab.inactiveForeground` |
| `#FFE9B7` | `--th-primary` | 16 | `textLink.foreground`, `sideBarSectionHeader.foreground`, `list.highlightForeground` |
| `#F7C948` | `--th-primary-container` | 31 | `focusBorder`, `button.background`, `list.activeSelection...`, `editorCursor.foreground` |
| `#6D5400` | `--th-on-primary-container` | 4 | `button.foreground`, `badge.foreground`, `activityBarBadge.foreground` |
| `#F6BE40` | `--th-secondary` | 0 (hanya tokenColors) | keyword, storage, tag |
| `#BD8B00` | `--th-secondary-container` | 15 | `selection.background`, `activityBar.activeBackground`, `list.activeSelectionBackground`, `statusBar.background` |
| `#3B2900` | `--th-on-secondary-container` | 15 | `statusBar.foreground`, `list.activeSelectionForeground`, `menu.selectionForeground` |
| `#FFD670` | `--th-star-gold` | 1 + tokenColors | `editorBracketHighlight.foreground2`, angka/konstanta |
| `#FF8D3E` | `--th-orange` | 2 + tokenColors | `editorBracketHighlight.foreground3`, regex/escape |

Hex tambahan khusus sintaks: `#FFE6D8` (string), `#D9B8E8` (class/type/builtin), `#B5CE8A` (inserted/success), `#FFB4AB` (error/deleted), `#00000066` (shadow), `#00000000` (transparan).

### 5.2 Resep Ganti Palet (manual atau AI)

1. Tentukan palet baru: minimal 8 warna inti — background, surface-low, surface, surface-high, border, foreground, primary/accent, secondary/selection. Jaga kontras teks (≥ 4.5:1 untuk teks utama).
2. Update `:root` di `ide-skin\thunder-skin.css`.
3. Ganti hex lama → hex baru di `ide-theme\themes\thunder-black-gold-theme.json` (semua key `colors`, `tokenColors`, `semanticTokenColors`). Bisa dengan find & replace per hex; hati-hati hex 8 digit seperti `#00000066` jangan sampai ikut rusak.
4. Update `agent-plugin\themes\thunder-dark.json` (`seeds` + `syntax`).
5. Beberapa nilai di CSS ditulis literal, bukan variabel: cari `rgba(34, 31, 26` (scrim header), `rgba(44, 42, 36` (hover tab), SVG data URI `%23FFE9B7` / `%23F7C948` / `%23FFD670` / `%23F6BE40` / `%23FF8D3E` / `%23BD8B00` (ikon & petir), dan `--th-hero` bila gambar diganti. Ganti juga jika palet berubah total.
6. Jalankan `INSTALL.cmd` lalu restart penuh.

> Tips untuk AI: setelah edit, validasi dengan `Get-Content <json> -Raw | ConvertFrom-Json` (harus tanpa error) dan `install.ps1 -Verify` (harus semua `[OK]`).

### 5.3 Resep Ganti Aksesoris Pixel

- Ganti bentuk/warna: edit SVG data URI di bagian 6 `thunder-skin.css` (atau buat SVG baru, URL-encode, tempel).
- Ganti posisi: `right`, `left`, `bottom`, `width`, `height` pada rule `::before`/`::after` terkait.
- Kalau ingin aksen tambahan di area lain: ikuti pola yang sama — dekorasi dipasang sebagai pseudo-element `pointer-events: none` di elemen workbench yang stabil; jangan menambah elemen DOM dari JS kalau bisa dihindari.

### 5.4 Resep Ganti Font (opsional)

Timpa file di `ide-skin\fonts\` dengan nama yang sama (`mona-sans-600.woff2`, `commissioner.woff2`, `reddit-mono.woff2`), atau ubah `@font-face` + variabel `--th-font` / `--th-headline` / `--th-mono` di CSS. Format wajib `woff2` (installer menyalin `fonts\*.woff2`).

---

## 6. Agent Plugin — `agent-plugin\`

- `plugin.json`: `name` (nama folder tujuan), `description`.
- `themes\thunder-dark.json`:
  - `seeds`: `background`, `foreground`, `primary`, `primaryForeground`, `codeForeground`, `sidebar`, `card`, `homeGlow`, `border`, `cardBorder`, `link`, `success`, `warning`, `error`.
  - `syntax`: `comment`, `punctuation`, `property`, `deleted`, `inserted`, `tag`, `constant`, `number`, `string`, `attrName`, `builtin`, `operator`, `variable`, `attrValue`, `keyword`, `function`, `className`, `regex`.
- Warna di sini sebaiknya mengikuti palet yang sama dengan `ide-skin` + `ide-theme`. Minimal samakan `background` = `--th-bg`, `sidebar` = `--th-surface-low`, `card` = `--th-surface`, `primary` = `--th-primary-container`, `foreground` = `--th-fg`, `border` = `--th-outline`.
- Panel chat tidak bisa di-style lewat CSS workbench selain overlay aksesoris petir; warna UI chat sepenuhnya dari plugin ini.

---

## 7. Installer

```powershell
# pasang / update semua lapisan (atau klik INSTALL.cmd)
powershell -ExecutionPolicy Bypass -File "D:\tema-antigrafity\install.ps1"

# cek status tanpa mengubah apa pun (atau klik VERIFY.cmd)
powershell -ExecutionPolicy Bypass -File "D:\tema-antigrafity\install.ps1" -Verify

# uninstall semua lapisan (atau klik UNINSTALL.cmd)
powershell -ExecutionPolicy Bypass -File "D:\tema-antigrafity\install.ps1" -Uninstall
```

Opsi tambahan:

| Parameter | Fungsi |
| --- | --- |
| `-SkipSkin` / `-SkipTheme` / `-SkipAgentPlugin` | Lewati salah satu lapisan |
| `-IdeDir "<path>"` | Override lokasi instalasi Antigravity IDE (default `%LOCALAPPDATA%\Programs\Antigravity IDE`) |
| `-ExtensionsDir "<path>"` | Override folder extensions (default `%USERPROFILE%\.antigravity-ide\extensions`) |
| `-ProfileDir "<path>"` | Override folder User profile (default `%APPDATA%\Antigravity IDE\User`) |
| `-PluginsDir "<path>"` | Override folder plugin agen (default `%USERPROFILE%\.gemini\config\plugins`) |

Yang dilakukan installer root saat install:
1. Memanggil `ide-skin\install.ps1` → backup file asli (`.thunder.bak`), salin CSS/JS/hero/fonts, sisipkan link CSS + import JS (idempoten), update checksum 4 file di `product.json`.
2. Menulis `THEME_STATUS_LABEL` & `THEME_STATUS_ICON` di **salinan terinstal** `thunder-skin.js` sesuai `theme.config.json` (file sumber tidak diubah).
3. Membaca `ide-theme\package.json` → menghapus folder versi lama milik extension ini, menyalin folder tema, mendaftar di `extensions.json` (entri extension lain dipertahankan), set `workbench.colorTheme` di `settings.json` (setting lain dipertahankan).
4. Menyalin `agent-plugin\` ke folder plugins sesuai `name` di `plugin.json`.

**Setelah install/uninstall: tutup SEMUA jendela Antigravity IDE lalu buka lagi (restart penuh, bukan `Reload Window`).** Proses yang sedang jalan menyimpan checksum lama di memori; restart penuh mencegah peringatan *"installation appears to be corrupt"*.

---

## 8. Aturan Wajib untuk AI (Batasan Teknis)

1. **Edit hanya di folder kit.** Jangan pernah menulis langsung ke folder instalasi Antigravity IDE, `extensions\`, `extensions.json`, `settings.json`, atau `product.json` — installer yang mengurus semuanya.
2. **Jangan patch `agy.exe`** atau file binary lain. UI chat ada di dalam `agy.exe` (server `http://127.0.0.1:<port>`), jadi satu-satunya jalur styling chat adalah `agent-plugin\` + overlay CSS di `.part.auxiliarybar`.
3. **Jangan hapus `!important` secara massal** di `thunder-skin.css`; mayoritas rule perlu itu untuk mengalahkan style bawaan workbench.
4. **Jangan ganti nama teknis** yang disebut di §2 kecuali kamu ikut mengubah semua referensinya di CSS/JS/installer. Untuk nama tampilan, pakai §3.
5. **Hero wajib WebP** dan tetap ringan (target < 300 KB, lebar ≤ 1600px). Jangan menaruh PNG/JPG 1–2 MB di `ide-skin\`.
6. **Jangan menghapus/menimpa backup `.thunder.bak`** di folder workbench; uninstall membutuhkannya untuk mengembalikan file asli.
7. **JSON harus valid** — jangan tambahkan komentar atau trailing comma di file tema/plugin/config.
8. **Jangan pakai `ConvertFrom-Json` yang di-pipe langsung ke `@(...)` di PowerShell 5.1** saat mengedit array `extensions.json` (bikin array bersarang). Ikuti pola yang sudah ada di `install.ps1`.
9. **Setelah custom, jalankan installer + `-Verify`.** Kalau `-Verify` gagal, perbaiki dulu sebelum menyerahkan hasil.
10. **Jangan restart/launch IDE milik user tanpa izin** kalau sedang dipakai; cukup ingatkan user untuk restart penuh.

---

## 9. Checklist QA Setelah Custom

- [ ] `Get-Content <file.json> -Raw | ConvertFrom-Json` sukses untuk semua JSON yang diubah.
- [ ] `install.ps1` selesai tanpa error.
- [ ] `install.ps1 -Verify` → semua `[OK]`, termasuk `product.json checksum: 11 cocok, 0 beda`.
- [ ] Restart penuh Antigravity IDE, lalu cek visual:
  - [ ] Welcome screen: hero baru, badge, tombol emas, kartu Workspaces.
  - [ ] Tab strip: artwork header terlihat di belakang tab, tab aktif hitam + garis atas aksen.
  - [ ] Explorer: petir kecil di kiri & petir besar di kanan di atas divider **OUTLINE**.
  - [ ] Chat: petir 64×36 di pojok kanan-atas kartu composer, tidak menghalangi klik (pointer-events none).
  - [ ] Status bar: warna & label sesuai `theme.config.json`; tidak ada toast *"installation appears to be corrupt"*.
  - [ ] Terminal: background & teks terbaca jelas.
  - [ ] Syntax editor: keyword/string/function/comment tetap kontras.
- [ ] Uninstall test (opsional, di mesin tes): `-Uninstall` mengembalikan file asli & membersihkan extension/plugin.

---

## 10. Troubleshooting

| Gejala | Penyebab & solusi |
| --- | --- |
| Muncul *"installation appears to be corrupt"* | IDE belum di-restart penuh setelah install → tutup semua jendela lalu buka lagi. Kalau tetap muncul, jalankan `install.ps1` ulang lalu restart. |
| Aksesoris tidak muncul | CSS lama masih ter-cache di proses IDE → restart penuh. Pastikan `VERIFY.cmd` semua `[OK]`. Kalau setelah update Antigravity selector berubah, inspeksi DOM via DevTools dan sesuaikan selector di bagian 6. |
| Petir chat meleset posisinya | Ukuran/posisi composer chat berubah → sesuaikan `right` / `bottom` pada `.part.auxiliarybar::after`. |
| Warna sebagian masih lama | Ada hex lama yang belum diganti di salah satu dari 3 file, atau nilai literal di CSS (lihat §5.2 langkah 5). |
| Extension tema tidak muncul di IDE | Cek `VERIFY.cmd`; pastikan entri `extensions.json` ada dan `workbench.colorTheme` sama dengan `label` di `package.json`. Restart penuh. |
| Gagal setelah update Antigravity IDE | Jalankan `INSTALL.cmd` lagi; installer memperbarui backup otomatis saat file workbench kembali bersih. Kalau versi update mengubah struktur HTML, periksa marker CSS/JS di `ide-skin\install.ps1`. |
| Mau balik ke tampilan asli | Jalankan `UNINSTALL.cmd`, lalu restart penuh. |

---

## 11. Referensi Desain

- `referensi\stitch-mockups\antigravity_ide_starlight_theme\` — mockup welcome screen (hero, tombol, kartu Workspaces).
- `referensi\stitch-mockups\antigravity_ide_code_editor_thunder\` — mockup editor (tab strip + artwork header, petir di atas Outline, petir di composer chat, status bar, terminal list).
- `referensi\stitch-mockups\antigravity_ide_integrated_terminal_thunder\` — mockup terminal.
- `referensi\hasil\` — screenshot implementasi nyata di Antigravity IDE (pembanding saat menilai hasil custom).
- Setiap folder mockup berisi `code.html` (Tailwind + token warna + SVG petir asli) dan `screen.png` (pratinjau).
