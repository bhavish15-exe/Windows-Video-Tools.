@echo off
setlocal EnableDelayedExpansion

title Audio + Video Pitch and Speed Tool

REM ============================================================
REM                 AUDIO / VIDEO SETTINGS
REM ============================================================

REM ------------------------------------------------------------
REM MODE
REM
REM 1 = PITCH ONLY
REM     Changes pitch while keeping duration/tempo approximately the same.
REM
REM 2 = PLAYBACK SPEED
REM     Changes speed AND pitch together.
REM
REM 3 = TEMPO ONLY
REM     Changes speed while keeping pitch approximately the same.
REM
REM 4 = INDEPENDENT PITCH + TEMPO
REM     Changes pitch and tempo independently.
REM ------------------------------------------------------------

set MODE=4


REM ------------------------------------------------------------
REM PITCH
REM
REM Enter pitch in SEMITONES.
REM
REM  0  = original pitch
REM +1  = 1 semitone higher
REM +2  = 2 semitones higher
REM +3  = 3 semitones higher
REM -1  = 1 semitone lower
REM -2  = 2 semitones lower
REM -3  = 3 semitones lower
REM
REM Recommended starting range for speech:
REM approximately -3 to +3 semitones
REM ------------------------------------------------------------

set PITCH=2


REM ------------------------------------------------------------
REM TEMPO
REM
REM 1.00 = original speed
REM 1.25 = 25%% faster
REM 1.50 = 50%% faster
REM 0.90 = 10%% slower
REM 0.80 = 20%% slower
REM 0.75 = 25%% slower
REM
REM This setting is used by MODE 3 and MODE 4.
REM ------------------------------------------------------------

set TEMPO=0.80


REM ------------------------------------------------------------
REM PLAYBACK SPEED
REM
REM Used by MODE 2.
REM
REM 1.00 = original
REM 1.25 = 25%% faster
REM 1.50 = 50%% faster
REM 0.80 = 20%% slower
REM 0.75 = 25%% slower
REM
REM In this mode, pitch changes together with speed.
REM ------------------------------------------------------------

set SPEED=1.25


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
    echo ERROR: FFmpeg was not found.
    echo.
    echo Install FFmpeg and make sure it is available from Command Prompt.
    echo Test with:
    echo.
    echo     ffmpeg -version
    echo.
    pause
    exit /b
)


REM ============================================================
REM                 CHECK RUBBERBAND
REM ============================================================

if "%MODE%"=="4" (

    ffmpeg -hide_banner -filters 2>nul | findstr /I "rubberband" >nul

    if errorlevel 1 (
        echo.
        echo ========================================================
        echo ERROR: Rubber Band support was not found in FFmpeg.
        echo ========================================================
        echo.
        echo MODE 4 requires the FFmpeg rubberband filter.
        echo.
        echo Run:
        echo.
        echo     ffmpeg -filters ^| findstr rubberband
        echo.
        echo If nothing appears, your FFmpeg build does not include
        echo Rubber Band support.
        echo.
        pause
        exit /b
    )
)


REM ============================================================
REM                 SHOW SETTINGS
REM ============================================================

echo.
echo ========================================================
echo             AUDIO + VIDEO PROCESSOR
echo ========================================================
echo.
echo MODE  : %MODE%
echo PITCH : %PITCH% semitones
echo TEMPO : %TEMPO%
echo SPEED : %SPEED%
echo.
echo Input folder : %CD%\input
echo Output folder: %CD%\output
echo.


REM ============================================================
REM                 PROCESS MP3 FILES
REM ============================================================

for %%F in ("input\*.mp3") do (
    call :PROCESS_AUDIO "%%F"
)


REM ============================================================
REM                 PROCESS WAV FILES
REM ============================================================

for %%F in ("input\*.wav") do (
    call :PROCESS_AUDIO "%%F"
)


REM ============================================================
REM                 PROCESS M4A FILES
REM ============================================================

for %%F in ("input\*.m4a") do (
    call :PROCESS_AUDIO "%%F"
)


REM ============================================================
REM                 PROCESS FLAC FILES
REM ============================================================

for %%F in ("input\*.flac") do (
    call :PROCESS_AUDIO "%%F"
)


REM ============================================================
REM                 PROCESS MP4 VIDEO FILES
REM ============================================================

for %%F in ("input\*.mp4") do (
    call :PROCESS_VIDEO "%%F"
)


REM ============================================================
REM                 PROCESS MKV VIDEO FILES
REM ============================================================

for %%F in ("input\*.mkv") do (
    call :PROCESS_VIDEO "%%F"
)


REM ============================================================
REM                 PROCESS MOV VIDEO FILES
REM ============================================================

for %%F in ("input\*.mov") do (
    call :PROCESS_VIDEO "%%F"
)


REM ============================================================
REM                 PROCESS AVI VIDEO FILES
REM ============================================================

for %%F in ("input\*.avi") do (
    call :PROCESS_VIDEO "%%F"
)


echo.
echo ========================================================
echo                     FINISHED
echo ========================================================
echo.
echo Processed files are in:
echo.
echo     %CD%\output
echo.
pause
exit /b


REM ============================================================
REM                 AUDIO PROCESSING
REM ============================================================

:PROCESS_AUDIO

set "INPUT=%~1"
set "NAME=%~n1"

echo.
echo Processing AUDIO:
echo %NAME%%~x1
echo.

if "%MODE%"=="1" (

    REM --------------------------------------------------------
    REM PITCH ONLY
    REM --------------------------------------------------------

    ffmpeg -y -i "%INPUT%" ^
        -af "rubberband=pitch=1:tempo=1" ^
        -c:a libmp3lame -b:a 192k ^
        "output\%NAME%_processed.mp3"

)

if "%MODE%"=="2" (

    REM --------------------------------------------------------
    REM SPEED + PITCH
    REM --------------------------------------------------------

    ffmpeg -y -i "%INPUT%" ^
        -af "asetrate=44100*%SPEED%,aresample=44100" ^
        -c:a libmp3lame -b:a 192k ^
        "output\%NAME%_processed.mp3"

)

if "%MODE%"=="3" (

    REM --------------------------------------------------------
    REM TEMPO ONLY
    REM --------------------------------------------------------

    ffmpeg -y -i "%INPUT%" ^
        -af "atempo=%TEMPO%" ^
        -c:a libmp3lame -b:a 192k ^
        "output\%NAME%_processed.mp3"

)

if "%MODE%"=="4" (

    REM --------------------------------------------------------
    REM INDEPENDENT PITCH + TEMPO
    REM --------------------------------------------------------

    set /a PITCH_INT=%PITCH%

    for /f "delims=" %%P in ('powershell -NoProfile -Command "[math]::Pow(2,%PITCH%/12)"') do set "PITCH_FACTOR=%%P"

    ffmpeg -y -i "%INPUT%" ^
        -af "rubberband=pitch=!PITCH_FACTOR!:tempo=%TEMPO%" ^
        -c:a libmp3lame -b:a 192k ^
        "output\%NAME%_processed.mp3"

)

goto :eof


REM ============================================================
REM                 VIDEO PROCESSING
REM ============================================================

:PROCESS_VIDEO

set "INPUT=%~1"
set "NAME=%~n1"

echo.
echo Processing VIDEO:
echo %NAME%%~x1
echo.

if "%MODE%"=="1" (

    REM --------------------------------------------------------
    REM PITCH ONLY
    REM --------------------------------------------------------

    set /a PITCH_INT=%PITCH%

    for /f "delims=" %%P in ('powershell -NoProfile -Command "[math]::Pow(2,%PITCH%/12)"') do set "PITCH_FACTOR=%%P"

    ffmpeg -y -i "%INPUT%" ^
        -map 0:v:0 -map 0:a:0 ^
        -af "rubberband=pitch=!PITCH_FACTOR!:tempo=1" ^
        -c:v copy ^
        -c:a aac -b:a 192k ^
        -map_metadata 0 ^
        "output\%NAME%_processed.mp4"

)

if "%MODE%"=="2" (

    REM --------------------------------------------------------
    REM SPEED + PITCH
    REM --------------------------------------------------------

    ffmpeg -y -i "%INPUT%" ^
        -map 0:v:0 -map 0:a:0 ^
        -filter_complex "[0:v]setpts=PTS/%SPEED%[v];[0:a]asetrate=44100*%SPEED%,aresample=44100[a]" ^
        -map "[v]" -map "[a]" ^
        -c:v libx264 -preset medium -crf 18 ^
        -c:a aac -b:a 192k ^
        -map_metadata 0 ^
        "output\%NAME%_processed.mp4"

)

if "%MODE%"=="3" (

    REM --------------------------------------------------------
    REM TEMPO ONLY
    REM --------------------------------------------------------

    ffmpeg -y -i "%INPUT%" ^
        -map 0:v:0 -map 0:a:0 ^
        -filter_complex "[0:v]setpts=PTS/%TEMPO%[v];[0:a]atempo=%TEMPO%[a]" ^
        -map "[v]" -map "[a]" ^
        -c:v libx264 -preset medium -crf 18 ^
        -c:a aac -b:a 192k ^
        -map_metadata 0 ^
        "output\%NAME%_processed.mp4"

)

if "%MODE%"=="4" (

    REM --------------------------------------------------------
    REM INDEPENDENT PITCH + TEMPO
    REM --------------------------------------------------------

    for /f "delims=" %%P in ('powershell -NoProfile -Command "[math]::Pow(2,%PITCH%/12)"') do set "PITCH_FACTOR=%%P"

    ffmpeg -y -i "%INPUT%" ^
        -map 0:v:0 -map 0:a:0 ^
        -filter_complex "[0:v]setpts=PTS/%TEMPO%[v];[0:a]rubberband=pitch=!PITCH_FACTOR!:tempo=%TEMPO%[a]" ^
        -map "[v]" -map "[a]" ^
        -c:v libx264 -preset medium -crf 18 ^
        -c:a aac -b:a 192k ^
        -map_metadata 0 ^
        "output\%NAME%_processed.mp4"

)

goto :eof