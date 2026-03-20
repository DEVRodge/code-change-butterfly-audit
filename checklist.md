# 蝴蝶效应审计 — 检查清单（兼容说明）

完整清单已按 **前端 / 后端 / 横切** 拆分，并可通过脚本按需输出以节省上下文长度。

## 推荐用法

```bash
bash scripts/butterfly-audit-tools.sh checklist fe
bash scripts/butterfly-audit-tools.sh checklist be
bash scripts/butterfly-audit-tools.sh checklist shared
bash scripts/butterfly-audit-tools.sh checklist all
```

## 文档索引

- 流程与原则：[SKILL.md](SKILL.md)
- 补充说明：[reference.md](reference.md)
- 源文件位置：`scripts/checklists/frontend.md`、`backend.md`、`shared.md`
