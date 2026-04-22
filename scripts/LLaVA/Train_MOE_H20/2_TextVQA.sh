#!/bin/bash
set -euo pipefail

bash scripts/LLaVA/Train_MOE_H20/run_task.sh \
  2 \
  TextVQA \
  TextVQA/train.json \
  14 \
  ScienceQA
