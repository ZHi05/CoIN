#!/bin/bash
set -e

if [ "$#" -ne 4 ]; then
  echo "Usage: bash scripts/LLaVA/Eval/1_eval_sqa.sh <STAGE> <MODEL_PATH> <CUR_TASK> <NUM_TASKS>"
  exit 1
fi

STAGE=$1
MODEL_PATH=$2
CUR_TASK=$3
NUM_TASKS=$4
GPUS=${GPUS:-${CUDA_VISIBLE_DEVICES:-0}}
SEED=${SEED:-42}
RESULT_ROOT=${RESULT_ROOT:-./results/CoIN}
GENERATE_PROMPTS=${GENERATE_PROMPTS:-0}
PROCS_PER_GPU=${PROCS_PER_GPU:-1}
PREFETCH_WORKERS=${PREFETCH_WORKERS:-32}
PREFETCH_WINDOW=${PREFETCH_WINDOW:-64}
PREFETCH_CACHE_SIZE=${PREFETCH_CACHE_SIZE:-128}
EVAL_FLUSH_INTERVAL=${EVAL_FLUSH_INTERVAL:-32}
export PYTHONHASHSEED=${SEED}
export CUBLAS_WORKSPACE_CONFIG=${CUBLAS_WORKSPACE_CONFIG:-:4096:8}
export TOKENIZERS_PARALLELISM=${TOKENIZERS_PARALLELISM:-false}

RESULT_DIR=${RESULT_DIR:-${RESULT_ROOT}/ScienceQA}

MODEL_BASE_ARGS=""
if [ -z "${MODEL_BASE+x}" ]; then
    MODEL_BASE="./models/llava_v1.5-7b"
fi
if [ -n "$MODEL_BASE" ]; then
    MODEL_BASE_ARGS="--model-base $MODEL_BASE"
fi

mkdir -p "$RESULT_DIR/$STAGE"

MERGE_FILE="$RESULT_DIR/$STAGE/merge.jsonl"
ANALYSIS_FILE="$RESULT_DIR/$STAGE/output_result.jsonl"
OLD_IFS=$IFS
IFS=','
set -- $GPUS
IFS=$OLD_IFS
GPU_COUNT=$#
if [ "$GPU_COUNT" -lt 1 ]; then
    echo "GPUS 参数无效: $GPUS"
    exit 1
fi
CHUNKS=$((GPU_COUNT * PROCS_PER_GPU))

has_chunks() {
    set -- "$RESULT_DIR/$STAGE"/*_*.jsonl
    [ -e "$1" ]
}

rebuild_merge_if_needed() {
    if has_chunks; then
        cat "$RESULT_DIR/$STAGE"/*_*.jsonl > "$MERGE_FILE"
    fi
}

run_analysis() {
    python -m ETrain.Eval.LLaVA.CoIN.eval_science_qa \
        --base-dir ./datasets/ScienceQA \
        --result-file "$MERGE_FILE" \
        --output-file "$RESULT_DIR/$STAGE/output.jsonl" \
        --output-result "$ANALYSIS_FILE"

    if [ "$GENERATE_PROMPTS" = "1" ]; then
        python -m ETrain.Eval.LLaVA.CoIN.create_prompt \
            --rule ./ETrain/Eval/LLaVA/CoIN/rule.json \
            --questions ./instructions/ScienceQA/test.json \
            --results "$MERGE_FILE"
    fi
}

run_inference() {
    OLD_IFS=$IFS
    IFS=','
    set -- $GPUS
    IFS=$OLD_IFS
    IDX=0
    for GPU_ID in "$@"; do
        PROC_IDX=0
        while [ "$PROC_IDX" -lt "$PROCS_PER_GPU" ]; do
            CUDA_VISIBLE_DEVICES="$GPU_ID" python -m ETrain.Eval.LLaVA.CoIN.model_vqa_science \
                --model-path "$MODEL_PATH" \
                $MODEL_BASE_ARGS \
                --question-file ./instructions/ScienceQA/test.json \
                --image-folder ./datasets \
                --answers-file "$RESULT_DIR/$STAGE/${CHUNKS}_${IDX}.jsonl" \
                --num-chunks "$CHUNKS" \
                --chunk-idx "$IDX" \
                --temperature 0 \
                --conv-mode vicuna_v1 \
                --prefetch-workers "$PREFETCH_WORKERS" \
                --prefetch-window "$PREFETCH_WINDOW" \
                --prefetch-cache-size "$PREFETCH_CACHE_SIZE" \
                --flush-interval "$EVAL_FLUSH_INTERVAL" &
            IDX=$((IDX + 1))
            PROC_IDX=$((PROC_IDX + 1))
        done
    done
    wait
}

if [ -f "$ANALYSIS_FILE" ]; then
    echo "已存在输出: $ANALYSIS_FILE"
    exit 0
fi

if [ -f "$MERGE_FILE" ] || has_chunks; then
    echo "检测到已有推理输出，跳过推理，仅执行结果分析..."
    rebuild_merge_if_needed
    run_analysis
    exit 0
fi

run_inference
rebuild_merge_if_needed
run_analysis
