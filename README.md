# FFmpeg Batch Video Converter (`v1.0.3`)

A lightweight Windows batch script wrapper around `ffmpeg` for batch-converting video files through either an interactive CLI menu or reusable `.cfg` profile files.

## Features

* **Interactive Menu or Config-Driven Automation:** Run interactively with step-by-step prompts, or load a `.cfg` file automatically / via drag-and-drop to skip menus and enforce consistent settings.
* **Constant Frame Rate (CFR) Enforcement:** Automatically applies `-vsync cfr` when re-encoding video to eliminate Variable Frame Rate (VFR) audio/video desync on strict hardware media players (such as Roku Streaming Sticks).
* **Clean Multichannel 5.1 AAC Support:** Maps 6-channel audio explicitly to the standard `5.1` (`C L R Ls Rs LFE`) layout at `48 kHz`.
* **Hardware-Friendly Container Output:** Strips legacy track metadata (`-map_metadata -1`) and applies `-movflags +faststart` on MP4 outputs for fast network/USB seeking.
* **Safe Non-Destructive Output:** Writes all converted files into a `converted\` subdirectory, leaving original source files untouched.

## Requirements

* **OS:** Windows 10 / 11 (Command Prompt / `.bat`)
* **FFmpeg:** Windows build of `ffmpeg.exe`
  > **Hardware Compatibility Note (Roku / Optical Audio):** If targeting older hardware media players or TV-to-soundbar TOSLINK/Optical chains with 5.1 AAC in MP4, using **FFmpeg 4.4.x (`Lavf58`)** is recommended over FFmpeg 7+ (`Lavf61`) for maximum MP4 audio descriptor compatibility.

## Quick Start

1. Place `ffmpeg_batch_converter.bat` in the folder containing your source videos.
2. Ensure `ffmpeg.exe` is in the same folder, in your system `PATH`, or specified inside your `.cfg` file (e.g., `ffmpeg=C:\ffmpeg44\ffmpeg.exe`).
3. Double-click `ffmpeg_batch_converter.bat` to use the interactive menu—or create a `ffmpeg_batch.cfg` file in the same directory to load your preset automatically.

## Using Configuration Files (`.cfg`)

You can define reusable encoding profiles in plain-text `.cfg` files using `key=value` pairs (lines starting with `#` are treated as comments).

### Loading Priority

1. **Command-line argument / Drag-and-drop:** Pass a `.cfg` file path as the first argument (`ffmpeg_batch_converter.bat custom.cfg`) or drag-and-drop a `.cfg` file onto the `.bat` file.
2. **Default config file:** If a file named `ffmpeg_batch.cfg` exists in the same folder as the `.bat` script, it loads automatically.
3. **Interactive fallback:** If no `.cfg` file is found, the script launches the interactive prompt menus.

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

> **Formatting Notes:**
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

### `1.0.3`
* Added `.cfg` configuration file support (auto-loading `ffmpeg_batch.cfg` or accepting a `.cfg` path via CLI / drag-and-drop).

### `1.0.2`
* Added `-vsync cfr` across re-encoding presets (`libx264`, `libx265`, `libxvid`) to convert Variable Frame Rate sources to Constant Frame Rate.
* Added explicit `-channel_layout 5.1` mapping for 6-channel audio encodes.
* Added `-map_metadata -1` and `-movflags +faststart` for clean MP4 streaming headers.
* Fixed `libx265` parameters to use `profile=main10` with `yuv420p10le` instead of overriding CRF with lossless mode.
