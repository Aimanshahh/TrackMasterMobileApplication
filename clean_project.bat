@echo off
echo ========================================
echo    TrackMaster - Project Cleaner
echo    Zip size: 3GB ---> ~2MB
echo ========================================
echo.

set "ROOT=d:\local\TrackMaster-main (1)\TrackMaster-main"

echo [1/8] Removing build folder...
if exist "%ROOT%\build" (
    rd /s /q "%ROOT%\build"
    echo      DONE - build removed
) else (
    echo      SKIP - not found
)

echo [2/8] Removing .dart_tool...
if exist "%ROOT%\.dart_tool" (
    rd /s /q "%ROOT%\.dart_tool"
    echo      DONE
) else (
    echo      SKIP - not found
)

echo [3/8] Removing android\.gradle (build cache)...
if exist "%ROOT%\android\.gradle" (
    rd /s /q "%ROOT%\android\.gradle"
    echo      DONE
) else (
    echo      SKIP - not found
)

echo [4/8] Removing android\.gradle_home (BIG! ~1-2GB)...
if exist "%ROOT%\android\.gradle_home" (
    rd /s /q "%ROOT%\android\.gradle_home"
    echo      DONE
) else (
    echo      SKIP - not found
)

echo [5/8] Removing android\.gradle_home_v2...
if exist "%ROOT%\android\.gradle_home_v2" (
    rd /s /q "%ROOT%\android\.gradle_home_v2"
    echo      DONE
) else (
    echo      SKIP - not found
)

echo [6/8] Removing android\.kotlin...
if exist "%ROOT%\android\.kotlin" (
    rd /s /q "%ROOT%\android\.kotlin"
    echo      DONE
) else (
    echo      SKIP - not found
)

echo [7/8] Removing android\app\build...
if exist "%ROOT%\android\app\build" (
    rd /s /q "%ROOT%\android\app\build"
    echo      DONE
) else (
    echo      SKIP - not found
)

echo [8/8] Removing ios build artifacts...
if exist "%ROOT%\ios\build" (
    rd /s /q "%ROOT%\ios\build"
    echo      DONE
) else (
    echo      SKIP - not found
)
if exist "%ROOT%\ios\.symlinks" (
    rd /s /q "%ROOT%\ios\.symlinks"
    echo      ios\.symlinks removed
)
if exist "%ROOT%\ios\Pods" (
    rd /s /q "%ROOT%\ios\Pods"
    echo      ios\Pods removed
)

echo.
echo ========================================
echo   CLEANUP COMPLETE!
echo   Now zip the project - should be small
echo ========================================
echo.
pause
