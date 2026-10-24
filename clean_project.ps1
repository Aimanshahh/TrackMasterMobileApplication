Write-Host "===================================================" -ForegroundColor Cyan
Write-Host "    TrackMaster Project Deep Cleaner (PowerShell)" -ForegroundColor Cyan
Write-Host "===================================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "1. Stopping background processes (OpenJDK, Java, Gradle, Dart, ADB)..." -ForegroundColor Yellow
Stop-Process -Name java -Force -ErrorAction SilentlyContinue
Stop-Process -Name javaw -Force -ErrorAction SilentlyContinue
Stop-Process -Name openjdk -Force -ErrorAction SilentlyContinue
Stop-Process -Name jbr -Force -ErrorAction SilentlyContinue
Stop-Process -Name gradle -Force -ErrorAction SilentlyContinue
Stop-Process -Name dart -Force -ErrorAction SilentlyContinue
Stop-Process -Name adb -Force -ErrorAction SilentlyContinue
Start-Sleep -Seconds 1
Write-Host "Done."

Write-Host "`n2. Running flutter clean..." -ForegroundColor Yellow
flutter clean
Write-Host "Done."

Write-Host "`n3. Deleting heavy build and cache directories..." -ForegroundColor Yellow
$pathsToDelete = @(
    "android/.gradle",
    "android/.gradle_home",
    "android/.gradle_home_v2",
    "android/.kotlin",
    "android/app/build",
    "android/build",
    ".dart_tool",
    "build",
    "ios/Pods",
    "ios/.symlinks",
    "windows/flutter/ephemeral",
    "linux/flutter/ephemeral",
    "macos/Flutter/ephemeral"
)
foreach ($path in $pathsToDelete) {
    if (Test-Path $path) {
        Write-Host "Deleting $path..."
        Remove-Item -Path $path -Recurse -Force -ErrorAction SilentlyContinue
    }
}

Write-Host "`n4. Deleting temporary files, crash logs and scratch scripts..." -ForegroundColor Yellow
$filesToDelete = @(
    ".flutter-plugins",
    ".flutter-plugins-dependencies",
    ".packages",
    "fetch_devices.dart",
    "find_gurmukhi.dart",
    "print_device_sensors.dart",
    "test_alerts.dart",
    "test_devices.dart",
    "test_icons.dart",
    "test_json_report.dart",
    "test_parking.dart",
    "test_profile.dart",
    "test_report.dart",
    "test_report_endpoints.dart",
    "copy_logo.dart"
)
foreach ($file in $filesToDelete) {
    if (Test-Path $file) {
        Remove-Item -Path $file -Force -ErrorAction SilentlyContinue
    }
}
Get-ChildItem -Path . -Filter "hs_err_pid*.log" -Recurse -Force -ErrorAction SilentlyContinue | Remove-Item -Force -ErrorAction SilentlyContinue
Get-ChildItem -Path . -Filter "replay_pid*.log" -Recurse -Force -ErrorAction SilentlyContinue | Remove-Item -Force -ErrorAction SilentlyContinue
Write-Host "Done."

Write-Host "`n===================================================" -ForegroundColor Green
Write-Host "  Deep clean completed successfully!" -ForegroundColor Green
Write-Host "  The project is now ready for manual compression." -ForegroundColor Green
Write-Host "===================================================" -ForegroundColor Green

