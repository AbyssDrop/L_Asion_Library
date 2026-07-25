@echo off
setlocal enabledelayedexpansion
chcp 65001 >nul

REM ============================================================
REM  L_Asion_Library  ->  Houdini Package Installer
REM  - Reads this .bat's own path as the library location
REM  - Scans Documents for ALL installed Houdini version folders
REM    (houdini19.0 / houdini20.5 / houdini21.0 / 21.5 / 22 ...)
REM  - Creates L_Asion_Library.json in each version's packages dir
REM ============================================================

REM --- Library directory = folder of this bat (strip trailing backslash) ---
set "LIB_DIR=%~dp0"
if "%LIB_DIR:~-1%"=="\" set "LIB_DIR=%LIB_DIR:~0,-1%"

REM --- Forward-slash version for the json content ---
set "LIB_DIR_JSON=%LIB_DIR:\=/%"

set "DOCS=%USERPROFILE%\Documents"

echo.
echo ============================================================
echo   L_Asion_Library  Houdini Installer
echo ============================================================
echo   Library path : %LIB_DIR%
echo   Scanning     : %DOCS%\houdini*
echo ------------------------------------------------------------

REM --- Make sure the Documents folder exists ---
if not exist "%DOCS%" (
    echo.
    echo [ERROR] Documents folder not found:
    echo         %DOCS%
    echo         Aborting.
    echo.
    pause
    endlocal
    goto :eof
)

set "FOUND=0"

REM --- Loop over every houdini* directory under Documents ---
REM     for /d only matches directories, so the .exe file is ignored.
for /d %%D in ("%DOCS%\houdini*") do (
    set "VER_DIR=%%~fD"
    set "VER_NAME=%%~nxD"
    set "PKG_DIR=!VER_DIR!\packages"
    set "JSON_FILE=!PKG_DIR!\L_Asion_Library.json"

    set /a FOUND+=1
    echo.
    echo [!VER_NAME!]
    echo    Path : !VER_DIR!

    if not exist "!PKG_DIR!" (
        echo    Creating packages folder...
        mkdir "!PKG_DIR!"
    )

    (
    echo {
    echo     "env": [
    echo         {
    echo             "L_ASION_LIBRARY": "%LIB_DIR_JSON%"
    echo         }
    echo     ],
    echo     "path": "$L_ASION_LIBRARY"
    echo }
    ) > "!JSON_FILE!"

    if exist "!JSON_FILE!" (
        echo    [OK] Installed -^> !JSON_FILE!
    ) else (
        echo    [FAILED] Could not write json.
    )
)

echo.
echo ------------------------------------------------------------
if "!FOUND!"=="0" (
    echo [WARN] No Houdini version folders found under:
    echo        %DOCS%
    echo        Nothing was installed.
) else (
    echo Done. Installed for !FOUND! Houdini version^(s^).
    echo Restart Houdini to load L_Asion_Library.
)
echo ============================================================
echo.
pause
endlocal
