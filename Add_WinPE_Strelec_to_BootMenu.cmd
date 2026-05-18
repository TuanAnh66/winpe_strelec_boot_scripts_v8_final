@echo off
setlocal EnableExtensions EnableDelayedExpansion

:: ==========================================================
:: Add WinPE Sergei Strelec to Windows Boot Manager - FINAL v8
::
:: EDIT THESE 4 LINES ONLY:
:: ==========================================================
set "PE_DRIVE=F:"
set "PE_DIR=\SSTR"
set "PE_WIM=strelec10x64Eng.wim"
set "PE_NAME=WinPE 10"

:: ==========================================================
:: v8:
:: - Dynamic WinPE GUID, not hardcoded.
:: - {ramdiskoptions} description is also set to PE_NAME.
:: - This prevents Windows Boot Manager from showing "Ramdisk options".
:: ==========================================================
set "BACKUP=C:\bcd_backup_before_add_winpe_v8.bak"
set "TARGET_PATH=ramdisk=[%PE_DRIVE%]%PE_DIR%\%PE_WIM%,{ramdiskoptions}"

echo.
echo =========================================================
echo Add "%PE_NAME%" to Windows Boot Manager - FINAL v8
echo =========================================================
echo.

net session >nul 2>&1
if not "%errorlevel%"=="0" (
    echo ERROR: Please right-click this file and choose "Run as administrator".
    pause
    exit /b 1
)

if not exist "%PE_DRIVE%%PE_DIR%\%PE_WIM%" (
    echo ERROR: Cannot find:
    echo   %PE_DRIVE%%PE_DIR%\%PE_WIM%
    pause
    exit /b 1
)

if not exist "%PE_DRIVE%%PE_DIR%\boot.sdi" (
    echo ERROR: Cannot find:
    echo   %PE_DRIVE%%PE_DIR%\boot.sdi
    pause
    exit /b 1
)

echo Backing up BCD to:
echo   %BACKUP%
bcdedit /export "%BACKUP%" >nul 2>&1

echo.
echo Step 1 - Remove old matching WinPE entries...
set "LAST_ID="
for /f "usebackq tokens=1,* delims= " %%A in (`bcdedit /enum all`) do (
    if /i "%%A"=="identifier" set "LAST_ID=%%B"

    if /i "%%A"=="device" (
        echo %%B | find /i "%TARGET_PATH%" >nul
        if not errorlevel 1 (
            if defined LAST_ID (
                if /i not "!LAST_ID!"=="{ramdiskoptions}" (
                    echo   Delete old entry by WIM path: !LAST_ID!
                    bcdedit /delete !LAST_ID! /f >nul 2>&1
                )
            )
        )
    )
)

echo.
echo Step 2 - Remove old RAMDisk helper...
bcdedit /displayorder {ramdiskoptions} /remove >nul 2>&1
bcdedit /delete {ramdiskoptions} /f >nul 2>&1

echo.
echo Step 3 - Create fresh RAMDisk helper named "%PE_NAME%"...
bcdedit /create {ramdiskoptions} /d "%PE_NAME%" >nul 2>&1
bcdedit /set {ramdiskoptions} description "%PE_NAME%" >nul 2>&1
bcdedit /set {ramdiskoptions} ramdisksdidevice partition=%PE_DRIVE%
if not "%errorlevel%"=="0" goto :err
bcdedit /set {ramdiskoptions} ramdisksdipath %PE_DIR%\boot.sdi
if not "%errorlevel%"=="0" goto :err
bcdedit /displayorder {ramdiskoptions} /remove >nul 2>&1

echo.
echo Step 4 - Create real WinPE boot entry with dynamic GUID...
set "NEW_GUID="
for /f "tokens=2 delims={}" %%G in ('bcdedit /create /d "%PE_NAME%" /application osloader') do (
    set "NEW_GUID={%%G}"
)

if not defined NEW_GUID (
    echo ERROR: Could not create boot loader entry or parse new GUID.
    pause
    exit /b 1
)

echo   New dynamic GUID: %NEW_GUID%

bcdedit /set %NEW_GUID% device ramdisk=[%PE_DRIVE%]%PE_DIR%\%PE_WIM%,{ramdiskoptions}
if not "%errorlevel%"=="0" goto :err
bcdedit /set %NEW_GUID% osdevice ramdisk=[%PE_DRIVE%]%PE_DIR%\%PE_WIM%,{ramdiskoptions}
if not "%errorlevel%"=="0" goto :err
bcdedit /set %NEW_GUID% path \Windows\System32\Boot\winload.efi
if not "%errorlevel%"=="0" goto :err
bcdedit /set %NEW_GUID% systemroot \Windows
if not "%errorlevel%"=="0" goto :err
bcdedit /set %NEW_GUID% winpe yes
if not "%errorlevel%"=="0" goto :err
bcdedit /set %NEW_GUID% detecthal yes
if not "%errorlevel%"=="0" goto :err
bcdedit /set %NEW_GUID% description "%PE_NAME%"
if not "%errorlevel%"=="0" goto :err

echo.
echo Step 5 - Add ONLY the real WinPE entry to boot menu...
bcdedit /displayorder %NEW_GUID% /addlast
if not "%errorlevel%"=="0" goto :err
bcdedit /displayorder {ramdiskoptions} /remove >nul 2>&1

echo Step 6 - Set timeout and force boot menu display...
bcdedit /timeout 10
if not "%errorlevel%"=="0" goto :err
bcdedit /set {bootmgr} displaybootmenu yes
if not "%errorlevel%"=="0" goto :err

echo.
echo =========================================================
echo SUCCESS
echo =========================================================
echo Visible boot menu item:
echo   %PE_NAME%
echo.
echo Dynamic GUID used:
echo   %NEW_GUID%
echo.
echo RAMDisk helper description:
echo   %PE_NAME%
echo.
pause
exit /b 0

:err
echo.
echo ERROR: A BCDEdit command failed.
echo BCD backup:
echo   %BACKUP%
pause
exit /b 1
