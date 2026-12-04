# Fetch the exact FFmpeg binaries and corresponding source used for CI releases.
param(
  [Parameter(Mandatory)][ValidateSet('Binary', 'Source')][string]$Mode,
  [Parameter(Mandatory)][string]$Destination
)

$ErrorActionPreference = 'Stop'
$version = '9.0.2'
$baseUrl = "https://github.com/NevermindNilas/TAS-FFMPEG/releases/download/v$version"
$binaryName = "tas-ffmpeg-$version-win64.zip"
$sourceName = "tas-ffmpeg-$version-corresponding-source.tar.xz"

function Get-VerifiedAsset($name, $sha256, $directory) {
  $archive = Join-Path $directory $name
  & (Get-Command curl -CommandType Application -TotalCount 1).Source --fail --location --retry 3 --max-time 600 --silent --show-error --output $archive "$baseUrl/$name"
  if ($LASTEXITCODE -ne 0) { throw "Could not download $name" }
  if ((Get-FileHash -LiteralPath $archive -Algorithm SHA256).Hash -ne $sha256) {
    throw "SHA-256 mismatch for $name"
  }
  return $archive
}

$destinationDir = (New-Item -ItemType Directory -Path $Destination -Force).FullName
if ($Mode -eq 'Source') {
  Get-VerifiedAsset $sourceName '539994be99dfbe0a6aa4d56f4d6d024dee92f655f146172d1935177377b0b1ee' $destinationDir
  return
}

# Do not mix a developer's local FFmpeg build with the CI build's DLLs and licenses.
$existing = Get-ChildItem -LiteralPath $destinationDir -Force | Where-Object {
  $_.Name -in @('ffmpeg.exe', 'ffprobe.exe', 'ffmpeg-licenses') -or $_.Extension -eq '.dll'
}
if ($existing) { throw "FFmpeg resources already exist in $destinationDir; use a fresh checkout or an empty directory." }

$staging = [IO.Directory]::CreateTempSubdirectory('video-convert-ffmpeg-').FullName
$zip = Get-VerifiedAsset $binaryName '148dfe8595ebf10a217d7e56fef732bcb2fabd3e33dfc4a37accf76f864ba19b' $staging
Expand-Archive -LiteralPath $zip -DestinationPath $staging
$distribution = Join-Path $staging "tas-ffmpeg-$version-win64"
$bin = Join-Path $distribution 'bin'
$files = @((Join-Path $bin 'ffmpeg.exe'), (Join-Path $bin 'ffprobe.exe'))
$dlls = @(Get-ChildItem -LiteralPath $bin -Filter '*.dll' -File)
if (-not $dlls) { throw 'The FFmpeg distribution is missing its runtime DLLs.' }
Copy-Item -LiteralPath ($files + $dlls.FullName) -Destination $destinationDir
Copy-Item -LiteralPath (Join-Path $distribution 'licenses') -Destination (Join-Path $destinationDir 'ffmpeg-licenses') -Recurse
