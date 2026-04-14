# Scal3R Reproduction — 仕様書

## 1. 目的

[zju3dv/Scal3R](https://github.com/zju3dv/Scal3R) (CVPR 2026 Highlight, "Scalable Test-Time Training for Large-Scale 3D Reconstruction") を GB10 (aarch64 / Blackwell) 環境で動作確認し、サンプル画像群から 3D 再構築結果（カメラポーズ + 深度 + 点群）を得る。

## 2. 成果物

| 成果物 | 場所 | 判定基準 |
|---|---|---|
| 動作する Conda 環境 `scal3r` | 手順は `docs/setup.md` | `python -m scal3r.run --help` がエラーなく表示 |
| チェックポイント | `vendor/Scal3R/data/checkpoints/scal3r.pt`, `dino_salad.ckpt` | SHA256 一致 |
| サンプル入力画像 | `data/samples/<dataset>/images/*.jpg` (最低20枚) | 後述 §4 |
| 推論出力 | `outputs/<tag>/{poses.json, depth/, pointcloud.ply}` | PLY が Meshlab 等で開ける |
| ログ | `runs/<timestamp>/run.log` | GPU使用率・所要時間を記録 |
| GitHub リポジトリ | `yukimaru77/scal3r-trial` | push 済み、README に実行手順 |

## 3. 入出力

- **入力**: 静止画像フォルダ (JPEG/PNG、最低2枚、推奨20〜100枚)
- **出力**:
  - カメラ内部/外部パラメータ (4×4 matrix × N)
  - 深度マップ (任意)
  - 点群 PLY (任意)

## 4. サンプルデータ（候補）

有名データセットから2〜3枚ではなく、3D再構築タスク上 **シーケンス全体** が必要。以下のいずれか1つを採用:

| 候補 | 概要 | 入手 | 枚数 |
|---|---|---|---|
| **Mip-NeRF 360** `garden` | 有名、屋外シーン、360° | `wget https://storage.googleapis.com/gresearch/refraw360/360_v2.zip` | ~185 |
| **Tanks and Temples** `Truck` | 有名、中規模オブジェクト | 公式DL (要申請) | ~251 |
| **DTU** `scan24` | 定番、背景シンプル | 公式DL | 49 |
| **ETH3D** `courtyard` | SfM系ベンチ | 公式DL | ~38 |

**採用**: Mip-NeRF 360 `garden` の `images_4/` から均等に **30枚** サンプリング。理由:
- 無認証・直接DL可
- NHT-trial でも同データを再利用可能で効率的
- 典型的な屋外シーンで失敗パターンも観察しやすい

## 5. 環境セットアップ手順（想定）

```bash
cd scal3r-trial
git submodule add https://github.com/zju3dv/Scal3R vendor/Scal3R
bash scripts/setup.sh            # conda env create, checkpoint dl, aarch64 patch
bash scripts/fetch_samples.sh    # Mip-NeRF 360 garden から 30枚抽出
bash scripts/run_demo.sh         # 推論実行
```

### aarch64 / Blackwell 対応ポイント (予想)

1. `requirements.txt` を確認し、`torch`, `xformers` は nightly aarch64 cu128 wheel に置き換え
2. VGGT 依存の事前学習モデルが x86 pickle 前提でないか確認
3. flash-attention 使用箇所は `--disable-flash-attn` または代替パスを調査
4. `install.sh` の中で x86 前提の CUDA kernel コンパイルが失敗した場合、`TORCH_CUDA_ARCH_LIST="12.1"` 付与

## 6. 検証項目

| # | 項目 | 期待結果 |
|---|---|---|
| T1 | `python -m scal3r.run --help` | usage が表示されエラーなし |
| T2 | 30枚 garden 画像で推論 | 完走し `poses.json` が生成、30個のpose |
| T3 | PLY 出力 | Meshlab で開いて人間目視で庭園の構造が確認できる |
| T4 | 所要時間・VRAM | ログに残し README に記載 |

## 7. リスク & フォールバック

| リスク | 対応 |
|---|---|
| aarch64 で torch/xformers が入らない | PyTorch nightly の cu128 aarch64 wheel または NGC コンテナ `nvcr.io/nvidia/pytorch:25.XX-py3` にフォールバック |
| チェックポイント DL 失敗 | HuggingFace CLI (`huggingface-cli download`) で再取得、hash 検証 |
| 推論が OOM | `--block_size` / `--overlap_size` を下げる、または画像数を 15→10 へ縮退 |
| 完全に動かない | T1 のみ達成 → `docs/troubleshooting.md` に詳細記録し ABORT。README に "build verified, inference blocked" と明記 |

## 8. 完了条件 (Definition of Done)

- [ ] T1〜T3 すべて PASS、または T1 PASS + 失敗理由の詳細記録
- [ ] `docs/setup.md`, `docs/dev-workflow.md`, `docs/troubleshooting.md` 完備
- [ ] サンプル出力（PLY or スクリーンショット）が `outputs/` にコミット可能サイズで保存
- [ ] `yukimaru77/scal3r-trial` に push 済み、README 手順どおりに他者が再現できる
- [ ] 元プロジェクトのライセンスを確認し LICENSE/NOTICE に反映

## 9. 非目標

- オリジナルチェックポイントの再学習
- 新データセットへの精度評価
- UI/可視化ツールの新規実装
