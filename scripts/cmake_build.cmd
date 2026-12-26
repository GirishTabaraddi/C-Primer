:: Usage: scripts\cmake_build.cmd [Exercise_NN] [Debug|Release]
:: Run without arguments to be prompted.
@ECHO OFF
setlocal EnableExtensions

:: Repo root = one directory above this script (normalised, no trailing backslash)
for %%I in ("%~dp0..") do set "CPP_PRIMER_WS_PATH=%%~fI"
set "SRC_DIR=%CPP_PRIMER_WS_PATH%\source_code"
set "BT=%CPP_PRIMER_WS_PATH%\build_tools"

if not exist "%BT%\CMake\bin\cmake.exe" (
    echo [ERROR] build_tools not found. Run: git submodule update --init build_tools
    exit /b 1
)

:: The script sets PATH itself, so it also works outside the VS Code terminal.
set "PATH=%BT%\CMake\bin;%BT%\ninja-win;%BT%\MinGW\bin;%PATH%"

:: Argument 1 = exercise, argument 2 = build type
set "EXERCISE_SELECTED=%~1"
if "%EXERCISE_SELECTED%"=="" (
    echo Available exercises:
    dir /b /ad "%SRC_DIR%\Exercise_*" 2>nul
    set /p "EXERCISE_SELECTED=Exercise name: "
)
if not exist "%SRC_DIR%\%EXERCISE_SELECTED%\" (
    echo [ERROR] "%SRC_DIR%\%EXERCISE_SELECTED%" does not exist
    exit /b 1
)

set "BUILD_TYPE=%~2"
if "%BUILD_TYPE%"=="" (
    set /p "BUILD_TYPE=Build type [Debug/Release] (default Debug): "
)
if "%BUILD_TYPE%"=="" set "BUILD_TYPE=Debug"

if /i "%BUILD_TYPE%"=="Debug"   (set "PRESET=windows-debug"   & goto :preset_ok)
if /i "%BUILD_TYPE%"=="Release" (set "PRESET=windows-release" & goto :preset_ok)
echo [ERROR] Invalid build type "%BUILD_TYPE%" (use Debug or Release)
exit /b 1
:preset_ok

:: Presets live next to source_code\CMakeLists.txt
cd /d "%SRC_DIR%"

echo Configuring (%PRESET%)...
cmake --preset %PRESET%
if errorlevel 1 exit /b 1

echo Building %EXERCISE_SELECTED%...
cmake --build --preset %PRESET% --target %EXERCISE_SELECTED%
if errorlevel 1 exit /b 1

echo.
echo Build completed: %SRC_DIR%\build\%PRESET%\bin\%EXERCISE_SELECTED%\%EXERCISE_SELECTED%.exe
endlocal
