@echo off
setlocal EnableExtensions EnableDelayedExpansion

:: ==========================================================
:: Remove WinPE Sergei Strelec from Windows Boot Manager - FINAL v8
::
:: EDIT THESE 4 LINES TO MATCH YOUR ADD SCRIPT:
:: ==========================================================
set "PE_DRIVE=F:"
set "PE_DIR=\SSTR"
set "PE_WIM=strelec10x64Eng.wim"
set "PE_NAME=WinPE 1"

:: If you only use {ramdiskoptions} for this WinPE, leave this as 1.
set "DELETE_RAMDISKOPTIONS=1"

set "BACKUP=C:\bcd_backup_before_remove_winpe_v8.bak"
set "TARGET_PATH=ramdisk=[%PE_DRIVE%]%PE_DIR%\%PE_WIM%,{ramdiskoptions}"
set "FOUND=0"

echo.
echo =========================================================
echo Remove WinPE from Windows Boot Manager - FINAL v8
echo =========================================================
echo Name:
echo   %PE_NAME%
echo WIM path fallback:
echo   %TARGET_PATH%
echo.

net session >nul 2>&1
if not "%errorlevel%"=="0" (
    echo ERROR: Please right-click this file and choose "Run as administrator".
    pause
    exit /b 1
)

echo Backing up BCD to:
echo   %BACKUP%
bcdedit /export "%BACKUP%" >nul 2>&1

echo.
echo Step 1 - Find and delete matching WinPE entries by WIM path...
set "LAST_ID="
for /f "usebackq tokens=1,* delims= " %%A in (`bcdedit /enum all`) do (
    if /i "%%A"=="identifier" set "LAST_ID=%%B"

    if /i "%%A"=="device" (
        echo %%B | find /i "%TARGET_PATH%" >nul
        if not errorlevel 1 (
            if defined LAST_ID (
                if /i not "!LAST_ID!"=="{ramdiskoptions}" (
                    echo   Delete entry: !LAST_ID!
                    bcdedit /delete !LAST_ID! /f
                    set "FOUND=1"
                )
            )
        )
    )
)

echo.
echo Step 2 - Hide RAMDisk helper from visible boot menu...
bcdedit /displayorder {ramdiskoptions} /remove >nul 2>&1

if "%DELETE_RAMDISKOPTIONS%"=="1" (
    echo Step 3 - Delete {ramdiskoptions} helper completely...
    bcdedit /delete {ramdiskoptions} /f >nul 2>&1
) else (
    echo Step 3 - Keeping {ramdiskoptions}.
)

if "%FOUND%"=="0" (
    echo.
    echo No matching WinPE entry was found by WIM path.
    echo RAMDisk helper was still hidden/deleted according to settings.
) else (
    echo.
    echo SUCCESS: Matching WinPE entry was removed.
)

echo.
pause
exit /b 0
