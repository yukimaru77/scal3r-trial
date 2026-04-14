# scal3r-trial

GB10 / aarch64 reproduction of [Scal3R](https://github.com/zju3dv/Scal3R) (CVPR 2026 Highlight).

> **Scal3R**: Scalable Test-Time Training for Large-Scale 3D Reconstruction  
> Xie et al., CVPR 2026 — https://arxiv.org/abs/2604.08542

## Hardware

| Item | Value |
|------|-------|
| GPU | NVIDIA GB10 (Grace Blackwell SoC, DGX Spark-class) |
| Arch | aarch64 |
| Compute Capability | sm_121 |
| Unified Memory | ~128GB |
| Driver | 580.126.09 |
| CUDA Runtime | 13.0 (via driver) |

## Results — MipNeRF 360 `garden`, 30 images

| Metric | Value |
|--------|-------|
| Total inference time | ~45 seconds |
| Model load time | ~7 seconds |
| Peak VRAM | ~9.4 GB |
| Output poses | 30 camera matrices (mat.txt) |
| Point cloud | `points/whole.ply` — 457,834 vertices |
| Depths | 30 EXR depth maps |

All T1–T3 tests passed:
- T1: `python -m scal3r.run --help` works without error
- T2: 30-image inference completes, `mat.txt` has 30 entries
- T3: `points/whole.ply` is a valid colored point cloud (ASCII PLY, 457K vertices)

## Quickstart

### 1. Clone

```bash
git clone --recurse-submodules https://github.com/yukimaru77/scal3r-trial.git
cd scal3r-trial
```

### 2. Install Miniforge (aarch64)

```bash
wget https://github.com/conda-forge/miniforge/releases/latest/download/Miniforge3-Linux-aarch64.sh -O /tmp/miniforge.sh
bash /tmp/miniforge.sh -b -p $HOME/miniforge3
source $HOME/miniforge3/etc/profile.d/conda.sh
```

### 3. System Dependencies

```bash
sudo apt-get install -y nvidia-cuda-toolkit  # provides nvcc 12.0
```

### 4. Setup Environment

```bash
bash scripts/setup.sh
```

This creates the `scal3r` conda env, installs PyTorch nightly cu128 (aarch64),
all requirements, and downloads checkpoints.

### 5. Fetch Sample Data

```bash
bash scripts/fetch_samples.sh
```

Downloads MipNeRF 360 garden (~12GB) and extracts 30 evenly spaced images.

### 6. Run Inference

```bash
source $HOME/miniforge3/etc/profile.d/conda.sh && conda activate scal3r
cd vendor/Scal3R
python -m scal3r.run \
    --input_dir ../../data/samples/garden/images \
    --output_dir ../../outputs/garden \
    --save_dpt 1 \
    --save_xyz 1
```

### 7. Check Outputs

```
outputs/garden/
├── mat.txt          # 30 camera-to-world matrices (4×4 raveled)
├── intri.yml        # intrinsics (EasyVolcap format)
├── extri.yml        # extrinsics (EasyVolcap format)
├── depths/          # per-frame depth EXR files
├── masks/           # confidence masks
└── points/
    └── whole.ply    # colored point cloud (457K vertices, ~17MB)
```

## aarch64 Patches Applied

| Problem | Solution |
|---------|----------|
| No stable aarch64 cu128 PyTorch wheel | PyTorch nightly cu128 (`download.pytorch.org/whl/nightly/cu128`) |
| nvcc not in PATH | `sudo apt-get install nvidia-cuda-toolkit` |
| `*.JPG` glob miss (Linux case-sensitive) | Rename `.JPG` → `.jpg` in fetch script |
| flash-attn / xformers | Not required by this version of Scal3R |

See [docs/setup.md](docs/setup.md) for full details and [docs/troubleshooting.md](docs/troubleshooting.md) for all errors encountered.

## Repository Structure

```
scal3r-trial/
├── vendor/Scal3R/          # Upstream submodule (https://github.com/zju3dv/Scal3R)
├── data/
│   └── samples/
│       └── garden/
│           └── images/     # 30 subsampled garden images (gitignored)
├── outputs/                # Inference results (gitignored)
├── runs/                   # Run logs
├── scripts/
│   ├── setup.sh            # Environment setup
│   ├── fetch_samples.sh    # Sample data download and extraction
│   └── run_demo.sh         # Inference wrapper
├── docs/
│   ├── setup.md
│   ├── dev-workflow.md
│   └── troubleshooting.md
├── README.md
├── LICENSE
└── NOTICE
```

## Citation

```bibtex
@misc{xie2026scal3rscalabletesttimetraining,
  title={Scal3R: Scalable Test-Time Training for Large-Scale 3D Reconstruction},
  author={Tao Xie and Peishan Yang and Yudong Jin and Yingfeng Cai and Wei Yin
          and Weiqiang Ren and Qian Zhang and Wei Hua and Sida Peng
          and Xiaoyang Guo and Xiaowei Zhou},
  year={2026},
  eprint={2604.08542},
  archivePrefix={arXiv},
  primaryClass={cs.CV},
  url={https://arxiv.org/abs/2604.08542},
}
```
