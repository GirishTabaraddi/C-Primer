@ECHO OFF
:: Usage: scripts\windows\new_exercise.cmd <number 1-99>
:: Creates source_code\Exercise_NN\{inc,src} with a starter src\main.cpp.
:: Same rules and result as scripts/linux/new_exercise.sh.
setlocal EnableExtensions EnableDelayedExpansion

for %%I in ("%~dp0..\..") do set "WS=%%~fI"
set "SRC_DIR=%WS%\source_code"
set "TEMPLATE=%WS%\scripts\templates\main.cpp"

set "NUM=%~1"
if "%NUM%"=="" set /p "NUM=Exercise number (1-99): "

:: digits only, 1 or 2 characters, not zero
if "%NUM%"=="" goto :invalid
set "NONDIGIT="
for /f "delims=0123456789" %%A in ("%NUM%") do set "NONDIGIT=%%A"
if defined NONDIGIT goto :invalid
if not "!NUM:~2!"=="" goto :invalid
set "NUM=00!NUM!"
set "NUM=!NUM:~-2!"
if "!NUM!"=="00" goto :invalid

set "NAME=Exercise_!NUM!"
set "EX_DIR=%SRC_DIR%\!NAME!"

if exist "!EX_DIR!" (
    echo [ERROR] !EX_DIR! already exists
    exit /b 1
)

mkdir "!EX_DIR!\inc" "!EX_DIR!\src"
type nul > "!EX_DIR!\inc\.gitkeep"
copy /y "%TEMPLATE%" "!EX_DIR!\src\main.cpp" >nul

echo Created !NAME!:
echo   !EX_DIR!\inc\
echo   !EX_DIR!\src\main.cpp
echo Build it with: scripts\windows\build.cmd !NAME! Debug
endlocal
exit /b 0

:invalid
echo [ERROR] "%NUM%" is not a number between 1 and 99
exit /b 1
