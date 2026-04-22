#!/bin/bash
set -euo pipefail

bash scripts/LLaVA/Train_MOE_H20/run_task.sh \
  4 \
  GQA \
  GQA/train.json \
  6 \
  ImageNet
