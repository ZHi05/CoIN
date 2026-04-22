#!/bin/bash
set -euo pipefail

echo "[CoIN][MOE-H20] Output root: ${OUTPUT_ROOT:-./checkpoints/LLaVA/CoIN_MOE_H20}"
echo "[CoIN][MOE-H20] Task output dirs:"
echo "  1 ScienceQA  -> \${OUTPUT_ROOT}/ScienceQA"
echo "  2 TextVQA    -> \${OUTPUT_ROOT}/TextVQA"
echo "  3 ImageNet   -> \${OUTPUT_ROOT}/ImageNet"
echo "  4 GQA        -> \${OUTPUT_ROOT}/GQA"
echo "  5 VizWiz     -> \${OUTPUT_ROOT}/VizWiz"
echo "  6 Grounding  -> \${OUTPUT_ROOT}/Grounding"
echo "  7 VQAv2      -> \${OUTPUT_ROOT}/VQAv2"
echo "  8 OCRVQA     -> \${OUTPUT_ROOT}/OCRVQA"

bash scripts/LLaVA/Train_MOE_H20/1_Science.sh
bash scripts/LLaVA/Train_MOE_H20/2_TextVQA.sh
bash scripts/LLaVA/Train_MOE_H20/3_ImageNet.sh
bash scripts/LLaVA/Train_MOE_H20/4_GQA.sh
bash scripts/LLaVA/Train_MOE_H20/5_VizWiz.sh
bash scripts/LLaVA/Train_MOE_H20/6_Grounding.sh
bash scripts/LLaVA/Train_MOE_H20/7_vqav2.sh
bash scripts/LLaVA/Train_MOE_H20/8_OCRVQA.sh
