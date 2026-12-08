# Menerbitkan rilis aplikasi ke GitHub Releases. Pakai dari akar repo:
#   powershell -File tool/rilis.ps1
# Versi dan build dibaca dari app/pubspec.yaml (mis. 1.0.2+3). Catatan rilis
# diambil dari bagian "## 1.0.2+3" di app/assets/CHANGELOG.md.
$ErrorActionPreference = 'Stop'
$akar = Split-Path $PSScriptRoot -Parent
Set-Location $akar

$pubspec = Get-Content app/pubspec.yaml -Raw
if ($pubspec -notmatch '(?m)^version:\s*(\d+\.\d+\.\d+)\+(\d+)\s*$') { throw 'version di pubspec.yaml tidak terbaca.' }
$versi = $Matches[1]; $build = $Matches[2]
$tag = "v$versi+$build"

# Catatan rilis dari CHANGELOG.
$baris = Get-Content app/assets/CHANGELOG.md -Encoding utf8
$awal = [array]::IndexOf($baris, "## $versi+$build")
if ($awal -lt 0) { throw "CHANGELOG belum punya bagian '## $versi+$build'." }
$isi = @()
foreach ($b in $baris[($awal + 1)..($baris.Count - 1)]) { if ($b.StartsWith('## ')) { break }; $isi += $b }
$catatan = ($isi -join "`n").Trim()
if (-not $catatan) { throw 'Bagian CHANGELOG kosong.' }

# Tidak boleh menerbitkan dari pohon kerja yang kotor atau belum didorong.
if (git status --porcelain) { throw 'Ada perubahan yang belum di-commit.' }
git fetch origin main --quiet
if ((git rev-parse HEAD) -ne (git rev-parse origin/main)) { throw 'HEAD belum sama dengan origin/main. Push dulu.' }
# gh menulis ke stderr saat rilis belum ada; itu bukan galat di sini.
$ErrorActionPreference = 'Continue'
gh release view $tag *> $null
$sudahAda = ($LASTEXITCODE -eq 0)
$ErrorActionPreference = 'Stop'
if ($sudahAda) { throw "Rilis $tag sudah ada. Naikkan build di pubspec.yaml." }

Push-Location app
flutter build apk --release --dart-define-from-file=../env/dev.json
if ($LASTEXITCODE -ne 0) { throw 'Build gagal.' }
Pop-Location

# Periksa tanda tangan. Apk yang ditandatangani kunci lain tidak akan bisa
# memperbarui aplikasi yang sudah terpasang.
$apk = Join-Path $akar 'app/build/app/outputs/flutter-apk/app-release.apk'
$alat = Get-ChildItem "$env:LOCALAPPDATA/Android/Sdk/build-tools" | Sort-Object { [version]($_.Name -replace '[^\d.].*$', '') } | Select-Object -Last 1
$apksigner = Join-Path $alat.FullName 'apksigner.bat'
$sertifikat = & $apksigner verify --print-certs $apk | Select-String 'certificate SHA-256 digest: (\w+)'
$sidik = $sertifikat.Matches[0].Groups[1].Value.ToLower()
$harus = (Get-Content tool/sidik-kunci.txt -ErrorAction Stop | Select-Object -First 1).Trim().ToLower()
if ($sidik -ne $harus) { throw "Sidik jari kunci $sidik tidak sama dengan tool/sidik-kunci.txt. Rilis dibatalkan." }

$keluar = Join-Path $env:TEMP 'the-bil-math.apk'
Copy-Item $apk $keluar -Force
$berkasCatatan = Join-Path $env:TEMP 'catatan-rilis.md'
Set-Content $berkasCatatan $catatan -Encoding utf8

gh release create $tag $keluar --title "Versi $versi" --notes-file $berkasCatatan --latest
if ($LASTEXITCODE -ne 0) { throw 'gh release create gagal.' }
Write-Host "Terbit: $tag"
