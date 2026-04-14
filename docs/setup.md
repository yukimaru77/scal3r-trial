# Setup Guide — scal3r-trial (GB10 / aarch64 / Blackwell sm_121)

## Target Hardware

- Host: im3d, Ubuntu 24.04, Linux 6.17, **aarch64**
- GPU: **NVIDIA GB10** (Grace Blackwell SoC, DGX Spark-class)
- Compute Capability: **sm_121**
- Unified Memory: ~128GB
- Driver: 580.126.09, CUDA Version: 13.0 (reported by nvidia-smi)

## Prerequisites

- `git` with submodule support
- `wget` and `curl`
- `sudo` access for apt packages
- `gh` CLI authenticated as target user

## Step 1 — Clone the Trial Repo

```bash
git clone --recurse-submodules https://github.com/yukimaru77/scal3r-trial.git
cd scal3r-trial
```

## Step 2 — Install System Dependencies

```bash
# Install nvcc (CUDA 12.0 toolkit via apt — used only for CUDA header detection)
sudo apt-get install -y nvidia-cuda-toolkit
nvcc --version  # should show CUDA 12.0
```

> Note: The runtime CUDA is 13.0 from the driver; the system nvcc is 12.0.
> PyTorch nightly cu128 wheels are used, which support sm_121 via the +PTX fallback.

## Step 3 — Install Miniforge (aarch64)

```bash
wget https://github.com/conda-forge/miniforge/releases/latest/download/Miniforge3-Linux-aarch64.sh -O /tmp/miniforge.sh
bash /tmp/miniforge.sh -b -p $HOME/miniforge3
source $HOME/miniforge3/etc/profile.d/conda.sh
```

## Step 4 — Run Setup Script

```bash
bash scripts/setup.sh
```

This script:
1. Creates conda env `scal3r` with Python 3.10
2. Installs PyTorch nightly cu128 (aarch64 wheels from `download.pytorch.org/whl/nightly/cu128`)
3. Installs all requirements from `vendor/Scal3R/requirements.txt`
4. Installs `scal3r` in editable mode from `vendor/Scal3R`
5. Downloads checkpoints to `vendor/Scal3R/data/checkpoints/`

## Step 5 — Fetch Sample Data

```bash
bash scripts/fetch_samples.sh
```

Downloads MipNeRF 360 dataset (~12GB) and subsamples 30 evenly spaced images
from `garden/images/` into `data/samples/garden/images/`.

> NOTE: Source images are `.JPG` (uppercase). The script renames them to `.jpg`
> because scal3r's glob patterns are case-sensitive (`*.jpg` only).

## Step 6 — Activate and Verify

```bash
source $HOME/miniforge3/etc/profile.d/conda.sh
conda activate scal3r
python -m scal3r.run --help
```

## aarch64 / Blackwell-Specific Patches Applied

| Issue | Fix |
|-------|-----|
| No aarch64 PyTorch stable wheel for cu128 | Used PyTorch nightly cu128 (aarch64 wheels exist) |
| No nvcc in PATH | Installed `nvidia-cuda-toolkit` via apt (CUDA 12.0) |
| sm_121 not in stable PyTorch build targets | PyTorch nightly includes sm_121 support; +PTX fallback used |
| Source images are `.JPG` uppercase | Rename to `.jpg` for case-sensitive glob matching |

## Checkpoint Paths

| File | Location |
|------|----------|
| `scal3r.pt` | `vendor/Scal3R/data/checkpoints/scal3r.pt` (~4.8GB) |
| `dino_salad.ckpt` | `vendor/Scal3R/data/checkpoints/dino_salad.ckpt` (~335MB) |

Checkpoints are excluded from git (see `.gitignore`). Re-download with:

```bash
source $HOME/miniforge3/etc/profile.d/conda.sh && conda activate scal3r
hf download xbillowy/Scal3R scal3r.pt --repo-type model --local-dir vendor/Scal3R/data/checkpoints
curl -L https://github.com/serizba/salad/releases/download/v1.0.0/dino_salad.ckpt \
     -o vendor/Scal3R/data/checkpoints/dino_salad.ckpt
```

## Environment Summary

```
conda env: scal3r (Python 3.10)
torch: 2.12.0.dev20260407+cu128
torchvision: 0.27.0.dev20260407+cu128
CUDA available: True
GPU: NVIDIA GB10
```
