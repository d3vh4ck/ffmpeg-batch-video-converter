@echo off
setlocal
rem ffmpeg batch video converter 1.0.4

rem Default settings
set "ffmpeg=ffmpeg.exe"
rem loglevel: quiet, panic, fatal, error, warning, info, verbose, debug
set "ffmpeg_loglevel=info"
set "dest_dir=converted"
set "source_extension=mkv"
set "video_codec=copy"
set "crf=20"
set "preset=medium"
set "audio_codec=copy"
set "audio_channels=2"
set "audio_bitrate=128k"
set "video_params="
set "audio_params="
set "destination_extension=mp4"
set "config_loaded=0"
set "config_file="

rem Check if a config file was passed as an argument (or dragged onto the .bat), otherwise look for default ffmpeg_batch.cfg
if not "%~1"=="" (
	if exist "%~1" set "config_file=%~1"
) else (
	if exist "%~dp0ffmpeg_batch.cfg" set "config_file=%~dp0ffmpeg_batch.cfg"
)

if defined config_file (
	for /F "usebackq eol=# tokens=1,* delims==" %%A in ("%config_file%") do (
		if not "%%~A"=="" set "%%~A=%%~B"
	)
	set "config_loaded=1"
)

if not exist "%ffmpeg%" goto FFMPEG_MISSING

cls

rem Script header
echo .
echo ffmpeg batch video converter 1.0.3
if "%config_loaded%"=="1" (
	echo Loaded configuration: "%config_file%"
	goto CONVERT
)

rem Source file extension selection menu
echo .
echo Select the source file extension:
echo 1 - AVI
echo 2 - MKV (default)
echo 3 - MP4
echo 4 - Exit
set "ui_src="
set /P "ui_src=Make a selection then press ENTER: "
if "%ui_src%"=="" set "source_extension=mkv"
if "%ui_src%"=="1" set "source_extension=avi"
if "%ui_src%"=="2" set "source_extension=mkv"
if "%ui_src%"=="3" set "source_extension=mp4"
if "%ui_src%"=="4" goto END

rem Video encoder selection menu
echo .
echo Select the video codec:
echo 1 - Copy (default)
echo 2 - x265
echo 3 - x264
echo 4 - XVID
echo 5 - Exit
set "ui2="
set /P "ui2=Make a selection then press ENTER: "
if "%ui2%"=="" set "video_codec=copy"
if "%ui2%"=="1" set "video_codec=copy"
if "%ui2%"=="2" set "video_codec=libx265"
if "%ui2%"=="3" set "video_codec=libx264"
if "%ui2%"=="4" set "video_codec=libxvid"
if "%ui2%"=="5" goto END

rem If no video encoding, skip video configuration
if "%video_codec%"=="copy" goto AUDIO_CONFIG

:VIDEO_CONFIG
rem Constant Rate Factor selection menu
echo .
echo Enter the Constant Rate Factor (CRF) (0-51):
echo Default: 20
echo Type EXIT to exit.
set "ui3="
set /P "ui3=Enter a value then press ENTER: "
if "%ui3%"=="" (
	set "crf=20"
) else (
	set "crf=%ui3%"
)
if /I "%ui3%"=="EXIT" goto END

rem Preset selection menu
echo .
echo Select the compression efficiency preset:
echo 1 - ultrafast
echo 2 - superfast
echo 3 - veryfast
echo 4 - faster
echo 5 - fast
echo 6 - medium (default)
echo 7 - slow
echo 8 - slower
echo 9 - veryslow
echo 10 - placebo
echo 11 - Exit
set "ui4="
set /P "ui4=Make a selection then press ENTER: "
if "%ui4%"=="" set "preset=medium"
if "%ui4%"=="1" set "preset=ultrafast"
if "%ui4%"=="2" set "preset=superfast"
if "%ui4%"=="3" set "preset=veryfast"
if "%ui4%"=="4" set "preset=faster"
if "%ui4%"=="5" set "preset=fast"
if "%ui4%"=="6" set "preset=medium"
if "%ui4%"=="7" set "preset=slow"
if "%ui4%"=="8" set "preset=slower"
if "%ui4%"=="9" set "preset=veryslow"
if "%ui4%"=="10" set "preset=placebo"
if "%ui4%"=="11" goto END

:AUDIO_CONFIG
rem Audio encoder selection menu
echo .
echo Select the audio codec:
echo 1 - Copy
echo 2 - AAC (default)
echo 3 - MP3
echo 4 - Exit
set "ui5="
set /P "ui5=Make a selection then press ENTER: "
if "%ui5%"=="" set "audio_codec=aac"
if "%ui5%"=="1" set "audio_codec=copy"
if "%ui5%"=="2" set "audio_codec=aac"
if "%ui5%"=="3" set "audio_codec=libmp3lame"
if "%ui5%"=="4" goto END

rem If no audio encoding, skip audio configuration
if "%audio_codec%"=="copy" goto DESTINATION_CONFIG

rem Audio channel selection menu
echo .
echo Select the number of audio channels:
echo 1 - 2 (default)
echo 2 - 5.1
echo 3 - Exit
set "ui_ch="
set /P "ui_ch=Make a selection then press ENTER: "
if "%ui_ch%"=="" set "audio_channels=2"
if "%ui_ch%"=="1" set "audio_channels=2"
if "%ui_ch%"=="2" set "audio_channels=6"
if "%ui_ch%"=="3" goto END

rem Audio bitrate selection menu
echo .
echo Select the audio bitrate:
echo 1 - 128k
echo 2 - 160k
echo 3 - 192k
echo 4 - 224k
echo 5 - 384k
echo 6 - 448k
echo 7 - 640k (default)
echo 8 - Exit
set "ui6="
set /P "ui6=Make a selection then press ENTER: "
if "%ui6%"=="" set "audio_bitrate=640k"
if "%ui6%"=="1" set "audio_bitrate=128k"
if "%ui6%"=="2" set "audio_bitrate=160k"
if "%ui6%"=="3" set "audio_bitrate=192k"
if "%ui6%"=="4" set "audio_bitrate=224k"
if "%ui6%"=="5" set "audio_bitrate=384k"
if "%ui6%"=="6" set "audio_bitrate=448k"
if "%ui6%"=="7" set "audio_bitrate=640k"
if "%ui6%"=="8" goto END

:DESTINATION_CONFIG
rem Destination file extension menu
echo .
echo Select the destination file extension:
echo 1 - AVI
echo 2 - MKV
echo 3 - MP4 (default)
echo 4 - Exit
set "ui_dest="
set /P "ui_dest=Make a selection then press ENTER: "
if "%ui_dest%"=="" set "destination_extension=mp4"
if "%ui_dest%"=="1" set "destination_extension=avi"
if "%ui_dest%"=="2" set "destination_extension=mkv"
if "%ui_dest%"=="3" set "destination_extension=mp4"
if "%ui_dest%"=="4" goto END

:CONVERT
echo .
echo Selections:
echo     Source file extension: %source_extension%
echo     Video codec: %video_codec%
if not "%video_codec%"=="copy" (
	echo     CRF: %crf%
	echo     Preset: %preset%
)
echo     Audio codec: %audio_codec%
if not "%audio_codec%"=="copy" (
	echo     Audio bitrate: %audio_bitrate%
	echo     Audio channels: %audio_channels%
)
echo     Destination file extension: %destination_extension%
echo .
pause

set "video_params="
if "%video_codec%"=="libx265" set "video_params=-vsync cfr -vtag hvc1 -pix_fmt yuv420p10le -x265-params profile=main10 -crf %crf% -preset %preset%"
if "%video_codec%"=="libx264" set "video_params=-vsync cfr -pix_fmt yuv420p -crf %crf% -preset %preset%"
if "%video_codec%"=="libxvid" set "video_params=-vsync cfr -vtag xvid -crf %crf% -preset %preset%"

set "channel_layout=stereo"
if "%audio_channels%"=="6" set "channel_layout=5.1"
set "audio_params="
if not "%audio_codec%"=="copy" set "audio_params=-ac %audio_channels% -channel_layout %channel_layout% -ar 48000 -b:a %audio_bitrate%"

set "mux_params=-map_metadata -1"
if /I "%destination_extension%"=="mp4" set "mux_params=-map_metadata -1 -movflags +faststart"

if not exist "*.%source_extension%" (
	echo No *.%source_extension% files found in current directory.
	goto END
)

if not exist "%dest_dir%" md "%dest_dir%"

for %%f in ("*.%source_extension%") do (
	echo.
	echo Converting '%%f' to '%dest_dir%\%%~nf.%destination_extension%'
	"%ffmpeg%" -y -hide_banner -loglevel %ffmpeg_loglevel% -i "%%f" -c:v %video_codec% %video_params% -c:a %audio_codec% %audio_params% %mux_params% "%dest_dir%\%%~nf.%destination_extension%"
)
goto END

:FFMPEG_MISSING
echo ffmpeg.exe not found. Modify this script or your .cfg file with the correct location to ffmpeg.exe.
echo Current ffmpeg location: %ffmpeg%
goto END

:END
pause
