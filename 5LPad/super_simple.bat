@echo off
title Super Simple Remove

echo.
echo Super Simple App Remover
echo ========================
echo.

:: Get all third-party apps
adb.exe shell "pm list packages -3" > all.txt

:: Remove WFZF apps and count
findstr /v "com.WFZF." all.txt > non_wfzf.txt
findstr "package:" non_wfzf.txt > apps.txt

:: Count and display
set count=0
echo Apps to remove:
echo --------------
for /f "tokens=2 delims=:" %%a in ('type apps.txt') do (
    set /a count+=1
    echo %%a
)

del all.txt non_wfzf.txt apps.txt

echo.
echo Found %count% apps
echo.
set /p confirm=Remove all? (y/N):

if /i not "%confirm%"=="y" (
    echo Cancelled.
    pause
    exit /b 0
)

echo.
echo Removing apps...
echo ===============

:: Get fresh list and remove
adb.exe shell "pm list packages -3" > fresh.txt
findstr /v "com.WFZF." fresh.txt | findstr "package:" > final_list.txt

set ok=0
set err=0

for /f "tokens=2 delims=:" %%a in ('type final_list.txt') do (
    echo Removing %%a...
    adb.exe shell pm uninstall "%%a" >nul 2>&1
    if errorlevel 1 (
        echo [FAILED] %%a
        set /a err+=1
    ) else (
        echo [OK] %%a
        set /a ok+=1
    )
    echo.
)

del fresh.txt final_list.txt

echo Done: %ok% removed, %err% failed
echo.
pause