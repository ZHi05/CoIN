# CoIN 对照实验训练指南（8xH20, MoE=8, LoRA r=16）

本指南对应脚本目录：`scripts/LLaVA/Train_MOE_H20`

## 1. 实验配置

- 模型：LLaVA (Vicuna-7B)
- 持续学习：8 个任务顺序训练
- MoE 专家数：`expert_num=8`
- LoRA 秩：`lora_r=16`
- 推荐 LoRA alpha：`lora_alpha=32`
- 多卡：8 卡 H20

## 2. 必须先做的存储软链（ln -s）

训练机本地盘空间有限时，建议把输出和日志放到挂载盘，再软链回项目目录。

```bash
cd /path/to/CoIN

mkdir -p /mnt/exp_disk/$USER/coin_outputs
mkdir -p /mnt/exp_disk/$USER/coin_tb
mkdir -p /mnt/exp_disk/$USER/coin_dataset

# 训练输出目录（checkpoint）
ln -sfn /mnt/exp_disk/$USER/coin_outputs ./checkpoints/LLaVA/CoIN_MOE_H20

# TensorBoard 日志目录
ln -sfn /mnt/exp_disk/$USER/coin_tb ./runs/LLaVA/CoIN_MOE_H20

# 如果数据在挂载盘，也做软链（可选）
ln -sfn /mnt/exp_disk/$USER/coin_dataset ./cl_dataset
```

## 3. 输出目录在哪里

设 `OUTPUT_ROOT=./checkpoints/LLaVA/CoIN_MOE_H20` 时，每个任务输出为：

1. `./checkpoints/LLaVA/CoIN_MOE_H20/ScienceQA`
2. `./checkpoints/LLaVA/CoIN_MOE_H20/TextVQA`
3. `./checkpoints/LLaVA/CoIN_MOE_H20/ImageNet`
4. `./checkpoints/LLaVA/CoIN_MOE_H20/GQA`
5. `./checkpoints/LLaVA/CoIN_MOE_H20/VizWiz`
6. `./checkpoints/LLaVA/CoIN_MOE_H20/Grounding`
7. `./checkpoints/LLaVA/CoIN_MOE_H20/VQAv2`
8. `./checkpoints/LLaVA/CoIN_MOE_H20/OCRVQA`

TensorBoard 日志在：

- `runs/LLaVA/CoIN_MOE_H20/<TASK_NAME>`

## 4. 一键跑完整 8 任务

```bash
cd /path/to/CoIN

GPUS=0,1,2,3,4,5,6,7 \
OUTPUT_ROOT=./checkpoints/LLaVA/CoIN_MOE_H20 \
EXPERT_NUM=8 \
LORA_R=16 \
LORA_ALPHA=32 \
NUM_WORKERS=32 \
DS_CONFIG=./scripts/zero2.json \
NUM_EPOCHS=1 \
bash scripts/LLaVA/Train_MOE_H20/Train_all.sh
```

## 5. 只跑单个任务（例：Task1）

```bash
cd /path/to/CoIN

GPUS=0,1,2,3,4,5,6,7 \
OUTPUT_ROOT=./checkpoints/LLaVA/CoIN_MOE_H20 \
EXPERT_NUM=8 \
LORA_R=16 \
LORA_ALPHA=32 \
NUM_WORKERS=32 \
DS_CONFIG=./scripts/zero2.json \
NUM_EPOCHS=1 \
bash scripts/LLaVA/Train_MOE_H20/1_Science.sh
```

## 6. 断点续训

可指定某个 checkpoint 恢复：

```bash
RESUME_FROM_CHECKPOINT=./checkpoints/LLaVA/CoIN_MOE_H20/ScienceQA/checkpoint-xxxx \
bash scripts/LLaVA/Train_MOE_H20/1_Science.sh
```

## 7. 关键可调参数

- `GPUS`：例如 `0,1,2,3,4,5,6,7`
- `DS_CONFIG`：默认 `./scripts/zero2.json`
- `NUM_WORKERS`：默认 32
- `SAVE_TOTAL_LIMIT`：默认 2（控制保留 checkpoint 数）
- `MASTER_PORT_BASE`：默认 29600（每任务自动 + task_idx，避免冲突）
