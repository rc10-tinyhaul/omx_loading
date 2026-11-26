#!/usr/bin/env bash
# 학습. 사용: scripts/train.sh <act|diffusion> <데이터셋 이름> [추가 옵션]
# 예: scripts/train.sh act load_easy_sat1 --steps=20000 --save_freq=5000
set -eu
source "$(dirname "$0")/env.sh"
policy="${1:?act 또는 diffusion}"; name="${2:?데이터셋 이름}"; shift 2
job="${policy}_${name}"
lerobot-train \
  --dataset.repo_id="local/$name" --dataset.root="$OMX_DATA_ROOT/$name" \
  --policy.type="$policy" --policy.device=cuda --policy.push_to_hub=false \
  --output_dir="$OMX_OUTPUT_ROOT/train/$job" --job_name="$job" "$@"
