@echo off
REM ====================================================
REM        Video Downscaler by aidan (c1x3)
REM Re-encodes video with custom resolution, CQ, and FPS
REM Default resolution matches source video
REM ====================================================

echo =============================================
echo    Video Downscaler by aidan (c1x3)
echo Re-encodes video with custom resolution, CQ, and FPS
echo Default resolution matches source video
echo =============================================

setlocal enabledelayedexpansion

:: --- 1) Get Input File ---
if "%~1"=="" (
    set /p "INPUT=Enter the input video filename (including extension): "
) else (
    set "INPUT=%~1"
)

if not exist "%INPUT%" (
    echo ERROR: File "%INPUT%" not found.
    goto :EOF
)

:: --- Probe source resolution using ffprobe ---
for /f "usebackq delims=" %%R in (`ffprobe -v error -select_streams v:0 -show_entries stream^=width^,height -of csv^=p^=0^:s^=x "%INPUT%"`) do (
    set "SRCRES=%%R"
)

:: --- 2) Get Resolution (default source video) ---
if "%~2"=="" (
    set /p "RES=Enter desired resolution (e.g. 1920x1080 or 1280x720) [default %SRCRES%]: "
) else (
    set "RES=%~2"
)
if "%RES%"=="" set "RES=%SRCRES%"

:: --- 3) Get CQ Level (CRF) ---
if "%~3"=="" (
    set /p "CQ=Enter desired CQ level (CRF, 0–51; lower = higher quality) [default 30]: "
) else (
    set "CQ=%~3"
)
if "%CQ%"=="" set "CQ=30"

:: --- 4) Get FPS ---
if "%~4"=="" (
    set /p "FPS=Enter desired FPS (leave blank to keep original): "
) else (
    set "FPS=%~4"
)

:: --- Prepare FPS flags & filename part ---
if not "%FPS%"=="" (
    set "FPSFLAG=-r %FPS%"
    set "FPSPART=_fps%FPS%"
) else (
    set "FPSFLAG="
    set "FPSPART="
)

:: --- Prepare Output Filename ---
for %%F in ("%INPUT%") do set "BASENAME=%%~nF"
set "OUTPUT=%BASENAME%_%RES%_CQ%CQ%%FPSPART%.mp4"

:: --- Run ffmpeg ---
echo.
echo Re-encoding "%INPUT%" to "%OUTPUT%" at %RES%, CRF=%CQ% %FPSPART%...
ffmpeg -y -i "%INPUT%" ^
    -vf scale=%RES% ^
    %FPSFLAG% ^
    -c:v libx264 -crf %CQ% -preset medium ^
    -c:a copy ^
    "%OUTPUT%"

if %ERRORLEVEL% equ 0 (
    echo.
    echo Success! Created "%OUTPUT%."
) else (
    echo.
    echo ERROR: ffmpeg failed (exit code %ERRORLEVEL%).
)

endlocal
