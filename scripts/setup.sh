#!/usr/bin/env bash
# setup.sh — Set up scal3r conda environment for aarch64 / GB10 (Blackwell sm_121)
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MINIFORGE="$HOME/miniforge3"
ENV_NAME="scal3r"
VENDOR="$REPO_ROOT/vendor/Scal3R"
CHECKPOINTS="$VENDOR/data/checkpoints"

log() { echo "[setup] $*"; }
die() { echo "[setup] ERROR: $*" >&2; exit 1; }

# 1. Ensure miniforge
if ! command -v conda >/dev/null 2>&1 && [[ ! -f "$MINIFORGE/bin/conda" ]]; then
    log "Installing Miniforge3 for aarch64..."
    wget -q https://github.com/conda-forge/miniforge/releases/latest/download/Miniforge3-Linux-aarch64.sh -O /tmp/miniforge.sh
    bash /tmp/miniforge.sh -b -p "$MINIFORGE"
fi

if [[ -f "$MINIFORGE/etc/profile.d/conda.sh" ]]; then
    # shellcheck disable=SC1091
    source "$MINIFORGE/etc/profile.d/conda.sh"
elif ! command -v conda >/dev/null 2>&1; then
    die "conda not found. Install miniforge manually."
fi

# 2. Create env
if ! conda env list | awk '{print $1}' | grep -Fxq "$ENV_NAME"; then
    log "Creating conda env: $ENV_NAME (Python 3.10)"
    conda create -n "$ENV_NAME" python=3.10 -y
fi
conda activate "$ENV_NAME"

# 3. Install PyTorch nightly cu128 (aarch64 compatible)
log "Installing PyTorch nightly cu128 for aarch64..."
export TORCH_CUDA_ARCH_LIST="12.0;12.1+PTX"
pip install --pre torch torchvision --index-url https://download.pytorch.org/whl/nightly/cu128

# 4. Install requirements
log "Installing requirements..."
pip install -r "$VENDOR/requirements.txt"

# 5. Install scal3r in editable mode
log "Installing scal3r (editable)..."
pip install -e "$VENDOR"

# 6. Download checkpoints
mkdir -p "$CHECKPOINTS"
if [[ ! -f "$CHECKPOINTS/scal3r.pt" ]]; then
    log "Downloading scal3r.pt from HuggingFace..."
    hf download xbillowy/Scal3R scal3r.pt --repo-type model --local-dir "$CHECKPOINTS"
fi
if [[ ! -f "$CHECKPOINTS/dino_salad.ckpt" ]]; then
    log "Downloading dino_salad.ckpt..."
    curl -L https://github.com/serizba/salad/releases/download/v1.0.0/dino_salad.ckpt \
        -o "$CHECKPOINTS/dino_salad.ckpt"
fi

log "Verifying installation..."
python -m scal3r.run --help | head -3

log "Setup complete. Activate with: conda activate $ENV_NAME"
