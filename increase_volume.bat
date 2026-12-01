@echo off
setlocal

title Video Volume Booster - 200%%

echo ==========================================
echo       VIDEO VOLUME BOOSTER - 200%%
echo ==========================================
echo.

:: Check if FFmpeg exists
where ffmpeg >nul 2>&1
if errorlevel 1 (
    echo ERROR: FFmpeg was not found.
    echo.
    echo Please install FFmpeg and add it to PATH,
    echo or place ffmpeg.exe in the same folder as this BAT file.
    echo.
    pause
    exit /b
)

:: Create folders if they don't exist
if not exist "input" mkdir "input"
if not exist "output" mkdir "output"

echo Put your videos inside the "input" folder.
echo.
echo Processing videos...
echo.

set "FOUND=0"

for %%F in ("input\*.mp4" "input\*.mkv" "input\*.mov" "input\*.avi" "input\*.webm" "input\*.flv" "input\*.wmv") do (
    if exist "%%F" (
        set "FOUND=1"
        echo Processing: %%~nxF

        ffmpeg -y -i "%%F" -filter:a "volume=2.0" -c:v copy -c:a aac -b:a 192k "output\%%~nF_200percent%%~xF"

        if errorlevel 1 (
            echo FAILED: %%~nxF
        ) else (
            echo DONE: %%~nxF
        )

        echo.
    )
)

if "%FOUND%"=="0" (
    echo No supported video files were found in the input folder.
    echo.
    echo Supported formats:
    echo MP4, MKV, MOV, AVI, WEBM, FLV, WMV
) else (
    echo ==========================================
    echo All processing is complete!
    echo Your videos are in the "output" folder.
    echo ==========================================
)

echo.
pause