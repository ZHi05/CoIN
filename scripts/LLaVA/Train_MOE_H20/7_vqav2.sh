#!/bin/bash
set -euo pipefail

bash scripts/LLaVA/Train_MOE_H20/run_task.sh \
  7 \
  VQAv2 \
  VQAv2/train.json \
  14 \
  Grounding
