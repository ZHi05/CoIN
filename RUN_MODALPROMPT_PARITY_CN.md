# CoIN 对比实验运行说明（对齐 ModalPrompt）

本文档面向如下目标：

- 使用与 `ModalPrompt` 尽量一致的目录标准
- 在 `CoIN` 中运行 `MoELoRA` 作为对比方法
- 用一行命令直接跑完训练
- 用一行命令直接跑完评测
- 明确最终结果去哪里抄

## 1. 目录标准

请在仓库根目录按下面方式准备目录，这和你在 `ModalPrompt` 中准备的目录保持一致：

```bash
models/
instructions/
datasets/
checkpoints/
results/
runs/
```

当前 `CoIN` 脚本默认读取：

- 基础模型：`models/llava_v1.5-7b`
- projector：`models/llava_v1.5-7b/mm_projector.bin`
- vision tower：`models/clip-vit-large-patch14-336`
- 指令数据：`instructions/<Task>/*.json`
- 图像数据：`datasets/`
- 训练输出：`checkpoints/CoIN_MOE_H20/`
- 评测输出：`results/CoIN/`
- 日志输出：`runs/CoIN_MOE_H20/`

## 2. 训练前需要保证存在的文件

训练共同依赖：

- `models/llava_v1.5-7b/config.json`
- `models/llava_v1.5-7b/mm_projector.bin`
- `models/clip-vit-large-patch14-336/config.json`
- `instructions/ScienceQA/train.json`
- `instructions/TextVQA/train.json`
- `instructions/ImageNet/train.json`
- `instructions/GQA/train.json`
- `instructions/VizWiz/train.json`
- `instructions/Grounding/train.json`
- `instructions/VQAv2/train.json`
- `instructions/OCRVQA/train.json`

评测共同依赖：

- `instructions/ScienceQA/test.json`
- `instructions/TextVQA/val.json`
- `instructions/ImageNet/test.json`
- `instructions/GQA/test.json`
- `instructions/VizWiz/val.json`
- `instructions/Grounding/test.json`
- `instructions/VQAv2/val.json`
- `instructions/OCRVQA/test.json`
- `datasets/ScienceQA/pid_splits.json`
- `datasets/ScienceQA/problems.json`
- `datasets/TextVQA/TextVQA_0.5.1_val.json`

## 3. 一行命令跑完整训练

在仓库根目录执行：

```bash
GPUS=0,1,2,3,4,5,6,7 bash scripts/LLaVA/Train_MOE_H20/Train_all.sh
```

说明：

- 这条命令会顺序训练 8 个任务
- 默认 `epoch=4`
- 默认输出目录为 `checkpoints/CoIN_MOE_H20`
- 默认日志目录为 `runs/CoIN_MOE_H20`

如果你需要显式固定参数，可以用这一条：

```bash
GPUS=0,1,2,3,4,5,6,7 OUTPUT_ROOT=./checkpoints/CoIN_MOE_H20 TB_LOG_DIR=./runs/CoIN_MOE_H20 NUM_EPOCHS=4 DS_CONFIG=./scripts/zero2.json bash scripts/LLaVA/Train_MOE_H20/Train_all.sh
```

## 4. 一行命令跑完整评测

训练完成后，在仓库根目录执行：

```bash
GPUS=0,1,2,3,4,5,6,7 bash scripts/LLaVA/Eval/Eval_all.sh
```

如果你希望显式指定结果目录：

```bash
GPUS=0,1,2,3,4,5,6,7 RESULT_ROOT=./results/CoIN bash scripts/LLaVA/Eval/Eval_all.sh
```

说明：

- 该命令会按 `ModalPrompt` 的下三角 BWT 评测标准运行
- 每个任务目录会自动保存分片结果、合并结果和评测结果
- 已存在结果时会自动跳过推理并复用已有输出

## 5. 结果去哪抄

### 5.1 训练结果

训练完成后，模型权重在：

- `checkpoints/CoIN_MOE_H20/ScienceQA`
- `checkpoints/CoIN_MOE_H20/TextVQA`
- `checkpoints/CoIN_MOE_H20/ImageNet`
- `checkpoints/CoIN_MOE_H20/GQA`
- `checkpoints/CoIN_MOE_H20/VizWiz`
- `checkpoints/CoIN_MOE_H20/Grounding`
- `checkpoints/CoIN_MOE_H20/VQAv2`
- `checkpoints/CoIN_MOE_H20/OCRVQA`

如果你做持续学习对比实验，通常最终要用各 stage 对应目录下的模型。

### 5.2 评测结果

评测输出在：

- `results/CoIN/ScienceQA/<Stage>/`
- `results/CoIN/TextVQA/<Stage>/`
- `results/CoIN/ImageNet/<Stage>/`
- `results/CoIN/GQA/<Stage>/`
- `results/CoIN/VizWiz/<Stage>/`
- `results/CoIN/Grounding/<Stage>/`
- `results/CoIN/VQAv2/<Stage>/`
- `results/CoIN/OCRVQA/<Stage>/`

重点抄这些文件：

- ScienceQA：`output_result.jsonl`
- 其他任务：任务目录下评测脚本生成的结果文件，如 `results.json`、`Result.text`、或任务专属汇总文件
- 通用推理输出：`merge.jsonl`

如果你只是要整理论文表格，建议优先看每个任务目录下的：

- `merge.jsonl`
- 最终评测输出文件
- GQA 的 `testdev_balanced_predictions.json`

## 6. 推荐实验顺序

建议你在两边都使用同一套目录和相同的随机种子：

```bash
SEED=42
GPUS=0,1,2,3,4,5,6,7
```

推荐顺序：

1. 先跑 `ModalPrompt` 训练与评测
2. 再跑 `CoIN` 的 `Train_MOE_H20/Train_all.sh`
3. 再跑 `CoIN` 的 `Eval_all.sh`
4. 最后统一从 `results/` 目录抄表

## 7. 最小抄表路径

如果你只想知道最后去哪看，记住这两个根目录就够了：

- 模型：`checkpoints/CoIN_MOE_H20/`
- 结果：`results/CoIN/`

其中论文对比实验最常抄的是：

- `results/CoIN/<Task>/<Stage>/`

