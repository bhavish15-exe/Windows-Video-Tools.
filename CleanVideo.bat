
@echo off
setlocal DisableDelayedExpansion
title Video History Cleaner

:: Folder paths
set "ROOT=%~dp0"
set "INPUT=%ROOT%input"
set "OUTPUT=%ROOT%output"
set "REPORT=%OUTPUT%\processing_history.txt"

:: Find FFmpeg
set "FFMPEG="

where ffmpeg >nul 2>&1
if not errorlevel 1 set "FFMPEG=ffmpeg"

if not defined FFMPEG if exist "%ROOT%ffmpeg\bin\ffmpeg.exe" (
    set "FFMPEG=%ROOT%ffmpeg\bin\ffmpeg.exe"
)

if not defined FFMPEG if exist "%ROOT%ffmpeg\ffmpeg.exe" (
    set "FFMPEG=%ROOT%ffmpeg\ffmpeg.exe"
)

if not defined FFMPEG (
    echo ERROR: FFmpeg not found.
    echo Install FFmpeg or place ffmpeg.exe in the ffmpeg folder.
    pause
    exit /b 1
)

:: Create folders
if not exist "%INPUT%" mkdir "%INPUT%"
if not exist "%OUTPUT%" mkdir "%OUTPUT%"

echo.
echo ==========================================
echo        VIDEO HISTORY CLEANER
echo ==========================================
echo.

set /a COUNT=0

:: Supported video formats
for %%E in (mp4 mov mkv avi webm m4v wmv mpg mpeg) do (
    for %%F in ("%INPUT%\*.%%E") do (
        if exist "%%~fF" (
            call :PROCESS "%%~fF"
        )
    )
)

if %COUNT% EQU 0 (
    echo No supported videos found in input folder.
) else (
    echo.
    echo ==========================================
    echo Processing completed.
    echo Check the output folder.
    echo ==========================================
)

pause
exit /b


:PROCESS
set /a COUNT+=1

set "SOURCE=%~1"
set "NAME=%~n1"
set "DEST=%OUTPUT%\%~n1_cleaned.mp4"

echo.
echo Processing: %~nx1

"%FFMPEG%" -hide_banner -y -i "%SOURCE%" ^
-map 0:v:0 -map 0:a? ^
-map_metadata -1 -map_metadata:s -1 ^
-map_chapters -1 ^
-sn -dn ^
-c:v libx264 -preset medium -crf 18 ^
-pix_fmt yuv420p ^
-c:a aac -b:a 192k ^
-metadata comment="Re-encoded using FFmpeg" ^
-movflags +faststart ^
"%DEST%"

if errorlevel 1 (
    echo FAILED: %~nx1
    del "%DEST%" 2>nul
    exit /b
)

echo SUCCESS: %DEST%

:: Record actual processing history
powershell -NoProfile -Command ^
 "$date = Get-Date -Format 'yyyy-MM-dd HH:mm:ss K'; Add-Content -LiteralPath '%REPORT%' -Value ('Processed: ' + $date + ' | Source: %~nx1 | Output: %~n1_cleaned.mp4 | Method: FFmpeg H.264/AAC re-encoding')"

exit /b
