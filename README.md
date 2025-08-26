# Video Downscaler (`downscale.bat`)

Re-encode a video to a custom resolution, quality (CRF/CQ), and optional FPS using FFmpeg. Defaults to the source video’s resolution when you don’t specify one (detected via `ffprobe`).

---

## ✨ Features

* **Resolution control**: set any `WIDTHxHEIGHT`, or keep the source resolution automatically.
* **Quality via CRF (CQ)**: lower = higher quality; higher = smaller files.
* **Optional FPS change**: re-time output to a specific frame rate, or keep original.
* **Fast audio handling**: audio is **stream-copied** (`-c:a copy`) for speed/lossless audio when compatible.
* **Predictable output names**: `<basename>_<WIDTH>x<HEIGHT>_CQ<CRF>[_fps<FPS>].mp4`.

---

## ✅ Requirements

* **Windows** (Batch script)
* **FFmpeg** (both `ffmpeg` and `ffprobe`) available on `PATH`

> Confirm installation: `ffmpeg -version` and `ffprobe -version` should both work in a new terminal.

---

## 📦 Installation

1. Install FFmpeg (includes `ffprobe`).
2. Put `downscale.bat` somewhere convenient (e.g., alongside your videos or in a folder on your `PATH`).

---

## 🚀 Quick Start

* **Interactive mode**: double‑click the script or run with **no arguments** and follow the prompts.
* **CLI mode**:

```bat
 downscale.bat <input> [resolution] [CQ/CRF] [FPS]
```

**Arguments**

* `<input>`: Path to the input video file (required).
* `[resolution]`: Desired output size like `1920x1080` or `1280x720`. Leave blank to keep source resolution.
* `[CQ/CRF]`: Quality level `0–51` (lower = higher quality). Defaults to **30**.
* `[FPS]`: Target frame rate. Leave blank to keep original.

> Tip (skipping args): In CLI, you can pass `""` to skip a position. Example: keep original resolution with CRF 23 → `"" 23`.

---

## 🧪 Examples

**1) Keep original resolution, just set quality to CRF 23**

```bat
 downscale.bat "D:\clips\source.mov" "" 23
```

**2) Downscale to 1280×720 at 60 fps, CRF 24**

```bat
 downscale.bat clip.mp4 1280x720 24 60
```

**3) Change only FPS to 48, keep source resolution and default CRF (30)**

```bat
 downscale.bat clip.mp4 "" "" 48
```

**4) Batch-convert all MP4 files in a folder (PowerShell)**

```powershell
Get-ChildItem -Filter *.mp4 | ForEach-Object {
  & .\downscale.bat $_.FullName 1920x1080 23 60
}
```

---

## 📝 Output

* **Container**: MP4
* **Video codec**: H.264 (`libx264`), `-preset medium`
* **Audio**: copied from source (`-c:a copy`)
* **Overwrite behavior**: Script uses `-y` so existing output files with the same name are **overwritten** without asking.
* **Filename pattern**: `<base>_<RES>_CQ<CQ>[_fps<FPS>].mp4`

  * Example → `vacation_1280x720_CQ23_fps60.mp4`

---

## 🎛 Quality & Preset Notes

* **CRF (CQ) scale**: `0–51` (lower = better quality, larger files). Typical good range: **18–28**. Script default is **30** for smaller files.
* **Preset**: `-preset medium` balances speed and compression. You can edit the script to use `faster` (quicker, larger files) or `slow` (slower, smaller files).

---

## 🔧 Customization (Optional)

* **Keep aspect ratio**: As written, `scale=WxH` will scale exactly to your chosen dimensions. If you want to **preserve aspect ratio** and pad instead of stretch, change the `-vf` line to something like:

```bat
-vf "scale=WIDTH:HEIGHT:force_original_aspect_ratio=decrease,pad=WIDTH:HEIGHT:(ow-iw)/2:(oh-ih)/2"
```

* **Re-encode audio to AAC** (for maximum MP4 compatibility): replace `-c:a copy` with:

```bat
-c:a aac -b:a 192k
```

* **Try HEVC (H.265)** for smaller files at similar quality (slower to encode):

```bat
-c:v libx265 -crf %CQ% -preset medium
```

> GPU encoders (e.g., `h264_nvenc`, `hevc_nvenc`) are possible but use different quality knobs than CRF. If you switch, adjust flags accordingly.

---

## ❗ Troubleshooting

* **`ffprobe` not found**: Ensure FFmpeg is properly installed and both `ffmpeg.exe` and `ffprobe.exe` are on your `PATH`.
* **`Could not write header` / audio errors**: Your source audio codec may be incompatible with MP4 when copying. Re-encode audio to AAC (see customization above).
* **Unexpected stretching**: Use the aspect‑ratio‑preserving filter shown above.
* **Output overwritten**: The script uses `-y`. If you’d prefer prompts, remove `-y` from the ffmpeg command.

---

## 📄 How It Works (Script Highlights)

* Detects source resolution via `ffprobe` and uses it as the default if you don’t supply one.
* Builds a clear output name reflecting your choices.
* Runs FFmpeg with:

  * `-vf scale=<res>`
  * optional `-r <fps>`
  * `-c:v libx264 -crf <cq> -preset medium`
  * `-c:a copy`

---

## 👤 Credit

Created by **aidan (c1x3)**. Enjoy!
