param(
  [switch]$Uninstall,
  [string]$IdeDir = ""
)

$ErrorActionPreference = "Stop"

if (-not $IdeDir) {
  $IdeDir = Join-Path $env:LOCALAPPDATA "Programs\Antigravity IDE"
}
$workbenchDir = Join-Path $IdeDir "resources\app\out\vs\code\electron-browser\workbench"
$productJson  = [System.IO.Path]::GetFullPath((Join-Path $workbenchDir "..\..\..\..\..\product.json"))
$scriptDir    = Split-Path -Parent $MyInvocation.MyCommand.Path
$utf8NoBom    = New-Object System.Text.UTF8Encoding($false)

if (-not (Test-Path $workbenchDir)) {
  throw "Folder Antigravity IDE workbench tidak ditemukan di: $workbenchDir"
}
if (-not (Test-Path $productJson)) {
  throw "product.json tidak ditemukan di: $productJson"
}

$htmlTargets = @("workbench.html", "workbench-jetski-agent.html")
$jsTargets   = @("workbench.js", "jetskiAgent.js")
$allTargets  = $htmlTargets + $jsTargets

# Paths relative to resources/app/out, as used in product.json -> checksums
$checksumKeys = @{
  "workbench.html"               = "vs/code/electron-browser/workbench/workbench.html"
  "workbench.js"                 = "vs/code/electron-browser/workbench/workbench.js"
  "workbench-jetski-agent.html"  = "vs/code/electron-browser/workbench/workbench-jetski-agent.html"
  "jetskiAgent.js"               = "vs/code/electron-browser/workbench/jetskiAgent.js"
}

$assetFiles       = @("thunder-skin.css", "thunder-skin.js", "thunder-hero.webp")
$legacyAssetFiles = @("sky-greenhouse-skin.css", "sky-greenhouse-skin.js", "sky-greenhouse-hero.png")
$fontDirName      = "thunder-fonts"
$legacyFontDirName = "sky-greenhouse-fonts"

$cssLinkId     = "thunder-skin-css"
$cssLinkTag    = '	<link id="thunder-skin-css" rel="stylesheet" href="./thunder-skin.css">'
$jsImportLine  = 'import "./thunder-skin.js"; // THUNDER-SKIN'
$legacyHtmlMarker = 'id="sgh-skin-css"'
$legacyJsMarker   = '// SGH-SKIN'
$backupSuffix       = ".thunder.bak"
$legacyBackupSuffix = ".sgh.bak"

function Get-FileSha256Base64([string]$path) {
  $sha = [System.Security.Cryptography.SHA256]::Create()
  try {
    # Antigravity stores unpadded base64 SHA-256 (no trailing '=').
    return [Convert]::ToBase64String($sha.ComputeHash([System.IO.File]::ReadAllBytes($path))).TrimEnd('=')
  } finally {
    $sha.Dispose()
  }
}

# product.json stores SHA-256 (base64) of every integrity-checked workbench file.
# Whenever a file is patched (or restored) we must refresh its checksum, otherwise
# Antigravity IDE shows "Your Antigravity IDE installation appears to be corrupt".
function Update-ProductChecksums([string[]]$files) {
  $text = [System.IO.File]::ReadAllText($productJson, [System.Text.Encoding]::UTF8)
  foreach ($f in $files) {
    $p = Join-Path $workbenchDir $f
    if (-not (Test-Path $p)) { continue }
    $key = $checksumKeys[$f]
    $hash = Get-FileSha256Base64 $p
    $pattern = '("' + [regex]::Escape($key) + '"\s*:\s*")[^"]*(")'
    if ([regex]::IsMatch($text, $pattern)) {
      # Use a MatchEvaluator so base64 hashes starting with digits are never
      # misread as regex replacement group references.
      $evaluator = [System.Text.RegularExpressions.MatchEvaluator]{
        param($m)
        return $m.Groups[1].Value + $hash + $m.Groups[2].Value
      }
      $text = [regex]::Replace($text, $pattern, $evaluator)
    } else {
      Write-Host "[WARN] Entry checksum tidak ditemukan untuk $key"
    }
  }
  [System.IO.File]::WriteAllText($productJson, $text, $utf8NoBom)

  # Verify
  $parsed = $text | ConvertFrom-Json
  foreach ($f in $files) {
    $p = Join-Path $workbenchDir $f
    if (-not (Test-Path $p)) { continue }
    $key = $checksumKeys[$f]
    $actual = Get-FileSha256Base64 $p
    $stored = $parsed.checksums.$key
    if ($stored -eq $actual) {
      Write-Host "[OK] Checksum cocok: $f"
    } else {
      Write-Host "[WARN] Checksum TIDAK cocok: $f"
    }
  }
}

function Remove-SkinAssets {
  foreach ($asset in ($assetFiles + $legacyAssetFiles)) {
    $p = Join-Path $workbenchDir $asset
    if (Test-Path $p) {
      Remove-Item $p -Force
      Write-Host "[OK] Removed $asset"
    }
  }
  foreach ($dir in @($fontDirName, $legacyFontDirName)) {
    $fontDir = Join-Path $workbenchDir $dir
    if (Test-Path $fontDir) {
      Remove-Item $fontDir -Recurse -Force
      Write-Host "[OK] Removed $dir/"
    }
  }
}

if ($Uninstall) {
  foreach ($f in $allTargets) {
    $target = Join-Path $workbenchDir $f
    $bak = "$target$backupSuffix"
    if (-not (Test-Path $bak)) { $bak = "$target$legacyBackupSuffix" }
    if (Test-Path $bak) {
      Copy-Item $bak $target -Force
      Remove-Item $bak -Force
      Write-Host "[OK] Restored $f dari backup."
    }
  }
  # Restored files are the originals again: recompute their product.json checksums.
  Update-ProductChecksums $allTargets
  Remove-SkinAssets
  Write-Host "`n[SELESAI] Thunder Theme UI Skin berhasil di-uninstall."
  Write-Host "PENTING: Tutup SEMUA jendela Antigravity IDE lalu buka lagi (bukan cuma Reload Window) agar manifest baru terbaca."
  exit 0
}

# Required skin source files
foreach ($src in @("thunder-skin.css", "thunder-skin.js", "thunder-hero.webp")) {
  if (-not (Test-Path (Join-Path $scriptDir $src))) {
    throw "File skin '$src' tidak ditemukan di folder: $scriptDir"
  }
}

# 1. Backup originals once (refresh backup if IDE was updated / files are clean again)
foreach ($f in $allTargets) {
  $target = Join-Path $workbenchDir $f
  if (-not (Test-Path $target)) { continue }
  $bak = "$target$backupSuffix"
  $legacyBak = "$target$legacyBackupSuffix"
  $content = [System.IO.File]::ReadAllText($target, [System.Text.Encoding]::UTF8)
  if ($htmlTargets -contains $f) {
    $hasMarker = $content.Contains("id=`"$cssLinkId`"")
    $hasLegacyMarker = $content.Contains($legacyHtmlMarker)
  } else {
    $hasMarker = $content.Contains("// THUNDER-SKIN")
    $hasLegacyMarker = $content.Contains($legacyJsMarker)
  }

  # Automatic migration: if the old greenhouse skin is still injected but its
  # clean backup exists, restore the clean original before backing it up.
  if ($hasLegacyMarker -and (Test-Path $legacyBak)) {
    Copy-Item $legacyBak $target -Force
    Remove-Item $legacyBak -Force
    Write-Host "[OK] Skin lama terdeteksi: $f dipulihkan dari backup lama."
    $content = [System.IO.File]::ReadAllText($target, [System.Text.Encoding]::UTF8)
    if ($htmlTargets -contains $f) {
      $hasMarker = $content.Contains("id=`"$cssLinkId`"")
    } else {
      $hasMarker = $content.Contains("// THUNDER-SKIN")
    }
    $hasLegacyMarker = $false
  }

  if ($hasLegacyMarker -and -not (Test-Path $bak)) {
    throw "File $f masih berisi skin lama (Sky Greenhouse) dan backup bersihnya tidak ada. Uninstall skin lama terlebih dahulu."
  }

  if ((-not (Test-Path $bak)) -or (-not $hasMarker)) {
    Copy-Item $target $bak -Force
    Write-Host "[OK] Backup dibuat/diperbarui: $f$backupSuffix"
  }
}

# 2. Copy skin assets into workbench ('self' origin for CSP)
Copy-Item (Join-Path $scriptDir "thunder-skin.css")  (Join-Path $workbenchDir "thunder-skin.css") -Force
Copy-Item (Join-Path $scriptDir "thunder-skin.js")   (Join-Path $workbenchDir "thunder-skin.js") -Force
Copy-Item (Join-Path $scriptDir "thunder-hero.webp") (Join-Path $workbenchDir "thunder-hero.webp") -Force

$fontSrc = Join-Path $scriptDir "fonts"
$fontDst = Join-Path $workbenchDir $fontDirName
if (Test-Path $fontSrc) {
  if (-not (Test-Path $fontDst)) { New-Item -ItemType Directory -Path $fontDst -Force | Out-Null }
  Copy-Item (Join-Path $fontSrc "*.woff2") $fontDst -Force
}
# Drop leftover assets from the previous greenhouse skin, if any.
foreach ($legacyAsset in $legacyAssetFiles) {
  $lp = Join-Path $workbenchDir $legacyAsset
  if (Test-Path $lp) { Remove-Item $lp -Force; Write-Host "[OK] Removed leftover $legacyAsset" }
}
$legacyFontDir = Join-Path $workbenchDir $legacyFontDirName
if (Test-Path $legacyFontDir) { Remove-Item $legacyFontDir -Recurse -Force; Write-Host "[OK] Removed leftover $legacyFontDirName/" }
Write-Host "[OK] Assets skin (CSS, JS, hero WebP, fonts) berhasil disalin ke workbench."

# 3. Inject stylesheet link before </head> in HTML entrypoints (idempotent)
foreach ($f in $htmlTargets) {
  $target = Join-Path $workbenchDir $f
  if (-not (Test-Path $target)) { continue }
  $content = [System.IO.File]::ReadAllText($target, [System.Text.Encoding]::UTF8)
  if (-not $content.Contains("id=`"$cssLinkId`"")) {
    $content = $content.Replace("</head>", "$cssLinkTag`n</head>")
    [System.IO.File]::WriteAllText($target, $content, $utf8NoBom)
    Write-Host "[OK] CSS link dipasang di $f"
  } else {
    Write-Host "[SKIP] CSS link sudah ada di $f"
  }
}

# 4. Append ES module import at end of JS bootstrap entrypoints (idempotent)
foreach ($f in $jsTargets) {
  $target = Join-Path $workbenchDir $f
  if (-not (Test-Path $target)) { continue }
  $content = [System.IO.File]::ReadAllText($target, [System.Text.Encoding]::UTF8)
  if (-not $content.Contains("// THUNDER-SKIN")) {
    $content = $content.TrimEnd() + "`n$jsImportLine`n"
    [System.IO.File]::WriteAllText($target, $content, $utf8NoBom)
    Write-Host "[OK] JS enhancer dipasang di $f"
  } else {
    Write-Host "[SKIP] JS enhancer sudah ada di $f"
  }
}

# 5. Refresh product.json checksums for every patched workbench file
Update-ProductChecksums $allTargets

Write-Host "`n[SELESAI] Thunder Theme UI Skin terpasang di Antigravity IDE."
Write-Host "PENTING: Tutup SEMUA jendela Antigravity IDE lalu buka lagi (bukan cuma Reload Window)."
Write-Host "Proses yang masih berjalan menyimpan checksum lama di memori, jadi restart penuh mencegah peringatan 'installation appears to be corrupt'."
