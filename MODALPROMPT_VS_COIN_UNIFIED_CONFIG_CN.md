# ModalPrompt vs CoIN 对比实验统一配置表

本文档用于把 `ModalPrompt` 与 `CoIN(MoELoRA)` 放到同一套对比实验标准下。

## 1. 统一目录标准

| 项目 | ModalPrompt | CoIN | 建议统一值 |
| --- | --- | --- | --- |
| 基础模型目录 | `models/llava_v1.5-7b` | 现在已改为 `models/llava_v1.5-7b` | `models/llava_v1.5-7b` |
| CLIP 目录 | `models/clip-vit-large-patch14-336` | 现在已改为 `models/clip-vit-large-patch14-336` | `models/clip-vit-large-patch14-336` |
| 指令目录 | `instructions/` | 现在已改为 `instructions/` | `instructions/` |
| 图像目录 | `datasets/` | 现在已改为 `datasets/` | `datasets/` |
| checkpoint 根目录 | `checkpoints/ModalPrompt/` | `checkpoints/CoIN_MOE_H20/` | 各自独立，但同挂在 `checkpoints/` 下 |
| 结果根目录 | `results/ModalPrompt/` | `results/CoIN/` | 各自独立，但同挂在 `results/` 下 |
| 日志根目录 | `runs/ModalPrompt/` | `runs/CoIN_MOE_H20/` | 各自独立，但同挂在 `runs/` 下 |

## 2. 统一训练配置

| 配置项 | ModalPrompt | CoIN | 统一建议 |
| --- | --- | --- | --- |
| 基座模型 | LLaVA v1.5 7B | LLaVA v1.5 7B | 相同 |
| 训练方式 | Prompt Tuning | MoE-LoRA | 保留方法差异 |
| 任务顺序 | 8 任务顺序训练 | 8 任务顺序训练 | 相同 |
| `num_tasks` | 8 | 脚本顺序固定 8 任务 | 相同 |
| epoch | 4 | 已改默认 4 | 相同 |
| learning rate | `2e-4` | `2e-4` | 相同 |
| warmup ratio | `0.03` | `0.03` | 相同 |
| scheduler | cosine | cosine | 相同 |
| bf16 | True | True | 相同 |
| model max length | 2048 | 2048 | 相同 |
| save strategy | epoch | epoch | 相同 |
| save total limit | 2 | 2 | 相同 |
| deepspeed | `scripts/zero2.json` | `scripts/zero2.json` | 相同 |
| seed | 42 | 42 | 相同 |

## 3. 统一评测配置

| 配置项 | ModalPrompt | CoIN | 统一建议 |
| --- | --- | --- | --- |
| 评测组织 | 下三角 BWT | 已改为下三角 BWT | 相同 |
| 脚本接口 | `<STAGE> <MODEL_PATH> <CUR_TASK> <NUM_TASKS>` | 已改成相同 | 相同 |
| `GPUS` 环境变量 | 支持 | 支持 | 相同 |
| `SEED` 环境变量 | 支持 | 支持 | 相同 |
| `RESULT_ROOT` 环境变量 | 支持 | 支持 | 相同 |
| `MODEL_BASE` 环境变量 | 支持 | 支持 | 相同 |
| 断点续跑 | 支持 | 支持 | 相同 |

## 4. 统一数据文件需求

| 类别 | ModalPrompt | CoIN | 当前结论 |
| --- | --- | --- | --- |
| `instructions/<Task>/train.json` | 需要 | 需要 | 相同 |
| `instructions/<Task>/test.json` | 需要 | 需要 | 相同 |
| `instructions/<Task>/val.json` | 部分任务需要 | 部分任务需要 | 相同 |
| `datasets/` 图像目录 | 需要 | 需要 | 相同 |
| `datasets/ScienceQA/pid_splits.json` | 需要 | 需要 | 相同 |
| `datasets/ScienceQA/problems.json` | 需要 | 需要 | 相同 |
| `datasets/TextVQA/TextVQA_0.5.1_val.json` | 需要 | 需要 | 相同 |

## 5. 训练命令对照

### ModalPrompt

```bash
GPUS=0,1,2,3,4,5,6,7 bash scripts/ModalPrompt/Train/train_all.sh
```

### CoIN

```bash
GPUS=0,1,2,3,4,5,6,7 bash scripts/LLaVA/Train_MOE_H20/Train_all.sh
```

## 6. 评测命令对照

### ModalPrompt

```bash
GPUS=0,1,2,3,4,5,6,7 bash scripts/ModalPrompt/Eval/eval_all.sh
```

### CoIN

```bash
GPUS=0,1,2,3,4,5,6,7 bash scripts/LLaVA/Eval/Eval_all.sh
```

## 7. 结果抄表位置对照

| 项目 | ModalPrompt | CoIN |
| --- | --- | --- |
| checkpoint 根目录 | `checkpoints/ModalPrompt/` | `checkpoints/CoIN_MOE_H20/` |
| 评测结果根目录 | `results/ModalPrompt/` | `results/CoIN/` |
| 任务结果目录 | `results/ModalPrompt/<Task>/<Stage>/` | `results/CoIN/<Task>/<Stage>/` |

## 8. 当前仍然保留的合理差异

以下差异不建议强行抹平：

| 项目 | ModalPrompt | CoIN | 原因 |
| --- | --- | --- | --- |
| 核心方法 | Prompt Tuning | MoE-LoRA | 这是方法本身差异 |
| batch size | 按任务各不相同 | 按任务各不相同 | 显存开销不同，不宜硬统一 |
| 任务内部模型参数 | prompt 相关 | expert/lora 相关 | 方法定义不同 |

## 9. 推荐论文写法

如果你要在论文中表述统一设置，可以写成：

1. 两种方法均采用 LLaVA-v1.5-7B 作为基础模型。
2. 两种方法均在相同任务顺序、相同指令文件、相同图像数据、相同 epoch 数和相同评测协议下运行。
3. 评测均采用 8 任务 continual instruction tuning 的下三角回放标准。
4. 方法差异仅保留在参数高效微调机制本身。

