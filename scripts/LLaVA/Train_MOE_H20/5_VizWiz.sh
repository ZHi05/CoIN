#!/bin/bash
set -euo pipefail

bash scripts/LLaVA/Train_MOE_H20/run_task.sh \
  5 \
  VizWiz \
  VizWiz/train.json \
  14 \
  GQA
