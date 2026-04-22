#!/bin/bash
set -euo pipefail

bash scripts/LLaVA/Train_MOE_H20/run_task.sh \
  1 \
  ScienceQA \
  ScienceQA/train.json \
  14 \
  NONE
