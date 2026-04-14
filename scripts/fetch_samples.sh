#!/usr/bin/env bash
# fetch_samples.sh — Download MipNeRF 360 garden scene and subsample 30 images
set -euo pipefail

DEST_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/data/samples/garden/images"
ZIP_PATH="/tmp/360_v2.zip"
EXTRACT_PATH="/tmp/360_extracted"
N_IMAGES=30

echo "[fetch_samples] Downloading MipNeRF 360 dataset (360_v2.zip, ~12GB)..."
if [[ ! -f "$ZIP_PATH" ]]; then
    wget https://storage.googleapis.com/gresearch/refraw360/360_v2.zip -O "$ZIP_PATH"
else
    echo "[fetch_samples] Using cached $ZIP_PATH"
fi

echo "[fetch_samples] Extracting garden/images..."
mkdir -p "$EXTRACT_PATH"
unzip -q "$ZIP_PATH" "garden/images/*" -d "$EXTRACT_PATH" 2>/dev/null || true

IMAGES_SRC="$EXTRACT_PATH/garden/images"
if [[ ! -d "$IMAGES_SRC" ]]; then
    echo "[fetch_samples] ERROR: Expected $IMAGES_SRC, not found." >&2
    exit 1
fi

echo "[fetch_samples] Subsampling $N_IMAGES evenly spaced images..."
mkdir -p "$DEST_DIR"

python3 - <<EOF
import os, shutil

src = "$IMAGES_SRC"
dst = "$DEST_DIR"
n = $N_IMAGES

images = sorted([f for f in os.listdir(src) if f.lower().endswith('.jpg') or f.lower().endswith('.png')])
total = len(images)
if total < n:
    selected = images
else:
    indices = [int(i * (total - 1) / (n - 1)) for i in range(n)]
    selected = [images[i] for i in indices]

for f in selected:
    shutil.copy(os.path.join(src, f), os.path.join(dst, f))

print(f"Copied {len(selected)} of {total} images to {dst}")
EOF

echo "[fetch_samples] Done. Images at: $DEST_DIR"
ls "$DEST_DIR" | wc -l
