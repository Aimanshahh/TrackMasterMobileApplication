@echo off
echo Stopping Gradle daemon and killing blocking processes...

:: Kill the specific Gradle process holding the lock (PID 15700)
echo Killing process PID 15700...
taskkill /F /PID 15700 2>nul

:: Kill any remaining Java/Gradle processes
echo Killing Java and Gradle processes...
taskkill /F /IM java.exe 2>nul
taskkill /F /IM gradle.exe 2>nul

:: Give it a moment to release file handles
timeout /t 2 /nobreak >nul

:: Delete the specific lock file
if exist "android\.gradle\noVersion\buildLogic.lock" (
    echo Deleting buildLogic.lock...
    del /F /Q "android\.gradle\noVersion\buildLogic.lock"
)

:: Also delete any other potential lock files in android\.gradle
echo Deleting other lock files...
del /S /F /Q "android\.gradle\*.lock" 2>nul

echo.
echo Cleanup complete! Please try running your build again.
pause
