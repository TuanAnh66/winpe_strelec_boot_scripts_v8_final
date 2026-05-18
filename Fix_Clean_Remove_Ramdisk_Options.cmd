@echo off
setlocal EnableExtensions

echo.
echo =========================================================
echo Clean remove RAMDisk helper
echo =========================================================
echo.

net session >nul 2>&1
if not "%errorlevel%"=="0" (
    echo ERROR: Please right-click this file and choose "Run as administrator".
    pause
    exit /b 1
)

echo Hide from displayorder...
bcdedit /displayorder {ramdiskoptions} /remove >nul 2>&1

echo Delete {ramdiskoptions} helper completely...
bcdedit /delete {ramdiskoptions} /f >nul 2>&1

echo Set timeout and force boot menu display...
bcdedit /timeout 10
bcdedit /set {bootmgr} displaybootmenu yes

echo.
echo DONE.
echo Run Add_WinPE_Strelec_to_BootMenu.cmd again after this.
echo.
pause
exit /b 0
