# FFmpeg Batch Video Converter (`v1.0.4`)

A lightweight Windows batch script wrapper around `ffmpeg` for batch-converting video files through either an interactive CLI menu or reusable `.cfg` profile files.

## Features

* **Interactive Menu or Config-Driven Automation** — Run interactively with step-by-step prompts, or load a `.cfg` file automatically or via drag-and-drop to skip menus and use consistent settings.
* **Constant Frame Rate (CFR) Enforcement** — Applies `-vsync cfr` when re-encoding video to help prevent sync issues on hardware media players such as Roku Streaming Sticks.
* **Multichannel 5.1 AAC Support** — Sets the output layout to `5.1` at 48 kHz when encoding six-channel AAC.
* **Hardware-Friendly Container Output** — Disables automatic global metadata copying with `-map_metadata -1` and applies `-movflags +faststart` to MP4 outputs.
* **Separate Output Folder** — Writes converted files into a `converted\` subdirectory by default. Existing output files with the same name are overwritten.

## Requirements

* **OS** — Windows 10 / 11 (Command Prompt / `.bat`)
* **FFmpeg** — [Gyan’s FFmpeg 4.4.1 release for Windows](https://github.com/GyanD/codexffmpeg/releases/tag/4.4.1)

### Exact FFmpeg build used with v1.0.4

Under **Assets**, select **`ffmpeg-4.4.1-full_build.7z`** (Windows x64, static Full build). Extract `bin\ffmpeg.exe` from the archive. The Essentials and shared packages are different builds.

Run `.\ffmpeg.exe -version` from the folder containing the executable. The first line should begin with `ffmpeg version 4.4.1-full_build-www.gyan.dev`.

To check for an exact match, run `Get-FileHash .\ffmpeg.exe -Algorithm SHA256` in PowerShell. The reference executable has this SHA-256 hash, which applies to the extracted file, not the archive.

```text
78c5b75623a0ac03c0fb9b047474685127f453bc6cef00b9af7d80e9eaf50c96
```

> **Roku and optical audio compatibility** — This setup uses FFmpeg 4.4.x (`Lavf58`) for 5.1 AAC in MP4 on older media players and TV-to-soundbar TOSLINK connections. If you upgrade to FFmpeg 7 or later, test multichannel playback on your equipment before converting a full batch.

## Quick Start

1. Place `ffmpeg_batch_converter.bat` in the folder containing your source videos.
2. Place `ffmpeg.exe` in the same folder or specify its full path in your `.cfg` file (e.g., `ffmpeg=C:\ffmpeg44\ffmpeg.exe`). The script checks that the file exists before launching FFmpeg, so a system `PATH` entry alone is insufficient.
3. Double-click `ffmpeg_batch_converter.bat` to use the interactive menu or create a `ffmpeg_batch.cfg` file in the same directory to load your preset automatically.

## Using Configuration Files (`.cfg`)

You can define reusable encoding profiles in plain-text `.cfg` files using `key=value` pairs (lines starting with `#` are treated as comments).

### Loading Priority

1. **Command-line argument / Drag-and-drop** — Pass a `.cfg` file path as the first argument (`ffmpeg_batch_converter.bat custom.cfg`) or drag-and-drop a `.cfg` file onto the `.bat` file.
2. **Default config file** — If no argument is supplied and a file named `ffmpeg_batch.cfg` exists in the same folder as the `.bat` script, it loads automatically.
3. **Interactive fallback** — If no configuration is loaded, the script launches the interactive prompt menus.

### Example `ffmpeg_batch.cfg`

```ini
# Path to ffmpeg executable
ffmpeg=C:\ffmpeg44\ffmpeg.exe
ffmpeg_loglevel=info
dest_dir=converted

# Source & Destination formats (avi, mkv, mp4)
source_extension=mp4
destination_extension=mp4

# Video settings (copy, libx264, libx265, libxvid)
video_codec=libx264
crf=18
preset=medium

# Audio settings (copy, aac, libmp3lame)
audio_codec=aac
audio_channels=6
audio_bitrate=384k
```

> **Formatting Notes**
>
> * Do not put spaces around `=` in `.cfg` files (use `crf=18`, not `crf = 18`).
> * When dragging a `.cfg` file onto the `.bat` script, keep both files inside the target video directory so Windows resolves the working folder to your media files.

## Configuration Reference

| Key | Default | Valid Values | Description |
| :--- | :--- | :--- | :--- |
| `ffmpeg` | `ffmpeg.exe` | File path | Path to `ffmpeg.exe` binary. |
| `ffmpeg_loglevel` | `info` | `quiet`, `panic`, `fatal`, `error`, `warning`, `info`, `verbose`, `debug` | Console verbosity passed to FFmpeg. |
| `dest_dir` | `converted` | Folder name/path | Output subdirectory for converted files. |
| `source_extension` | `mkv` | `avi`, `mkv`, `mp4` | File extension to scan for in the current directory. |
| `video_codec` | `copy` | `copy`, `libx264`, `libx265`, `libxvid` | Video stream mode or encoder. |
| `crf` | `20` | `0`–`51` | Constant Rate Factor quality target (ignored when `video_codec=copy`). |
| `preset` | `medium` | `ultrafast` through `placebo` | Encoder speed/compression tradeoff. |
| `audio_codec` | `copy` | `copy`, `aac`, `libmp3lame` | Audio stream mode or encoder. |
| `audio_channels` | `2` | `2` (Stereo), `6` (5.1) | Output channel count (`6` maps to `-channel_layout 5.1`). |
| `audio_bitrate` | `128k` | e.g., `128k`, `192k`, `224k`, `384k`, `448k`, `640k` | Target audio bitrate. |
| `destination_extension` | `mp4` | `avi`, `mkv`, `mp4` | Output container format. |

## Changelog

### `1.0.4`

* Quoted the configuration path to fix startup errors such as `(480p was unexpected at this time.`
* Quoted paths in conversion and missing-executable messages. Disabled delayed expansion to preserve exclamation marks in paths.

### `1.0.3`

* Added `.cfg` configuration file support (auto-loading `ffmpeg_batch.cfg` or accepting a `.cfg` path via CLI / drag-and-drop).

### `1.0.2`

* Added `-vsync cfr` across re-encoding presets (`libx264`, `libx265`, `libxvid`) to convert Variable Frame Rate sources to Constant Frame Rate.
* Added explicit `-channel_layout 5.1` mapping for 6-channel audio encodes.
* Added `-map_metadata -1` and `-movflags +faststart` for clean MP4 streaming headers.
* Fixed `libx265` parameters to use `profile=main10` with `yuv420p10le` instead of overriding CRF with lossless mode.
