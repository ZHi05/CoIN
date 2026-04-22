#!/bin/bash
set -euo pipefail

bash scripts/LLaVA/Train_MOE_H20/run_task.sh \
  3 \
  ImageNet \
  ImageNet/train.json \
  16 \
  TextVQA
