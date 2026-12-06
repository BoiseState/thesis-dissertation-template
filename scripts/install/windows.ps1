# Set up Windows to write a thesis with this template: TeX Live, VS Code
# with LaTeX Workshop, and optionally veraPDF.
#
# Run it from the template folder in PowerShell:
#
#   powershell -ExecutionPolicy Bypass -File scripts\install\windows.ps1
#
# Options: -NoEditor skips VS Code, -VeraPDF also installs veraPDF to check
# PDFs for accessibility, -NoBuild skips the test build at the end.

param(
  [switch]$NoEditor,
  [switch]$VeraPDF,
  [switch]$NoBuild
)

$ErrorActionPreference = 'Stop'
# The progress bar makes Invoke-WebRequest many times slower.
$ProgressPreference = 'SilentlyContinue'

# The class needs TeX Live 2025 or later to build a tagged PDF.
$MinYear = 2025
# The veraPDF version CI uses (the verapdf/cli Docker tag in the workflows).
$VeraPdfVersion = '1.30.4'
$Repo = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path

# CTAN mirrors to get TeX Live from. mirror.ctan.org sends each request to a
# mirror near you, but now and then that mirror answers with an error or a
# bot-check page instead of the file. So try it a few times, then try some
# big mirrors by name.
$CtanMirrors = @(
  'https://mirror.ctan.org', 'https://mirror.ctan.org', 'https://mirror.ctan.org',
  'https://mirrors.mit.edu/CTAN', 'https://mirrors.rit.edu/CTAN',
  'https://ctan.math.illinois.edu', 'https://mirror.math.princeton.edu/pub/CTAN'
)

function Say([string]$Message) {
  Write-Host ""
  Write-Host "==> $Message"
}

# Installers change PATH in the registry; read it back into this session.
function Update-SessionPath {
  $env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' +
    [Environment]::GetEnvironmentVariable('Path', 'User')
}

# Download a URL to a file once. Returns the URL it ended up at after
# redirects, or nothing if the download failed. Uses the curl.exe that comes
# with Windows 10 and later, since Invoke-WebRequest in Windows PowerShell
# 5.1 cannot retry or report the final URL the same way.
function Save-Url([string]$Url, [string]$OutFile) {
  $final = & curl.exe -fsSL --connect-timeout 20 -w '%{url_effective}' -o $OutFile $Url
  if ($LASTEXITCODE -ne 0) { return $null }
  return $final
}

# Download a URL to a file, trying again if the network or server fails.
function Save-UrlWithRetry([string]$Url, [string]$OutFile) {
  for ($try = 1; $try -le 4; $try++) {
    if (Save-Url $Url $OutFile) { return }
    Write-Host "Downloading $Url failed (try $try of 4)."
    if ($try -lt 4) { Start-Sleep -Seconds (10 * $try) }
  }
  throw "could not download $Url"
}

# Year of the TeX Live that lualatex comes from, or 0 if there is none.
function Get-TexLiveYear {
  if (-not (Get-Command lualatex -ErrorAction SilentlyContinue)) { return 0 }
  $line = (& lualatex --version 2>$null | Select-Object -First 1)
  if ($line -match 'TeX Live (\d{4})') { return [int]$Matches[1] }
  if ($line -match 'MiKTeX') {
    Write-Host 'MiKTeX is installed. TeX Live will be installed too; uninstall MiKTeX afterward so the two do not conflict.'
  }
  return 0
}

function Install-TexLive {
  Say 'Installing TeX Live (about 8 GB, this takes an hour or more)'
  $work = Join-Path $env:TEMP "install-tl-$(Get-Random)"
  New-Item -ItemType Directory -Path $work | Out-Null
  # Keep the first mirror that sends a real zip, and have install-tl get the
  # packages from that same mirror instead of a new random one.
  $tlnet = $null
  foreach ($mirror in $CtanMirrors) {
    Get-ChildItem -Path $work | Remove-Item -Recurse -Force
    $url = Save-Url "$mirror/systems/texlive/tlnet/install-tl.zip" "$work\install-tl.zip"
    if ($url) {
      try {
        Expand-Archive -Path "$work\install-tl.zip" -DestinationPath $work
        $tlnet = $url -replace '/install-tl\.zip$', ''
        break
      } catch {
        # Not a zip, most likely an error or bot-check page.
      }
    }
    Write-Host "Could not get the TeX Live installer from $mirror, trying another mirror."
  }
  if (-not $tlnet) { throw 'no CTAN mirror would send the TeX Live installer' }
  Write-Host "Installing from $tlnet"
  $dir = Get-ChildItem -Path $work -Directory -Filter 'install-tl-*' | Select-Object -First 1
  & "$($dir.FullName)\install-tl-windows.bat" -no-gui -no-interaction -scheme full -paper letter -repository $tlnet
  if ($LASTEXITCODE -ne 0) { throw "the TeX Live installer failed with exit code $LASTEXITCODE" }
  Remove-Item -Recurse -Force $work
  Update-SessionPath
}

# Installs a package with winget, then checks that its command works.
# PowerShell does not stop on a failed external program, so check here.
function Install-WithWinget([string]$Id, [string]$Command) {
  if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    throw "winget is missing; install App Installer from the Microsoft Store, then run this script again"
  }
  winget install --id $Id --exact --silent --accept-package-agreements --accept-source-agreements
  $code = $LASTEXITCODE
  Update-SessionPath
  if (-not (Get-Command $Command -ErrorAction SilentlyContinue)) {
    throw "winget could not install $Id (exit code $code)"
  }
}

# Install the veraPDF GUI and command line into %LOCALAPPDATA%\verapdf with
# its own installer and add it to the user PATH. Needs Java.
function Install-VeraPDF {
  if (-not (Get-Command java -ErrorAction SilentlyContinue)) {
    Say 'Installing Java for veraPDF'
    Install-WithWinget 'EclipseAdoptium.Temurin.21.JRE' 'java'
  }
  $dest = Join-Path $env:LOCALAPPDATA 'verapdf'
  Say "Installing veraPDF into $dest"
  $work = Join-Path $env:TEMP "verapdf-$(Get-Random)"
  New-Item -ItemType Directory -Path $work | Out-Null
  $series = $VeraPdfVersion -replace '\.\d+$', ''
  Save-UrlWithRetry "https://software.verapdf.org/releases/$series/verapdf-greenfield-$VeraPdfVersion-installer.zip" `
    "$work\verapdf.zip"
  Expand-Archive -Path "$work\verapdf.zip" -DestinationPath $work
  $xml = @"
<?xml version="1.0" encoding="UTF-8" standalone="no"?>
<AutomatedInstallation langpack="eng">
  <com.izforge.izpack.panels.htmlhello.HTMLHelloPanel id="welcome"/>
  <com.izforge.izpack.panels.target.TargetPanel id="install_dir">
    <installpath>$dest</installpath>
  </com.izforge.izpack.panels.target.TargetPanel>
  <com.izforge.izpack.panels.packs.PacksPanel id="sdk_pack_select">
    <pack index="0" name="veraPDF GUI" selected="true"/>
    <pack index="1" name="veraPDF CLI" selected="true"/>
    <pack index="2" name="veraPDF Documentation" selected="false"/>
    <pack index="3" name="veraPDF Sample Plugins" selected="false"/>
  </com.izforge.izpack.panels.packs.PacksPanel>
  <com.izforge.izpack.panels.install.InstallPanel id="install"/>
  <com.izforge.izpack.panels.finish.FinishPanel id="finish"/>
</AutomatedInstallation>
"@
  Set-Content -Path "$work\auto-install.xml" -Value $xml -Encoding UTF8
  $jar = Get-ChildItem -Path $work -Recurse -Filter 'verapdf-izpack-installer-*.jar' | Select-Object -First 1
  & java -jar $jar.FullName "$work\auto-install.xml"
  if ($LASTEXITCODE -ne 0) { throw "the veraPDF installer failed with exit code $LASTEXITCODE" }
  Remove-Item -Recurse -Force $work
  $userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
  if (($userPath -split ';') -notcontains $dest) {
    [Environment]::SetEnvironmentVariable('Path', "$userPath;$dest", 'User')
  }
  Update-SessionPath
}

$year = Get-TexLiveYear
if ($year -ge $MinYear) {
  Say "TeX Live $year is already installed"
} else {
  Install-TexLive
}

if (-not $NoEditor) {
  if (Get-Command code -ErrorAction SilentlyContinue) {
    Say 'VS Code is already installed'
  } else {
    Say 'Installing VS Code'
    Install-WithWinget 'Microsoft.VisualStudioCode' 'code'
  }
  Say 'Installing the LaTeX Workshop extension for VS Code'
  & code --install-extension James-Yu.latex-workshop --force
  if ($LASTEXITCODE -ne 0) { throw "VS Code could not install LaTeX Workshop (exit code $LASTEXITCODE)" }
}

if ($VeraPDF) {
  Install-VeraPDF
}

$year = Get-TexLiveYear
if ($year -lt $MinYear) { throw "lualatex is still older than TeX Live $MinYear" }

# The first build also builds the font cache, which is slow, so it is better
# done now than when you are writing.
if (-not $NoBuild) {
  Say 'Building the template to make sure everything works'
  Push-Location $Repo
  try {
    & latexmk -interaction=nonstopmode -halt-on-error bsu-thesis-dissertation-template.tex | Out-Null
    if ($LASTEXITCODE -ne 0) { throw 'the test build failed, see bsu-thesis-dissertation-template.log' }
  } finally {
    Pop-Location
  }
  Write-Host "Built $Repo\bsu-thesis-dissertation-template.pdf"
}

Say "Done. TeX Live $year is ready."
Write-Host 'Open a new PowerShell window so it picks up the new PATH.'
