@echo off
setlocal

title Video Resolution Processor

REM ============================================================
REM                 VIDEO SETTINGS
REM ============================================================

REM Choose the output resolution:
REM
REM 720P  = 1280x720
REM 1080P = 1920x1080
REM 1440P = 2560x1440
REM 4K    = 3840x2160
REM
REM Change ONLY this line.

set RESOLUTION=4k


REM ============================================================
REM                 QUALITY SETTINGS
REM ============================================================

REM CRF controls video quality.
REM
REM 18 = Very high quality / larger file
REM 20 = High quality
REM 23 = Good quality / smaller file
REM 28 = Lower quality / much smaller file
REM
REM 18-23 is a good range.

set CRF=20


REM ============================================================
REM                 ENCODING SPEED
REM ============================================================

REM Options:
REM ultrafast
REM superfast
REM veryfast
REM faster
REM fast
REM medium
REM slow
REM slower
REM veryslow
REM
REM "medium" is a good balance.

set PRESET=medium


REM ============================================================
REM                 FOLDER SETUP
REM ============================================================

if not exist "input" mkdir "input"
if not exist "output" mkdir "output"


REM ============================================================
REM                 CHECK FFMPEG
REM ============================================================

where ffmpeg >nul 2>&1

if errorlevel 1 (
    echo.
    echo ==============================================
    echo ERROR: FFmpeg was not found.
    echo ==============================================
    echo.
    echo Install FFmpeg and make sure this works:
    echo.
    echo     ffmpeg -version
    echo.
    pause
    exit /b
)


REM ============================================================
REM                 SELECT RESOLUTION
REM ============================================================

if /I "%RESOLUTION%"=="720P" (
    set WIDTH=1280
    set HEIGHT=720
)

if /I "%RESOLUTION%"=="1080P" (
    set WIDTH=1920
    set HEIGHT=1080
)

if /I "%RESOLUTION%"=="1440P" (
    set WIDTH=2560
    set HEIGHT=1440
)

if /I "%RESOLUTION%"=="4K" (
    set WIDTH=3840
    set HEIGHT=2160
)


REM ============================================================
REM                 CHECK RESOLUTION
REM ============================================================

if not defined WIDTH (
    echo.
    echo ERROR: Invalid resolution.
    echo.
    echo Use one of:
    echo.
    echo     720P
    echo     1080P
    echo     1440P
    echo     4K
    echo.
    pause
    exit /b
)


echo.
echo ==========================================================
echo              VIDEO RESOLUTION PROCESSOR
echo ==========================================================
echo.
echo Output resolution: %RESOLUTION%
echo Target size      : %WIDTH%x%HEIGHT%
echo CRF              : %CRF%
echo Preset           : %PRESET%
echo.
echo Input folder:
echo %CD%\input
echo.
echo Output folder:
echo %CD%\output
echo.
echo ==========================================================
echo.


REM ============================================================
REM                 PROCESS MP4
REM ============================================================

for %%F in ("input\*.mp4") do (
    call :PROCESS "%%F"
)


REM ============================================================
REM                 PROCESS MKV
REM ============================================================

for %%F in ("input\*.mkv") do (
    call :PROCESS "%%F"
)


REM ============================================================
REM                 PROCESS MOV
REM ============================================================

for %%F in ("input\*.mov") do (
    call :PROCESS "%%F"
)


REM ============================================================
REM                 PROCESS AVI
REM ============================================================

for %%F in ("input\*.avi") do (
    call :PROCESS "%%F"
)


REM ============================================================
REM                 PROCESS WEBM
REM ============================================================

for %%F in ("input\*.webm") do (
    call :PROCESS "%%F"
)


echo.
echo ==========================================================
echo                    ALL DONE!
echo ==========================================================
echo.
echo Your processed videos are here:
echo.
echo     %CD%\output
echo.
pause
exit /b


REM ============================================================
REM                 PROCESS VIDEO
REM ============================================================

:PROCESS

set "INPUT=%~1"
set "NAME=%~n1"

echo.
echo ----------------------------------------------------------
echo Processing:
echo %NAME%%~x1
echo ----------------------------------------------------------
echo.

ffmpeg -y -i "%INPUT%" ^
    -vf "scale=%WIDTH%:%HEIGHT%:force_original_aspect_ratio=decrease,pad=%WIDTH%:%HEIGHT%:(ow-iw)/2:(oh-ih)/2" ^
    -c:v libx264 ^
    -preset %PRESET% ^
    -crf %CRF% ^
    -pix_fmt yuv420p ^
    -c:a aac ^
    -b:a 192k ^
    -map_metadata 0 ^
    "output\%NAME%_%RESOLUTION%.mp4"

if errorlevel 1 (
    echo.
    echo ERROR processing:
    echo %NAME%%~x1
    echo.
) else (
    echo.
    echo SUCCESS:
    echo output\%NAME%_%RESOLUTION%.mp4
    echo.
)

goto :eof