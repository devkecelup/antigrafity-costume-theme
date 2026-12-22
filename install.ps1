param(
  [switch]$Uninstall,
  [switch]$Verify,
  [switch]$SkipSkin,
  [switch]$SkipTheme,
  [switch]$SkipAgentPlugin,
  [string]$IdeDir = "",
  [string]$ExtensionsDir = "",
  [string]$ProfileDir = "",
  [string]$PluginsDir = ""
)

$ErrorActionPreference = "Stop"

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$explicitIdeDir = $PSBoundParameters.ContainsKey("IdeDir") -and -not [string]::IsNullOrWhiteSpace($IdeDir)

if (-not $IdeDir)       { $IdeDir       = Join-Path $env:LOCALAPPDATA "Programs\Antigravity IDE" }
if (-not $ExtensionsDir){ $ExtensionsDir = Join-Path $env:USERPROFILE ".antigravity-ide\extensions" }
if (-not $ProfileDir)   { $ProfileDir   = Join-Path $env:APPDATA "Antigravity IDE\User" }
if (-not $PluginsDir)   { $PluginsDir   = Join-Path $env:USERPROFILE ".gemini\config\plugins" }

$workbenchDir = Join-Path $IdeDir "resources\app\out\vs\code\electron-browser\workbench"
$productJson  = Join-Path $IdeDir "resources\app\product.json"
$appOutDir    = Join-Path $IdeDir "resources\app\out"
$utf8NoBom    = New-Object System.Text.UTF8Encoding($false)

$skinInstallScript = Join-Path $scriptDir "ide-skin\install.ps1"
$themeSrcDir       = Join-Path $scriptDir "ide-theme"
$pluginSrcDir      = Join-Path $scriptDir "agent-plugin"
$configPath        = Join-Path $scriptDir "theme.config.json"

$skinTargets = @(
  "workbench.html",
  "workbench-jetski-agent.html",
  "workbench.js",
  "jetskiAgent.js"
)
$skinChecksumKeys = @{
  "workbench.html"              = "vs/code/electron-browser/workbench/workbench.html"
  "workbench.js"                = "vs/code/electron-browser/workbench/workbench.js"
  "workbench-jetski-agent.html" = "vs/code/electron-browser/workbench/workbench-jetski-agent.html"
  "jetskiAgent.js"              = "vs/code/electron-browser/workbench/jetskiAgent.js"
}
$skinAssetFiles = @("thunder-skin.css", "thunder-skin.js", "thunder-hero.webp")
$skinFontDir    = "thunder-fonts"

function Write-Utf8([string]$path, [string]$text) {
  [System.IO.File]::WriteAllText($path, $text, $utf8NoBom)
}

function Read-JsonFile([string]$path) {
  return ([System.IO.File]::ReadAllText($path, [System.Text.Encoding]::UTF8) | ConvertFrom-Json)
}

function Get-FileSha256Base64([string]$path) {
  $sha = [System.Security.Cryptography.SHA256]::Create()
  try {
    return [Convert]::ToBase64String($sha.ComputeHash([System.IO.File]::ReadAllBytes($path))).TrimEnd('=')
  } finally {
    $sha.Dispose()
  }
}

function ConvertTo-JsString([string]$value) {
  $sb = New-Object System.Text.StringBuilder
  [void]$sb.Append('"')
  foreach ($ch in $value.ToCharArray()) {
    switch ($ch) {
      '\'  { [void]$sb.Append('\\') }
      '"'  { [void]$sb.Append('\"') }
      "`r" { [void]$sb.Append('\r') }
      "`n" { [void]$sb.Append('\n') }
      default { [void]$sb.Append($ch) }
    }
  }
  [void]$sb.Append('"')
  return $sb.ToString()
}

function Invoke-SkinInstaller([bool]$UninstallSkin) {
  if (-not (Test-Path $skinInstallScript)) {
    throw "Installer skin tidak ditemukan: $skinInstallScript"
  }
  $argList = @("-NoProfile", "-ExecutionPolicy", "Bypass", "-File", $skinInstallScript)
  if ($explicitIdeDir) { $argList += @("-IdeDir", $IdeDir) }
  if ($UninstallSkin)  { $argList += "-Uninstall" }
  & powershell @argList
  if ($LASTEXITCODE -ne 0) {
    throw "Installer skin gagal (exit code $LASTEXITCODE)."
  }
}

# ---------------------------------------------------------------------------
# Metadata from the kit (theme name / id / version come from the kit files,
# so renaming the theme only needs edits in ide-theme\package.json + plugin).
# ---------------------------------------------------------------------------
if (-not (Test-Path (Join-Path $themeSrcDir "package.json"))) {
  throw "File tema tidak ditemukan: $(Join-Path $themeSrcDir 'package.json')"
}
$pkg = Read-JsonFile (Join-Path $themeSrcDir "package.json")
$extId = "$($pkg.publisher).$($pkg.name)"
$extVersion = [string]$pkg.version
$themeEntry = $pkg.contributes.themes[0]
$themeLabel = [string]$themeEntry.label
$themeRelPath = ([string]$themeEntry.path) -replace '^\./', ''
$themeFilePath = Join-Path $themeSrcDir ($themeRelPath -replace '/', '\')

$statusLabel = $themeLabel
$statusIcon = "zap"
if (Test-Path $configPath) {
  try {
    $cfg = Read-JsonFile $configPath
    if ($cfg.statusLabel -and -not [string]::IsNullOrWhiteSpace([string]$cfg.statusLabel)) {
      $statusLabel = [string]$cfg.statusLabel
    }
    if ($cfg.statusIcon -and ([string]$cfg.statusIcon -match '^[a-z0-9-]+$')) {
      $statusIcon = [string]$cfg.statusIcon
    }
  } catch {
    throw "theme.config.json bukan JSON yang valid: $($_.Exception.Message)"
  }
}

$pluginName = $null
if (Test-Path (Join-Path $pluginSrcDir "plugin.json")) {
  try {
    $pluginJson = Read-JsonFile (Join-Path $pluginSrcDir "plugin.json")
    if ($pluginJson.name) { $pluginName = [string]$pluginJson.name }
  } catch {
    throw "agent-plugin\plugin.json bukan JSON yang valid: $($_.Exception.Message)"
  }
}

function Get-ExtensionTargetDir {
  return (Join-Path $ExtensionsDir "$extId-$extVersion")
}

# ---------------------------------------------------------------------------
# Color theme extension (source folder install — no VSIX needed)
# ---------------------------------------------------------------------------
function Install-ColorTheme {
  if (-not (Test-Path $themeFilePath)) {
    throw "File warna tema tidak ditemukan: $themeFilePath"
  }
  # Fail early if the color theme JSON is broken.
  $null = Read-JsonFile $themeFilePath

  if (-not (Test-Path $ExtensionsDir)) {
    New-Item -ItemType Directory -Path $ExtensionsDir -Force | Out-Null
  }
  $targetDir = Get-ExtensionTargetDir

  # Remove previous versions of this theme so the Extensions panel has no ghosts.
  $pattern = '^' + [regex]::Escape($extId) + '-'
  Get-ChildItem -LiteralPath $ExtensionsDir -Directory -Force -ErrorAction SilentlyContinue |
    Where-Object { $_.Name -match $pattern -and $_.Name -ne "$extId-$extVersion" } |
    ForEach-Object {
      Remove-Item -LiteralPath $_.FullName -Recurse -Force
      Write-Host "[OK] Versi lama tema dihapus: $($_.Name)"
    }

  if (Test-Path $targetDir) { Remove-Item -LiteralPath $targetDir -Recurse -Force }
  New-Item -ItemType Directory -Path $targetDir -Force | Out-Null

  # Copy source, skipping VSIX artifacts (not needed for a folder install).
  Get-ChildItem -LiteralPath $themeSrcDir -Force |
    Where-Object { $_.Extension -ne ".vsix" } |
    ForEach-Object { Copy-Item -LiteralPath $_.FullName -Destination $targetDir -Recurse -Force }

  # Register in extensions.json (preserve every other extension entry).
  $extJsonPath = Join-Path $ExtensionsDir "extensions.json"
  $entries = @()
  if (Test-Path $extJsonPath) {
    $raw = [System.IO.File]::ReadAllText($extJsonPath, [System.Text.Encoding]::UTF8)
    if (-not [string]::IsNullOrWhiteSpace($raw)) {
      # NOTE: do not pipe ConvertFrom-Json straight into @(...): in Windows
      # PowerShell 5.1 that wraps the whole JSON array as one nested item.
      $parsed = $raw | ConvertFrom-Json
      if ($parsed -is [System.Array]) { $entries = @($parsed) }
      elseif ($null -ne $parsed) { $entries = @($parsed) }
    }
  }
  $kept = @($entries | Where-Object { $_ -and $_.identifier -and ([string]$_.identifier.id).ToLower() -ne $extId.ToLower() })

  $fullTarget = [System.IO.Path]::GetFullPath($targetDir)
  $locPath = "/" + $fullTarget.Substring(0, 1).ToLower() + ($fullTarget.Substring(1) -replace '\\', '/')
  $newEntry = [pscustomobject]@{
    identifier       = [pscustomobject]@{ id = $extId }
    version          = $extVersion
    location         = [pscustomobject]@{ '$mid' = 1; path = $locPath; scheme = "file" }
    relativeLocation = "$extId-$extVersion"
    metadata         = [pscustomobject]@{
      isApplicationScoped = $false
      isMachineScoped     = $false
      isBuiltin           = $false
      installedTimestamp  = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds() * 1000
      pinned              = $true
      source              = "vsix"
    }
  }
  $newEntries = [object[]](@($kept) + @($newEntry))
  Write-Utf8 $extJsonPath (ConvertTo-Json -InputObject $newEntries -Depth 12 -Compress)
  Write-Host "[OK] Extension tema '$extId' v$extVersion terpasang di: $targetDir"

  # Point workbench.colorTheme at this theme (preserve other settings).
  if (-not (Test-Path $ProfileDir)) { New-Item -ItemType Directory -Path $ProfileDir -Force | Out-Null }
  $settingsPath = Join-Path $ProfileDir "settings.json"
  $settings = $null
  if (Test-Path $settingsPath) {
    $rawSettings = [System.IO.File]::ReadAllText($settingsPath, [System.Text.Encoding]::UTF8)
    if (-not [string]::IsNullOrWhiteSpace($rawSettings)) { $settings = $rawSettings | ConvertFrom-Json }
  }
  if ($null -eq $settings) { $settings = [pscustomobject]@{} }
  $settings | Add-Member -NotePropertyName "workbench.colorTheme" -NotePropertyValue $themeLabel -Force
  Write-Utf8 $settingsPath (ConvertTo-Json -InputObject $settings -Depth 50)
  Write-Host "[OK] workbench.colorTheme diset ke '$themeLabel'"
}

function Uninstall-ColorTheme {
  if (-not (Test-Path $ExtensionsDir)) { return }
  $pattern = '^' + [regex]::Escape($extId) + '-'
  Get-ChildItem -LiteralPath $ExtensionsDir -Directory -Force -ErrorAction SilentlyContinue |
    Where-Object { $_.Name -match $pattern } |
    ForEach-Object {
      Remove-Item -LiteralPath $_.FullName -Recurse -Force
      Write-Host "[OK] Folder extension tema dihapus: $($_.Name)"
    }

  $extJsonPath = Join-Path $ExtensionsDir "extensions.json"
  if (Test-Path $extJsonPath) {
    $raw = [System.IO.File]::ReadAllText($extJsonPath, [System.Text.Encoding]::UTF8)
    if (-not [string]::IsNullOrWhiteSpace($raw)) {
      $parsed = $raw | ConvertFrom-Json
      $entries = @()
      if ($parsed -is [System.Array]) { $entries = @($parsed) }
      elseif ($null -ne $parsed) { $entries = @($parsed) }
      $kept = [object[]]@($entries | Where-Object { $_ -and $_.identifier -and ([string]$_.identifier.id).ToLower() -ne $extId.ToLower() })
      $jsonOut = "[]"
      if ($kept.Count -gt 0) { $jsonOut = ConvertTo-Json -InputObject $kept -Depth 12 -Compress }
      Write-Utf8 $extJsonPath $jsonOut
      Write-Host "[OK] Entri '$extId' dihapus dari extensions.json"
    }
  }

  $settingsPath = Join-Path $ProfileDir "settings.json"
  if (Test-Path $settingsPath) {
    $rawSettings = [System.IO.File]::ReadAllText($settingsPath, [System.Text.Encoding]::UTF8)
    if (-not [string]::IsNullOrWhiteSpace($rawSettings)) {
      $settings = $rawSettings | ConvertFrom-Json
      $prop = $settings.PSObject.Properties["workbench.colorTheme"]
      if ($prop -and ([string]$prop.Value -eq $themeLabel)) {
        $settings.PSObject.Properties.Remove("workbench.colorTheme")
        Write-Utf8 $settingsPath (ConvertTo-Json -InputObject $settings -Depth 50)
        Write-Host "[OK] workbench.colorTheme dihapus dari settings.json"
      }
    }
  }
}

# ---------------------------------------------------------------------------
# Agent plugin (chat theme)
# ---------------------------------------------------------------------------
function Install-AgentPlugin {
  if (-not (Test-Path $pluginSrcDir)) { Write-Host "[SKIP] Folder agent-plugin tidak ada."; return }
  if (-not $pluginName) { throw "agent-plugin\plugin.json tidak berisi 'name'." }
  if (-not (Test-Path $PluginsDir)) { New-Item -ItemType Directory -Path $PluginsDir -Force | Out-Null }
  $target = Join-Path $PluginsDir $pluginName
  if (Test-Path $target) { Remove-Item -LiteralPath $target -Recurse -Force }
  New-Item -ItemType Directory -Path $target -Force | Out-Null
  Get-ChildItem -LiteralPath $pluginSrcDir -Force |
    ForEach-Object { Copy-Item -LiteralPath $_.FullName -Destination $target -Recurse -Force }
  Write-Host "[OK] Agent plugin '$pluginName' terpasang di: $target"
}

function Uninstall-AgentPlugin {
  if (-not $pluginName) { return }
  $target = Join-Path $PluginsDir $pluginName
  if (Test-Path $target) {
    Remove-Item -LiteralPath $target -Recurse -Force
    Write-Host "[OK] Agent plugin '$pluginName' dihapus."
  }
}

# ---------------------------------------------------------------------------
# Status bar label/icon are patched in the INSTALLED copy of thunder-skin.js
# (the kit source keeps the defaults; the installer writes theme.config.json).
# ---------------------------------------------------------------------------
function Set-InstalledStatusLabel {
  $jsPath = Join-Path $workbenchDir "thunder-skin.js"
  if (-not (Test-Path $jsPath)) { Write-Host "[WARN] thunder-skin.js belum terpasang, label dilewati."; return }
  $text = [System.IO.File]::ReadAllText($jsPath, [System.Text.Encoding]::UTF8)
  $labelJs = ConvertTo-JsString $statusLabel
  $iconJs = ConvertTo-JsString $statusIcon
  $text = [regex]::Replace($text, 'const THEME_STATUS_LABEL = "(?:[^"\\]|\\.)*";', [System.Text.RegularExpressions.MatchEvaluator]{
    param($m) "const THEME_STATUS_LABEL = $labelJs;"
  })
  $text = [regex]::Replace($text, 'const THEME_STATUS_ICON = "(?:[^"\\]|\\.)*";', [System.Text.RegularExpressions.MatchEvaluator]{
    param($m) "const THEME_STATUS_ICON = $iconJs;"
  })
  Write-Utf8 $jsPath $text
  Write-Host "[OK] Label status bar diset ke '$statusLabel' (ikon: $statusIcon)"
}

# ---------------------------------------------------------------------------
# Verify (no changes)
# ---------------------------------------------------------------------------
function Test-Installation {
  $script:verifyFailed = $false
  function Report([bool]$ok, [string]$msg) {
    if ($ok) { Write-Host "[OK]   $msg" } else { Write-Host "[WARN] $msg"; $script:verifyFailed = $true }
  }

  Write-Host "== 1. UI Skin (workbench) =="
  Report (Test-Path $workbenchDir) "Workbench: $workbenchDir"
  Report (Test-Path $productJson) "product.json: $productJson"
  foreach ($asset in $skinAssetFiles) {
    $p = Join-Path $workbenchDir $asset
    Report (Test-Path $p) "Aset terpasang: $asset"
  }
  if (Test-Path (Join-Path $workbenchDir $skinFontDir)) {
    $n = @(Get-ChildItem -LiteralPath (Join-Path $workbenchDir $skinFontDir) -Filter "*.woff2" -File).Count
    Report ($n -ge 1) "Font terpasang: $n file woff2"
  } else { Report $false "Folder $skinFontDir belum ada" }

  if (Test-Path $productJson) {
    $product = Read-JsonFile $productJson
    $okCount = 0; $badCount = 0
    foreach ($prop in $product.checksums.PSObject.Properties) {
      $p = Join-Path $appOutDir ($prop.Name -replace '/', '\')
      if ((Test-Path $p) -and ((Get-FileSha256Base64 $p) -eq [string]$prop.Value)) { $okCount++ } else { $badCount++; Write-Host "       mismatch: $($prop.Name)" }
    }
    Report ($badCount -eq 0) "product.json checksum: $okCount cocok, $badCount beda (total $($okCount + $badCount))"
  }

  foreach ($f in $skinTargets) {
    $p = Join-Path $workbenchDir $f
    if (-not (Test-Path $p)) { Report $false "File entrypoint hilang: $f"; continue }
    $content = [System.IO.File]::ReadAllText($p, [System.Text.Encoding]::UTF8)
    if ($f -like "*.html") { Report ($content.Contains('id="thunder-skin-css"')) "CSS link aktif di $f" }
    else { Report ($content.Contains("// THUNDER-SKIN")) "Import JS aktif di $f" }
  }

  $kitCss = Join-Path $scriptDir "ide-skin\thunder-skin.css"
  $instCss = Join-Path $workbenchDir "thunder-skin.css"
  if ((Test-Path $kitCss) -and (Test-Path $instCss)) {
    Report ((Get-FileSha256Base64 $kitCss) -eq (Get-FileSha256Base64 $instCss)) "CSS terpasang = sumber kit (hash sama)"
  }
  $kitHero = Join-Path $scriptDir "ide-skin\thunder-hero.webp"
  $instHero = Join-Path $workbenchDir "thunder-hero.webp"
  if ((Test-Path $kitHero) -and (Test-Path $instHero)) {
    Report ((Get-FileSha256Base64 $kitHero) -eq (Get-FileSha256Base64 $instHero)) "Hero WebP terpasang = sumber kit (hash sama)"
  }
  $instJs = Join-Path $workbenchDir "thunder-skin.js"
  if (Test-Path $instJs) {
    $jsText = [System.IO.File]::ReadAllText($instJs, [System.Text.Encoding]::UTF8)
    $expectedLabelLine = "const THEME_STATUS_LABEL = " + (ConvertTo-JsString $statusLabel) + ";"
    Report ($jsText.Contains($expectedLabelLine)) "Label status bar di JS terinstal: '$statusLabel'"
  }

  Write-Host "`n== 2. Color Theme (extension) =="
  $targetDir = Get-ExtensionTargetDir
  Report (Test-Path $targetDir) "Folder extension: $targetDir"
  $themeInstalled = Join-Path $targetDir ($themeRelPath -replace '/', '\')
  if (Test-Path $themeInstalled) {
    try { $null = Read-JsonFile $themeInstalled; Report $true "JSON tema valid: $themeRelPath" }
    catch { Report $false "JSON tema rusak: $themeRelPath" }
  } else { Report $false "File tema tidak ada di folder extension: $themeRelPath" }
  $extJsonPath = Join-Path $ExtensionsDir "extensions.json"
  if (Test-Path $extJsonPath) {
    $raw = [System.IO.File]::ReadAllText($extJsonPath, [System.Text.Encoding]::UTF8)
    $found = $false
    if (-not [string]::IsNullOrWhiteSpace($raw)) {
      $found = @(($raw | ConvertFrom-Json) | Where-Object { $_ -and $_.identifier -and ([string]$_.identifier.id).ToLower() -eq $extId.ToLower() -and [string]$_.version -eq $extVersion }).Count -gt 0
    }
    Report $found "extensions.json punya entri '$extId' v$extVersion"
  } else { Report $false "extensions.json tidak ditemukan di $ExtensionsDir" }
  $settingsPath = Join-Path $ProfileDir "settings.json"
  if (Test-Path $settingsPath) {
    $rawSettings = [System.IO.File]::ReadAllText($settingsPath, [System.Text.Encoding]::UTF8)
    $active = $null
    if (-not [string]::IsNullOrWhiteSpace($rawSettings)) { $active = ($rawSettings | ConvertFrom-Json)."workbench.colorTheme" }
    Report (([string]$active) -eq $themeLabel) "workbench.colorTheme = '$active' (target: '$themeLabel')"
  } else { Report $false "settings.json tidak ditemukan di $ProfileDir" }

  Write-Host "`n== 3. Agent Plugin (chat) =="
  if (-not (Test-Path $pluginSrcDir)) {
    Write-Host "[SKIP] Kit tidak punya folder agent-plugin."
  } elseif (-not $pluginName) {
    Report $false "agent-plugin\plugin.json tidak punya 'name'"
  } else {
    $target = Join-Path $PluginsDir $pluginName
    Report (Test-Path (Join-Path $target "plugin.json")) "Plugin terpasang: $target"
    $pluginThemes = @(Get-ChildItem -LiteralPath $target -Recurse -Filter "*.json" -File -ErrorAction SilentlyContinue)
    Report ($pluginThemes.Count -ge 2) "File plugin lengkap: $($pluginThemes.Count) JSON"
  }

  Write-Host ""
  if ($script:verifyFailed) {
    Write-Host "[HASIL] Ada yang belum sesuai (lihat [WARN] di atas). Jalankan INSTALL.cmd untuk memasang/memperbarui."
    return $false
  }
  Write-Host "[HASIL] Semua lapisan (skin, color theme, agent plugin) terpasang & checksum valid."
  return $true
}

# ===========================================================================
# MAIN
# ===========================================================================
if ($Uninstall) {
  if (-not $SkipTheme)       { Uninstall-ColorTheme }
  if (-not $SkipAgentPlugin) { Uninstall-AgentPlugin }
  if (-not $SkipSkin)        { Invoke-SkinInstaller $true }
  Write-Host "`n[SELESAI] Tema Antigravity IDE berhasil di-uninstall."
  Write-Host "Tutup SEMUA jendela Antigravity IDE lalu buka lagi (restart penuh, bukan Reload Window)."
  exit 0
}

if ($Verify) {
  $ok = Test-Installation
  if ($ok) { exit 0 } else { exit 1 }
}

# Install / update everything
if (-not $SkipSkin) {
  Write-Host "== Memasang UI Skin =="
  Invoke-SkinInstaller $false
  Write-Host ""
  Set-InstalledStatusLabel
  Write-Host ""
}
if (-not $SkipTheme) {
  Write-Host "== Memasang Color Theme =="
  Install-ColorTheme
  Write-Host ""
}
if (-not $SkipAgentPlugin) {
  Write-Host "== Memasang Agent Plugin =="
  Install-AgentPlugin
  Write-Host ""
}

Write-Host "`n[SELESAI] Tema '$themeLabel' terpasang."
Write-Host "PENTING: Tutup SEMUA jendela Antigravity IDE lalu buka lagi (restart penuh, bukan Reload Window)."
Write-Host "Cek status kapan saja dengan: powershell -ExecutionPolicy Bypass -File `"$PSCommandPath`" -Verify"
exit 0
