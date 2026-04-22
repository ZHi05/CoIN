#!/bin/bash
set -euo pipefail

bash scripts/LLaVA/Train_MOE_H20/run_task.sh \
  6 \
  Grounding \
  Grounding/train.json \
  14 \
  VizWiz
