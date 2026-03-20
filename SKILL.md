---
name: code-change-butterfly-audit
description: >-
  Performs systematic post-change impact audits (blast radius, contracts, build/config, tests, runtime)
  for frontend and backend codebases. Use after local edits, refactors, hotfixes, or when the user asks
  for butterfly-effect analysis, regression impact, 蝴蝶效应, or 全量影响检查.
---

# 代码变更蝴蝶效应审计

## 目标

把「看似微小」的改动按高风险处理：扩大检查半径，找出调用链、契约、配置与测试盲区，降低「改一行坏一片」的成本。

## 何时启用

- 用户提到：蝴蝶效应、影响面、全量检查、连带风险等。
- 刚完成：小改、重命名、默认值/分支微调、类型变更、配置调整。
- PR 或合并前自检（可与其他 review 技能配合）。

## 省 Token：先调工具再读长文

**不要**在回复里全文粘贴清单或报告模板。按需在本技能目录执行：

| 需求 | 命令（在技能根目录） |
|------|----------------------|
| 报告骨架 | `bash scripts/butterfly-audit-tools.sh template` |
| 清单：仅前端 | `bash scripts/butterfly-audit-tools.sh checklist fe` |
| 清单：仅后端 | `bash scripts/butterfly-audit-tools.sh checklist be` |
| 清单：横切（API/安全/配置） | `bash scripts/butterfly-audit-tools.sh checklist shared` |
| 清单：全部 | `bash scripts/butterfly-audit-tools.sh checklist all` |
| ripgrep 提示 | `bash scripts/butterfly-audit-tools.sh rg-hints <符号或关键词>` |
| 变更文件列表（git） | 见下表「Git 变更锚定」 |

将命令输出读入上下文后再做分析；**SKILL.md 保持短读，细节见 [reference.md](reference.md)**。

### Git 变更锚定（在目标仓库根执行，或追加 `WORKDIR`）

脚本位于技能包内；将 `<技能目录>` 替换为安装本 skill 的路径，例如 `~/.cursor/skills/code-change-butterfly-audit`。

| 场景 | 命令 |
|------|------|
| 工作区未暂存改动 | `bash <技能目录>/scripts/butterfly-audit-tools.sh changed-files unstaged` |
| 已暂存（index） | `bash <技能目录>/scripts/butterfly-audit-tools.sh changed-files staged` |
| 未提交整体 vs `HEAD` | `bash <技能目录>/scripts/butterfly-audit-tools.sh changed-files local` |
| 当前分支 vs 基线（如 `main`） | `bash <技能目录>/scripts/butterfly-audit-tools.sh changed-files vs main` |
| 指定仓库目录 | 末尾加路径，如 `... changed-files local /path/to/repo` |
| 改动体量摘要 | 将 `changed-files` 换成 `diff-stat`（其余参数相同） |

非 git 目录会报错；无变更时 stdout 为空属正常。

## 执行原则

1. **先定边界再扩圈**：从改动点列出直接依赖/被依赖，再扩到二级（barrel、共享 util、store、路由、常量）。
2. **契约优先**：接口字段、枚举、错误码、环境变量、构建开关、路由 path。
3. **证据导向**：风险附「搜索命中 / 路径 / 场景」，避免空泛。
4. **服从项目规则**：与仓库既有约定（仅前端、mock、接口规范等）一致。

## 工作流（顺序）

1. **变更锚定**：用 `changed-files` / `diff-stat` 列出涉及文件，再归纳符号；性质（行为 / 样式 / 类型 / 配置）。
2. **爆炸半径**：向上谁调用；向下依赖什么；横向 barrel/重复逻辑。
3. **数据与边界**：API、表单、存储 key、权限与菜单联动（按栈选用清单）。
4. **构建与运行**：脚本、打包配置、`.env*`、feature flag。
5. **质量闸门**：应运行的 lint/类型/单测/E2E；若不能跑，列出最短手动回归路径。
6. **输出**：用 `template` 子命令生成的结构填写；含已确认安全项、待验证项、残留假设。

## 栈别选择

- **以前端为主**：`checklist fe` + 必要时 `shared`。
- **以后端为主**：`checklist be` + 必要时 `shared`。
- **全栈或契约变更**：`fe` + `be` + `shared`（可分次执行以免一次输出过长）。

## 更多材料

- 原则扩展与注意事项：[reference.md](reference.md)
- 报告语气与粒度示例：[examples.md](examples.md)
