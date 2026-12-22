# Thunder Theme — UI Skin "Zenitsu / Thunder" untuk Antigravity IDE

Skin UI penuh bergaya **Thunder** (hitam obsidian + emas petir ala Zenitsu) untuk **Antigravity IDE**: permukaan gelap pekat, aksen emas, dan hero banner anime berformat WebP di halaman Welcome.

## Fitur Utama

- **Halaman Welcome ala Stitch**:
  - Hero banner Zenitsu (pedang petir emas di atas hitam) di bagian atas area editor, memudar mulus ke kanvas `#15130E` (bukan wallpaper fullscreen). Gambar sudah dikonversi ke **WebP**: dari PNG 1,69 MB menjadi ±126 KB (hemat ±92%). Gambar yang sama dipakai sebagai artwork di belakang header tab strip.
  - Badge lingkaran `#100E09` bergaris `#4E4635` dengan logo `A` emas `#FFE9B7`, judul **Antigravity IDE**, tombol emas **Open Folder** (`#F7C948` / teks `#6D5400`) dan **Clone Repository** gelap (`#221F1A` + border `#4E4635`).
  - Kartu **Workspaces** (`#1E1B16` + border `#4E4635`, nama workspace + path monospace), tautan **Show More...** emas `#FFE9B7` di tengah, dan kartu **Google Extensions** dengan ikon emas serta tombol **Download**.
- **Activity Bar & Title Bar**:
  - Activity bar `#1E1B16` dengan tombol membulat; item aktif memakai pill emas `#BD8B00` dan ikon gelap `#3B2900`.
  - Title bar `#221F1A` dengan garis bawah `#4E4635`; ikon aplikasi berupa kotak emas membulat berisi huruf `A` gelap.
- **Editor & Panel**:
  - Editor `#15130E`, sidebar/panel agen `#1E1B16`, tab strip `#221F1A` dengan artwork Zenitsu (opacity 50% + scrim gelap kiri→kanan) dan tab aktif `#15130E` bergaris atas emas `#F7C948`.
  - Status bar emas `#BD8B00` dengan teks `#3B2900`, plus label **Thunder Theme** di kanan (label & ikon bisa diganti lewat `theme.config.json` di folder induk kit).
  - Terminal terintegrasi `#1E1B16` dengan teks `#E8E2D9`, prompt/kursor kuning `#F7C948` / `#FFE9B7`.
- **Aksesoris Pixel-Lightning**:
  - Explorer/folder: petir kecil 26×14 di kiri dan petir besar 40×32 + percikan di kanan, menempel di atas divider **Outline**.
  - Chat: petir 64×36 + percikan di pojok kanan-atas kartu composer (overlay `.part.auxiliarybar::after`, `pointer-events: none`), karena UI chat berjalan di webview cross-origin.
- **Font**: Mona Sans (judul), Commissioner (UI), Reddit Mono (path/kode) — dibundel lokal di folder `fonts/`, jadi tetap tampil rapi tanpa internet.
- **Panel chat agen**: mengikuti palet tema gelap-emas lewat token tema VS Code (tanpa wallpaper/gambar).

## Cara Install / Update

Cara utama (memasang **semua** lapisan: skin + color theme + plugin chat, sekaligus menerapkan label dari `theme.config.json`):

```powershell
powershell -ExecutionPolicy Bypass -File "D:\tema-antigrafity\install.ps1"
```

Atau klik 2x `INSTALL.cmd` di folder induk kit. Kalau hanya ingin memasang skin ini saja:

```powershell
powershell -ExecutionPolicy Bypass -File "D:\tema-antigrafity\ide-skin\install.ps1"
```

Setelah itu **tutup SEMUA jendela Antigravity IDE lalu buka lagi** (restart penuh, bukan sekadar `Developer: Reload Window`).

> Kenapa harus restart penuh? Antigravity IDE memeriksa keaslian file workbench dengan checksum di `resources\app\product.json`. Installer ini otomatis memperbarui checksum untuk file yang dipatch, tetapi proses IDE yang sedang berjalan masih menyimpan manifest lama di memori. Restart penuh membuat manifest baru terbaca sehingga peringatan *"installation appears to be corrupt"* tidak muncul.

## Cara Uninstall (Kembalikan ke Original)

Semua lapisan: klik `UNINSTALL.cmd` di folder induk, atau:

```powershell
powershell -ExecutionPolicy Bypass -File "D:\tema-antigrafity\install.ps1" -Uninstall
```

Skin saja:

```powershell
powershell -ExecutionPolicy Bypass -File "D:\tema-antigrafity\ide-skin\install.ps1" -Uninstall
```

Lalu restart penuh Antigravity IDE.

## Isi Folder

| File | Fungsi |
| --- | --- |
| `install.ps1` | Installer skin saja: menyalin aset skin ke workbench, menyisipkan CSS/JS, dan memperbarui checksum di `product.json`. Menerima `-IdeDir` dan `-Uninstall`. |
| `thunder-skin.css` | Seluruh tampilan Thunder (welcome, title bar, activity bar, tab strip + artwork, status bar, terminal, font, aksesoris petir di Explorer & chat). 7 bagian bernomor — lihat `PANDUAN-CUSTOM.md` §4. |
| `thunder-skin.js` | Menambahkan label status bar (default **Thunder Theme**, ikon `zap`; installer root menimpa konstanta `THEME_STATUS_LABEL` / `THEME_STATUS_ICON` di salinan terinstal sesuai `theme.config.json`). |
| `thunder-hero.webp` | Hero banner Zenitsu untuk Welcome + artwork header tab strip (WebP ±126 KB, hasil konversi dari PNG 1,69 MB). |
| `fonts/` | Font Mona Sans, Commissioner, dan Reddit Mono (woff2). |

Panduan custom lengkap (palet, hero, nama tema, aksesoris, aturan untuk AI): [`..\PANDUAN-CUSTOM.md`](../PANDUAN-CUSTOM.md).

## Catatan

- Kalau Antigravity IDE selesai update versi, jalankan ulang `install.ps1` untuk memasang lagi skinnya (backup otomatis diperbarui).
- Tema warna VS Code-nya ada di folder `..\ide-theme` (source di `..\ide-theme`, dipasang otomatis oleh installer root).
- Tema agen ada di `..\agent-plugin` (dipasang otomatis ke `%USERPROFILE%\.gemini\config\plugins\<nama-plugin>` oleh installer root).
