# CoIN LLaVA MOE 训练（8xH20）

本目录提供适用于 H20 服务器的持续训练脚本，默认配置：

- `expert_num=8`
- `lora_r=16`
- `lora_alpha=32`
- `deepspeed=./scripts/zero2.json`
- `dataloader_num_workers=32`

## 1）存储软链（ln -s）

如果本地盘空间有限，建议把输出和日志挂到大盘，再软链回工程目录。

```bash
mkdir -p /mnt/exp_disk/$USER/coin_outputs
mkdir -p /mnt/exp_disk/$USER/coin_tb
mkdir -p /mnt/exp_disk/$USER/coin_data

# 训练输出目录
ln -sfn /mnt/exp_disk/$USER/coin_outputs ./checkpoints/LLaVA/CoIN_MOE_H20

# TensorBoard 日志目录（可选）
ln -sfn /mnt/exp_disk/$USER/coin_tb ./runs/LLaVA/CoIN_MOE_H20

# 数据目录（可选）
ln -sfn /mnt/exp_disk/$USER/coin_data ./cl_dataset
```

## 2）输出目录

当 `OUTPUT_ROOT=./checkpoints/LLaVA/CoIN_MOE_H20` 时，8 个任务输出分别为：

- `./checkpoints/LLaVA/CoIN_MOE_H20/ScienceQA`
- `./checkpoints/LLaVA/CoIN_MOE_H20/TextVQA`
- `./checkpoints/LLaVA/CoIN_MOE_H20/ImageNet`
- `./checkpoints/LLaVA/CoIN_MOE_H20/GQA`
- `./checkpoints/LLaVA/CoIN_MOE_H20/VizWiz`
- `./checkpoints/LLaVA/CoIN_MOE_H20/Grounding`
- `./checkpoints/LLaVA/CoIN_MOE_H20/VQAv2`
- `./checkpoints/LLaVA/CoIN_MOE_H20/OCRVQA`

TensorBoard 输出在：`runs/LLaVA/CoIN_MOE_H20/<TASK_NAME>`。

## 3）启动训练

单任务：

```bash
GPUS=0,1,2,3,4,5,6,7 \
OUTPUT_ROOT=./checkpoints/LLaVA/CoIN_MOE_H20 \
NUM_EPOCHS=1 \
bash scripts/LLaVA/Train_MOE_H20/1_Science.sh
```

8 任务顺序训练：

```bash
GPUS=0,1,2,3,4,5,6,7 \
OUTPUT_ROOT=./checkpoints/LLaVA/CoIN_MOE_H20 \
NUM_EPOCHS=1 \
bash scripts/LLaVA/Train_MOE_H20/Train_all.sh
```

## 4）常用参数覆盖

```bash
EXPERT_NUM=8
LORA_R=16
LORA_ALPHA=32
NUM_WORKERS=32
DS_CONFIG=./scripts/zero2.json
MASTER_PORT_BASE=29600
SAVE_TOTAL_LIMIT=2
```
