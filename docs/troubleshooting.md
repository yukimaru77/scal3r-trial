# Troubleshooting — scal3r-trial

This document records every error encountered during the GB10/aarch64 reproduction of Scal3R and how each was resolved.

---

## Error 1 — No PyTorch nightly wheels for aarch64 on stable index

**Context:** Attempted to install PyTorch from the stable cu128 index.

**Error:** No matching wheel for `aarch64` on `https://download.pytorch.org/whl/cu128`.

**Fix:** Use the nightly index instead:
```bash
pip install --pre torch torchvision --index-url https://download.pytorch.org/whl/nightly/cu128
```

**Status:** RESOLVED — nightly cu128 has aarch64 wheels (`torch-2.12.0.dev20260407+cu128`).

---

## Error 2 — `nvcc` not in PATH

**Context:** CUDA toolkit missing on the host system.

**Error:** `nvcc: command not found`

**Fix:**
```bash
sudo apt-get install -y nvidia-cuda-toolkit
```

This installs CUDA 12.0 headers and nvcc. Note: the runtime CUDA is 13.0 from the driver;
the installed nvcc is 12.0 but is sufficient for header detection by PyTorch extensions.

**Status:** RESOLVED

---

## Error 3 — `cuda-toolkit-12-8` package not found

**Context:** Attempted to install specific CUDA 12.8 toolkit via apt.

**Error:** `E: Unable to locate package cuda-toolkit-12-8`

**Fix:** Used `nvidia-cuda-toolkit` instead (CUDA 12.0), which is available in Ubuntu apt repos.

**Status:** RESOLVED — sm_121 support is provided by PyTorch nightly via PTX fallback.

---

## Error 4 — `--save_dpt true` invalid argument

**Context:** First inference attempt used `--save_dpt true`.

**Error:** `argument --save_dpt: invalid int value: 'true'`

**Fix:** Use integer values:
```bash
python -m scal3r.run ... --save_dpt 1 --save_xyz 1
```

**Status:** RESOLVED

---

## Error 5 — `FileNotFoundError: No images found` with `.JPG` files

**Context:** Garden images were stored as `.JPG` (uppercase), but scal3r globs for `*.jpg` (lowercase) on Linux (case-sensitive filesystem).

**Error:**
```
FileNotFoundError: No images found in .../data/samples/garden/images with patterns: *.png,*.jpg,*.jpeg,*.bmp
```

**Fix:** Rename `.JPG` to `.jpg`:
```bash
for f in data/samples/garden/images/*.JPG; do mv "$f" "${f%.JPG}.jpg"; done
```

The `fetch_samples.sh` script now performs this rename automatically.

**Status:** RESOLVED

---

## OpenCV imwrite warnings (non-fatal)

**Context:** During inference output writing.

**Warning:**
```
[ WARN] global loadsave.cpp:1140 imwrite_ An unsupported key(1) was specified and has been ignored.
```

These are non-fatal OpenCV warnings about unsupported EXIF/metadata keys when writing depth EXR files.
All outputs are written successfully.

**Status:** BENIGN (warning only, no fix needed)

---

## Notes on flash-attn / xformers

No flash-attn or xformers were required by Scal3R's `requirements.txt` or `pyproject.toml`.
These packages were not installed and not needed for inference.

**Status:** N/A — not applicable for this codebase version.

---

## Codex sandbox blocked (internal dev note)

**Context:** Initial attempt to use Codex subagent for orchestration.

**Error:** `bwrap: loopback: Failed RTM_NEWADDR: Operation not permitted`

**Fix:** Executed all steps directly via Bash (no Codex sandboxed shell).

**Status:** RESOLVED (workaround: direct execution)

