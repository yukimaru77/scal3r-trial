# Development Workflow — scal3r-trial

## Quick Reference

### Activate Environment

```bash
source $HOME/miniforge3/etc/profile.d/conda.sh
conda activate scal3r
```

### Verify Installation

```bash
python -m scal3r.run --help
python -c "import torch; print(torch.cuda.get_device_name(0))"
```

### Run Inference

```bash
cd vendor/Scal3R  # required: configs are resolved relative to release root
python -m scal3r.run \
    --input_dir /path/to/images \
    --output_dir outputs/my_scene \
    --save_dpt 1 \
    --save_xyz 1
```

### Run on Garden Sample (30 images)

```bash
source $HOME/miniforge3/etc/profile.d/conda.sh && conda activate scal3r
cd vendor/Scal3R
python -m scal3r.run \
    --input_dir ../../data/samples/garden/images \
    --output_dir ../../outputs/garden \
    --save_dpt 1 \
    --save_xyz 1
```

Expected output:
- `outputs/garden/mat.txt` — 30 camera-to-world matrices (4×4 raveled to 1×16, one per line)
- `outputs/garden/intri.yml` / `extri.yml` — EasyVolcap format camera parameters
- `outputs/garden/depths/` — per-frame depth EXR files
- `outputs/garden/points/whole.ply` — full colored point cloud (~17MB)

### Re-fetch Sample Data

```bash
bash scripts/fetch_samples.sh
```

### Re-download Checkpoints

```bash
source $HOME/miniforge3/etc/profile.d/conda.sh && conda activate scal3r
hf download xbillowy/Scal3R scal3r.pt --repo-type model \
    --local-dir vendor/Scal3R/data/checkpoints
curl -L https://github.com/serizba/salad/releases/download/v1.0.0/dino_salad.ckpt \
     -o vendor/Scal3R/data/checkpoints/dino_salad.ckpt
```

### GPU Monitoring During Inference

```bash
# In a separate terminal:
watch -n 1 nvidia-smi
```

## Key CLI Arguments

| Argument | Type | Default | Notes |
|----------|------|---------|-------|
| `--input_dir` | str | required | Directory of input images |
| `--output_dir` | str | auto | Default: `data/result/custom/<tag>/` inside vendor |
| `--save_dpt` | int | 0 | 1 = save depth EXR files |
| `--save_xyz` | int | 0 | 1 = save point cloud PLY |
| `--block_size` | int | 60 | Frames per inference block |
| `--overlap_size` | int | 30 | Overlap between blocks |
| `--max_images` | int | -1 | Cap on number of images (-1 = all) |
| `--offload_batches` | int | 0 | Offload batches to disk for low-VRAM usage |

## Typical Timings (GB10, 30 images)

| Stage | Time |
|-------|------|
| Model load | ~7s |
| Preprocessing (29 images) | ~2s |
| DINOv2 embedding | ~4s |
| Aggregator (24 iterations) | ~17s |
| Decoder | ~1s |
| Pose graph optimization | ~1s |
| Total | ~45s |
| Peak VRAM | ~9.4GB |
