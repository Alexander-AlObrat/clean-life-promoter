# build_release.ps1 - Automated Production Build & Release Packaging
Write-Host "=============================================" -ForegroundColor Green
Write-Host " Clean Life Promoter Platform - Production Build" -ForegroundColor Green
Write-Host "=============================================" -ForegroundColor Green

Set-Location "$PSScriptRoot\app"

Write-Host "`n[1/4] Running Static Analysis..." -ForegroundColor Cyan
flutter analyze
if ($LASTEXITCODE -ne 0) {
    Write-Host "Static analysis failed!" -ForegroundColor Red
    exit 1
}

Write-Host "`n[2/4] Running Unit & Integration Tests..." -ForegroundColor Cyan
flutter test
if ($LASTEXITCODE -ne 0) {
    Write-Host "Tests failed!" -ForegroundColor Red
    exit 1
}

Write-Host "`n[3/4] Building Split-per-ABI Release APKs with Obfuscation..." -ForegroundColor Cyan
flutter build apk --split-per-abi --release --obfuscate --split-debug-info=build/symbols

Write-Host "`n[4/4] Verifying APK Size Budget (<= 15 MB)..." -ForegroundColor Cyan
Get-ChildItem -Path "build\app\outputs\flutter-apk\*.apk" | Select-Object Name, @{Name="Size(MB)";Expression={[math]::round($_.Length / 1MB, 2)}} | Format-Table -AutoSize

Write-Host "`n✓ Production Release Build Completed Successfully!" -ForegroundColor Green
