#!/bin/bash
set -euo pipefail

if [ "$#" -ne 5 ]; then
  echo "Usage: $0 <TASK_IDX> <TASK_NAME> <DATA_REL_PATH> <TRAIN_BATCH_SIZE> <PREV_TASK_NAME_OR_NONE>"
  exit 1
fi

TASK_IDX=$1
TASK_NAME=$2
DATA_REL_PATH=$3
TRAIN_BATCH_SIZE=$4
PREV_TASK_NAME=$5

################## VICUNA ##################
PROMPT_VERSION=${PROMPT_VERSION:-v1}
MODEL_VERSION=${MODEL_VERSION:-vicuna-7b-v1.5}
################## VICUNA ##################

################## Runtime knobs ##################
GPUS=${GPUS:-0,1,2,3,4,5,6,7}
MASTER_PORT_BASE=${MASTER_PORT_BASE:-29600}
MASTER_PORT=$((MASTER_PORT_BASE + TASK_IDX))
DS_CONFIG=${DS_CONFIG:-./scripts/zero2.json}

MODEL_NAME_OR_PATH=${MODEL_NAME_OR_PATH:-./checkpoints/LLaVA/Vicuna/vicuna-7b-v1.5}
PRETRAIN_MM_MLP_ADAPTER=${PRETRAIN_MM_MLP_ADAPTER:-./checkpoints/LLaVA/Vicuna/vicuna-7b-v.15-projector/mm_projector.bin}
VISION_TOWER=${VISION_TOWER:-./checkpoints/LLaVA/clip-vit-large-patch14-336}

DATA_ROOT=${DATA_ROOT:-./playground/Instructions_Original}
IMAGE_FOLDER=${IMAGE_FOLDER:-./cl_dataset}
OUTPUT_ROOT=${OUTPUT_ROOT:-./checkpoints/LLaVA/CoIN_MOE_H20}

EXPERT_NUM=${EXPERT_NUM:-8}
LORA_R=${LORA_R:-16}
LORA_ALPHA=${LORA_ALPHA:-32}
LORA_DROPOUT=${LORA_DROPOUT:-0.05}

NUM_EPOCHS=${NUM_EPOCHS:-1}
GRAD_ACCUM_STEPS=${GRAD_ACCUM_STEPS:-8}
NUM_WORKERS=${NUM_WORKERS:-32}
SAVE_TOTAL_LIMIT=${SAVE_TOTAL_LIMIT:-2}
MM_PROJECTOR_LR=${MM_PROJECTOR_LR:-2e-5}
LEARNING_RATE=${LEARNING_RATE:-2e-4}
TB_LOG_DIR=${TB_LOG_DIR:-runs/LLaVA/CoIN_MOE_H20}
SEED=${SEED:-42}
AUTO_RESUME=${AUTO_RESUME:-false}
RESUME_FROM_CHECKPOINT=${RESUME_FROM_CHECKPOINT:-}
###################################################

DATA_PATH="${DATA_ROOT}/${DATA_REL_PATH}"
OUTPUT_DIR="${OUTPUT_ROOT}/${TASK_NAME}"
mkdir -p "$OUTPUT_DIR" "$TB_LOG_DIR/$TASK_NAME"

PREV_ARGS=""
if [ "$PREV_TASK_NAME" != "NONE" ]; then
  PREVIOUS_TASK_MODEL_PATH="${PREVIOUS_TASK_MODEL_PATH:-${OUTPUT_ROOT}/${PREV_TASK_NAME}}"
  PREV_ARGS="--previous_task_model_path ${PREVIOUS_TASK_MODEL_PATH}"
fi

RESUME_ARGS=""
if [ -n "$RESUME_FROM_CHECKPOINT" ]; then
  RESUME_ARGS="--resume_from_checkpoint $RESUME_FROM_CHECKPOINT"
fi

echo "[CoIN][MOE-H20] Task: ${TASK_NAME}"
echo "  data_path: ${DATA_PATH}"
echo "  output_dir: ${OUTPUT_DIR}"
echo "  experts: ${EXPERT_NUM}, lora_r: ${LORA_R}, lora_alpha: ${LORA_ALPHA}"
echo "  gpus: ${GPUS}, ds_config: ${DS_CONFIG}, workers: ${NUM_WORKERS}"

deepspeed --include "localhost:${GPUS}" --master_port "${MASTER_PORT}" ETrain/Train/LLaVA/train_mem.py \
    --deepspeed "${DS_CONFIG}" \
    --lora_enable True --lora_r "${LORA_R}" --lora_alpha "${LORA_ALPHA}" --lora_dropout "${LORA_DROPOUT}" --mm_projector_lr "${MM_PROJECTOR_LR}" \
    --expert_num "${EXPERT_NUM}" \
    --model_name_or_path "${MODEL_NAME_OR_PATH}" \
    --pretrain_mm_mlp_adapter "${PRETRAIN_MM_MLP_ADAPTER}" \
    ${PREV_ARGS} \
    --version "${PROMPT_VERSION}" \
    --data_path "${DATA_PATH}" \
    --image_folder "${IMAGE_FOLDER}" \
    --vision_tower "${VISION_TOWER}" \
    --mm_projector_type mlp2x_gelu \
    --mm_vision_select_layer -2 \
    --mm_use_im_start_end False \
    --mm_use_im_patch_token False \
    --image_aspect_ratio pad \
    --group_by_modality_length True \
    --bf16 True \
    --output_dir "${OUTPUT_DIR}" \
    --num_train_epochs "${NUM_EPOCHS}" \
    --per_device_train_batch_size "${TRAIN_BATCH_SIZE}" \
    --per_device_eval_batch_size 16 \
    --gradient_accumulation_steps "${GRAD_ACCUM_STEPS}" \
    --evaluation_strategy "no" \
    --save_strategy "epoch" \
    --save_total_limit "${SAVE_TOTAL_LIMIT}" \
    --learning_rate "${LEARNING_RATE}" \
    --weight_decay 0. \
    --warmup_ratio 0.03 \
    --lr_scheduler_type "cosine" \
    --logging_steps 1 \
    --tf32 True \
    --seed "${SEED}" \
    --model_max_length 2048 \
    --gradient_checkpointing True \
    --dataloader_num_workers "${NUM_WORKERS}" \
    --lazy_preprocess True \
    --report_to tensorboard \
    --logging_dir "${TB_LOG_DIR}/${TASK_NAME}" \
    $RESUME_ARGS
