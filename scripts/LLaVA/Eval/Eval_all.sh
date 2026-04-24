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

GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/1_eval_sqa.sh Finetune ./checkpoints/CoIN/ScienceQA_lora 1 8
GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/2_eval_textqa.sh Finetune ./checkpoints/CoIN/TextVQA_lora 2 8
GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/3_eval_ImageNet.sh Finetune ./checkpoints/CoIN/ImageNet_lora 3 8
GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/4_eval_gqa.sh Finetune ./checkpoints/CoIN/GQA_lora 4 8
GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/5_eval_vizwiz.sh Finetune ./checkpoints/CoIN/VizWiz_lora 5 8
GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/6_eval_grounding.sh Finetune ./checkpoints/CoIN/Grounding_lora 6 8
GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/7_eval_vqav2.sh Finetune ./checkpoints/CoIN/VQAv2_lora 7 8
GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/8_eval_ocrvqa.sh Finetune ./checkpoints/CoIN/OCRVQA_lora 8 8

GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/1_eval_sqa.sh TextVQA ./checkpoints/CoIN/TextVQA_lora 2 8

GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/1_eval_sqa.sh ImageNet ./checkpoints/CoIN/ImageNet_lora 3 8
GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/2_eval_textqa.sh ImageNet ./checkpoints/CoIN/ImageNet_lora 3 8

GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/1_eval_sqa.sh GQA ./checkpoints/CoIN/GQA_lora 4 8
GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/2_eval_textqa.sh GQA ./checkpoints/CoIN/GQA_lora 4 8
GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/3_eval_ImageNet.sh GQA ./checkpoints/CoIN/GQA_lora 4 8

GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/1_eval_sqa.sh VizWiz ./checkpoints/CoIN/VizWiz_lora 5 8
GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/2_eval_textqa.sh VizWiz ./checkpoints/CoIN/VizWiz_lora 5 8
GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/3_eval_ImageNet.sh VizWiz ./checkpoints/CoIN/VizWiz_lora 5 8
GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/4_eval_gqa.sh VizWiz ./checkpoints/CoIN/VizWiz_lora 5 8

GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/1_eval_sqa.sh Grounding ./checkpoints/CoIN/Grounding_lora 6 8
GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/2_eval_textqa.sh Grounding ./checkpoints/CoIN/Grounding_lora 6 8
GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/3_eval_ImageNet.sh Grounding ./checkpoints/CoIN/Grounding_lora 6 8
GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/4_eval_gqa.sh Grounding ./checkpoints/CoIN/Grounding_lora 6 8
GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/5_eval_vizwiz.sh Grounding ./checkpoints/CoIN/Grounding_lora 6 8

GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/1_eval_sqa.sh VQAv2 ./checkpoints/CoIN/VQAv2_lora 7 8
GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/2_eval_textqa.sh VQAv2 ./checkpoints/CoIN/VQAv2_lora 7 8
GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/3_eval_ImageNet.sh VQAv2 ./checkpoints/CoIN/VQAv2_lora 7 8
GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/4_eval_gqa.sh VQAv2 ./checkpoints/CoIN/VQAv2_lora 7 8
GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/5_eval_vizwiz.sh VQAv2 ./checkpoints/CoIN/VQAv2_lora 7 8
GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/6_eval_grounding.sh VQAv2 ./checkpoints/CoIN/VQAv2_lora 7 8

GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/1_eval_sqa.sh OCRVQA ./checkpoints/CoIN/OCRVQA_lora 8 8
GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/2_eval_textqa.sh OCRVQA ./checkpoints/CoIN/OCRVQA_lora 8 8
GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/3_eval_ImageNet.sh OCRVQA ./checkpoints/CoIN/OCRVQA_lora 8 8
GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/4_eval_gqa.sh OCRVQA ./checkpoints/CoIN/OCRVQA_lora 8 8
GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/5_eval_vizwiz.sh OCRVQA ./checkpoints/CoIN/OCRVQA_lora 8 8
GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/6_eval_grounding.sh OCRVQA ./checkpoints/CoIN/OCRVQA_lora 8 8
GPUS="$GPUS" SEED="$SEED" RESULT_ROOT="$RESULT_ROOT" bash ./scripts/LLaVA/Eval/7_eval_vqav2.sh OCRVQA ./checkpoints/CoIN/OCRVQA_lora 8 8
