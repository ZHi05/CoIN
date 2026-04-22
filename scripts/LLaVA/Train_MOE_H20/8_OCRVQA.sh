#!/bin/bash
set -euo pipefail

bash scripts/LLaVA/Train_MOE_H20/run_task.sh \
  8 \
  OCRVQA \
  OCRVQA/train.json \
  10 \
  VQAv2
