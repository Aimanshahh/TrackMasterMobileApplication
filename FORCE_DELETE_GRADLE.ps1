# ============================================
# FORCE DELETE ALL GRADLE CACHE - Run as Admin
# ============================================

Write-Host "=== KILLING ALL JAVA/GRADLE PROCESSES ===" -ForegroundColor Cyan

# Kill all Java daemons
$killed = 0
Get-Process | Where-Object { $_.Name -match "java|gradle|daemon" } | ForEach-Object {
    Write-Host "Killing: $($_.Name) (PID: $($_.Id))" -ForegroundColor Yellow
    Stop-Process -Id $_.Id -Force -ErrorAction SilentlyContinue
    $killed++
}
Write-Host "Killed $killed processes. Waiting 5 seconds..." -ForegroundColor Green
Start-Sleep -Seconds 5

# ============================================
$root = 'D:\local\TrackMaster-main (1)\TrackMaster-main'

$foldersToDelete = @(
    "$root\android\.gradle_home",
    "$root\android\.gradle_home_v2",
    "$root\android\.gradle",
    "$root\android\.kotlin",
    "$root\android\app\build",
    "$root\build",
    "$root\.dart_tool",
    "$root\.flutter-plugins",
    "$root\.flutter-plugins-dependencies"
)

Write-Host "`n=== DELETING FOLDERS ===" -ForegroundColor Cyan

foreach ($folder in $foldersToDelete) {
    if (Test-Path $folder) {
        Write-Host "Deleting: $folder" -ForegroundColor Yellow
        
        # Remove read-only attributes first
        try {
            Get-ChildItem -Path $folder -Recurse -Force -ErrorAction SilentlyContinue |
                ForEach-Object { $_.Attributes = [System.IO.FileAttributes]::Normal }
        } catch {}
        
        # Use cmd rd for stubborn folders
        $result = cmd /c "rd /s /q `"$folder`"" 2>&1
        
        if (Test-Path $folder) {
            # Try PowerShell Remove-Item as fallback
            Remove-Item -Path $folder -Recurse -Force -ErrorAction SilentlyContinue
        }
        
        if (Test-Path $folder) {
            Write-Host "  FAILED (still in use) - Try closing Android Studio/VS Code" -ForegroundColor Red
        } else {
            Write-Host "  DELETED OK!" -ForegroundColor Green
        }
    } else {
        Write-Host "  SKIP (not found): $folder" -ForegroundColor Gray
    }
}

Write-Host "`n=== DONE ===" -ForegroundColor Cyan
Write-Host "Now zip the project - should be only 2-5 MB!" -ForegroundColor Green
Write-Host ""
Read-Host "Press Enter to exit"
