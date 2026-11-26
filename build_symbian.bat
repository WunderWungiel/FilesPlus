@echo off
:: Builds FilesPlus for Symbian^3/Anna/Belle (Qt 4.7.4 SDK, GCCE) and produces an unsigned .sis.
:: In-source build: Qt 4.7 + sbsv2 does not support shadow builds.
:: Needs the QuaZip submodule: git submodule update --init
:: Usage: build_symbian.bat [release|debug]   (default: release)
setlocal
set PROJDIR=%~dp0
set CONF=%1
if "%CONF%"=="" set CONF=release

if not exist "%PROJDIR%external\quazip\quazip\quazip.h" (
    echo QuaZip submodule missing, run: git submodule update --init
    exit /b 1
)

call C:\QtSDK\Symbian\SDKs\Symbian3Qt474\env.bat
pushd "%PROJDIR%"

qmake.exe FilesPlus.pro -r -spec symbian-sbsv2 "CONFIG+=%CONF%" || goto :fail
make %CONF%-gcce -w || goto :fail
:: -o: create only the unsigned package. The app needs developer-certificate
:: capabilities (ReadDeviceData, WriteDeviceData, ...) that a self-signed
:: certificate cannot grant, so don't sign; the phone must accept unsigned
:: packages. (-o also skips the automatic capability patching.)
if exist FilesPlus.sis del FilesPlus.sis
make sis QT_SIS_TARGET=%CONF%-gcce QT_SIS_OPTIONS=-o || goto :fail
:: createpackage names it FilesPlus_unsigned.sis; keep the usual name.
move /y FilesPlus_unsigned.sis FilesPlus.sis >nul || goto :fail

echo.
echo === Build OK ===
dir /b *.sis
popd
exit /b 0

:fail
echo.
echo === Build FAILED ===
popd
exit /b 1
