@ECHO OFF
:: Usage:  scripts\windows\env.cmd
:: Puts the CMake / Ninja / MinGW from the build_tools submodule on PATH.
:: There is deliberately no SETLOCAL: PATH must stay changed in the calling window.

for %%I in ("%~dp0..\..") do set "CPP_PRIMER_WS_PATH=%%~fI"
set "BT=%CPP_PRIMER_WS_PATH%\build_tools"

if not exist "%BT%\CMake\bin\cmake.exe" (
    echo [ERROR] %BT%\CMake\bin\cmake.exe not found.
    echo         Run: git submodule update --init build_tools   ^(git-lfs must be installed^)
    exit /b 1
)

echo;%PATH%;| find /i ";%BT%\CMake\bin;" >nul || set "PATH=%BT%\CMake\bin;%BT%\ninja-win;%BT%\MinGW\bin;%PATH%"

echo Workspace : %CPP_PRIMER_WS_PATH%
for /f "delims=" %%V in ('cmake --version ^| findstr /b cmake') do echo CMake     : %%V
for /f "delims=" %%V in ('ninja --version') do echo Ninja     : %%V
for /f "delims=" %%V in ('g++ --version ^| findstr /b g++') do echo g++       : %%V
exit /b 0
