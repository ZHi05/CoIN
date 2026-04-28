#!/bin/bash
set -e

# eval_all.sh 逻辑说明：
# 1) 前 8 行：每个 stage 的“当前任务性能”（Stage=t 时评估 task t）
# 2) 后续分组：每到新 stage，仅回测之前见过的任务（即 BWT 下三角评估）
# 3) 通过环境变量控制：
#    - GPUS=0,1,2,3
#    - SEED=42
#    - RESULT_ROOT=./results/CoIN

GPUS=${GPUS:-0}
SEED=${SEED:-42}
RESULT_ROOT=${RESULT_ROOT:-./results/CoIN}
CKPT_ROOT=${CKPT_ROOT:-./checkpoints/CoIN}

GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/1_eval_sqa.sh Finetune "${CKPT_ROOT}/ScienceQA" 1 8
GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/2_eval_textqa.sh Finetune "${CKPT_ROOT}/TextVQA" 2 8
GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/3_eval_ImageNet.sh Finetune "${CKPT_ROOT}/ImageNet" 3 8
GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/4_eval_gqa.sh Finetune "${CKPT_ROOT}/GQA" 4 8
GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/5_eval_vizwiz.sh Finetune "${CKPT_ROOT}/VizWiz" 5 8
GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/6_eval_grounding.sh Finetune "${CKPT_ROOT}/Grounding" 6 8
GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/7_eval_vqav2.sh Finetune "${CKPT_ROOT}/VQAv2" 7 8
GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/8_eval_ocrvqa.sh Finetune "${CKPT_ROOT}/OCRVQA" 8 8

GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/1_eval_sqa.sh TextVQA "${CKPT_ROOT}/TextVQA" 2 8

GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/1_eval_sqa.sh ImageNet "${CKPT_ROOT}/ImageNet" 3 8
GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/2_eval_textqa.sh ImageNet "${CKPT_ROOT}/ImageNet" 3 8

GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/1_eval_sqa.sh GQA "${CKPT_ROOT}/GQA" 4 8
GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/2_eval_textqa.sh GQA "${CKPT_ROOT}/GQA" 4 8
GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/3_eval_ImageNet.sh GQA "${CKPT_ROOT}/GQA" 4 8

GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/1_eval_sqa.sh VizWiz "${CKPT_ROOT}/VizWiz" 5 8
GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/2_eval_textqa.sh VizWiz "${CKPT_ROOT}/VizWiz" 5 8
GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/3_eval_ImageNet.sh VizWiz "${CKPT_ROOT}/VizWiz" 5 8
GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/4_eval_gqa.sh VizWiz "${CKPT_ROOT}/VizWiz" 5 8

GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/1_eval_sqa.sh Grounding "${CKPT_ROOT}/Grounding" 6 8
GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/2_eval_textqa.sh Grounding "${CKPT_ROOT}/Grounding" 6 8
GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/3_eval_ImageNet.sh Grounding "${CKPT_ROOT}/Grounding" 6 8
GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/4_eval_gqa.sh Grounding "${CKPT_ROOT}/Grounding" 6 8
GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/5_eval_vizwiz.sh Grounding "${CKPT_ROOT}/Grounding" 6 8

GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/1_eval_sqa.sh VQAv2 "${CKPT_ROOT}/VQAv2" 7 8
GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/2_eval_textqa.sh VQAv2 "${CKPT_ROOT}/VQAv2" 7 8
GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/3_eval_ImageNet.sh VQAv2 "${CKPT_ROOT}/VQAv2" 7 8
GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/4_eval_gqa.sh VQAv2 "${CKPT_ROOT}/VQAv2" 7 8
GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/5_eval_vizwiz.sh VQAv2 "${CKPT_ROOT}/VQAv2" 7 8
GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/6_eval_grounding.sh VQAv2 "${CKPT_ROOT}/VQAv2" 7 8

GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/1_eval_sqa.sh OCRVQA "${CKPT_ROOT}/OCRVQA" 8 8
GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/2_eval_textqa.sh OCRVQA "${CKPT_ROOT}/OCRVQA" 8 8
GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/3_eval_ImageNet.sh OCRVQA "${CKPT_ROOT}/OCRVQA" 8 8
GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/4_eval_gqa.sh OCRVQA "${CKPT_ROOT}/OCRVQA" 8 8
GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/5_eval_vizwiz.sh OCRVQA "${CKPT_ROOT}/OCRVQA" 8 8
GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/6_eval_grounding.sh OCRVQA "${CKPT_ROOT}/OCRVQA" 8 8
GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/7_eval_vqav2.sh OCRVQA "${CKPT_ROOT}/OCRVQA" 8 8
