# code-change-butterfly-audit

面向 **前端、后端或全栈** 仓库的 Agent Skill：在代码变更后做「蝴蝶效应」式影响面审计（爆炸半径、契约、配置、测试与运行时路径）。

## 标准 Skill 目录结构

```text
code-change-butterfly-audit/
├── README.md                 # 本文件：安装与用法说明
├── SKILL.md                  # 技能入口（元数据 + 精简流程 + 工具命令表）
├── reference.md              # 补充原则与裁剪说明（按需阅读）
├── examples.md               # 报告语气与粒度示例
├── checklist.md              # 兼容入口：指向脚本与 reference
└── scripts/
    ├── butterfly-audit-tools.sh   # 统一 CLI：template / checklist / rg-hints / changed-files / diff-stat
    ├── templates/
    │   └── audit-report.md        # 审计报告 Markdown 骨架
    └── checklists/
        ├── shared.md              # 横切（API、安全、配置、通用雷区）
        ├── frontend.md            # 前端专项
        └── backend.md             # 后端专项
```

## 安装到 Cursor

将本目录复制到：

- **个人技能**（所有项目可用）：`~/.cursor/skills/code-change-butterfly-audit/`
- **项目技能**（仅当前仓库）：`<repo>/.cursor/skills/code-change-butterfly-audit/`

保持上述结构不变，确保 `SKILL.md` 位于技能目录根目录。

## 为何带 `scripts/`：节省 Token

大段清单和报告模板默认放在文件中，由 Agent **在需要时执行 shell 将内容输出到上下文**，而不是把全文写进 `SKILL.md`。这样主技能文件保持短小，利于发现与注入。

## 工具脚本用法

在技能根目录执行：

```bash
bash scripts/butterfly-audit-tools.sh template
bash scripts/butterfly-audit-tools.sh checklist fe      # 仅前端
bash scripts/butterfly-audit-tools.sh checklist be      # 仅后端
bash scripts/butterfly-audit-tools.sh checklist shared  # 横切
bash scripts/butterfly-audit-tools.sh checklist all     # 全部拼接
bash scripts/butterfly-audit-tools.sh rg-hints MySymbol # 建议的 ripgrep 命令

# Git：变更文件列表与 --stat（在目标仓库根执行，或末尾指定仓库路径）
bash scripts/butterfly-audit-tools.sh changed-files local
bash scripts/butterfly-audit-tools.sh changed-files vs main
bash scripts/butterfly-audit-tools.sh diff-stat vs origin/main .
```

`chmod +x scripts/butterfly-audit-tools.sh` 后可改为 `./scripts/butterfly-audit-tools.sh ...`。

## 维护说明

- 调整清单内容：编辑 `scripts/checklists/*.md`。
- 调整报告章节：编辑 `scripts/templates/audit-report.md`。
- 新增子命令：扩展 `scripts/butterfly-audit-tools.sh` 并在 `SKILL.md` 命令表中登记。

## 许可

随所在仓库或使用者环境而定；未单独声明时以使用方项目为准。
