#!/usr/bin/env bash
# run_demo.sh — Run Scal3R inference on garden sample images
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VENDOR="$REPO_ROOT/vendor/Scal3R"
INPUT="$REPO_ROOT/data/samples/garden/images"
OUTPUT="$REPO_ROOT/outputs/garden"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
LOG_DIR="$REPO_ROOT/runs/$TIMESTAMP"

mkdir -p "$LOG_DIR" "$OUTPUT"

source "$HOME/miniforge3/etc/profile.d/conda.sh"
conda activate scal3r

export TORCH_CUDA_ARCH_LIST="12.0;12.1+PTX"

echo "[run_demo] Starting inference at $TIMESTAMP"
echo "[run_demo] Input: $INPUT"
echo "[run_demo] Output: $OUTPUT"
echo "[run_demo] Log: $LOG_DIR/run.log"

cd "$VENDOR"
{ time python -m scal3r.run \
    --input_dir "$INPUT" \
    --output_dir "$OUTPUT" \
    --save_dpt 1 \
    --save_xyz 1 ; } 2>&1 | tee "$LOG_DIR/run.log"

echo "[run_demo] Done. Results at $OUTPUT"
echo "[run_demo] PLY: $OUTPUT/points/whole.ply"
ls -lh "$OUTPUT/points/whole.ply" 2>/dev/null || echo "[run_demo] WARNING: PLY not found"
