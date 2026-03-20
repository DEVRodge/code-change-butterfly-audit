#!/usr/bin/env bash
# 按需输出审计模板或分栈检查清单，避免将大段 Markdown 常驻注入上下文。
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

usage() {
  cat <<'EOF'
用法: butterfly-audit-tools.sh <command> [args]

  template              输出审计报告 Markdown 模板（stdout）
  checklist <scope>     输出检查清单；scope: fe | be | shared | all
  rg-hints <symbol>     输出建议的 ripgrep 命令（占位符 SYMBOL 会替换为参数）

  changed-files <mode> [WORKDIR]
                        列出变更文件（每行一个路径，相对仓库根）。需在 git 仓库内或指定 WORKDIR。
                        mode: unstaged | staged | local | vs <ref>
                        - unstaged : 工作区相对索引
                        - staged   : 索引相对 HEAD
                        - local    : 未提交整体相对 HEAD（≈ staged+unstaged）
                        - vs <ref> : 当前分支相对 ref 的提交差集（git diff ref...HEAD）

  diff-stat <mode> [WORKDIR]
                        同上 mode，输出 git --stat 摘要（便于快速扫改动体量）

WORKDIR 默认为当前目录；审计目标项目时请传仓库根路径或先 cd 到该仓库。

示例:
  bash scripts/butterfly-audit-tools.sh template > /tmp/audit.md
  bash scripts/butterfly-audit-tools.sh checklist fe
  bash scripts/butterfly-audit-tools.sh rg-hints fetchUserProfile
  bash scripts/butterfly-audit-tools.sh changed-files local /path/to/repo
  bash scripts/butterfly-audit-tools.sh changed-files vs main
  bash scripts/butterfly-audit-tools.sh diff-stat vs origin/main .
EOF
}

require_git_repo() {
  local workdir="${1:-.}"
  if ! git -C "$workdir" rev-parse --git-dir >/dev/null 2>&1; then
    echo "错误: 不是 git 仓库或路径无效: $workdir" >&2
    exit 1
  fi
}

emit_template() {
  cat "$ROOT/templates/audit-report.md"
}

emit_checklist() {
  local scope="${1:-all}"
  case "$scope" in
    shared) cat "$ROOT/checklists/shared.md" ;;
    fe)     cat "$ROOT/checklists/frontend.md" ;;
    be)     cat "$ROOT/checklists/backend.md" ;;
    all)
      cat "$ROOT/checklists/shared.md"
      echo ""
      echo "---"
      echo ""
      cat "$ROOT/checklists/frontend.md"
      echo ""
      echo "---"
      echo ""
      cat "$ROOT/checklists/backend.md"
      ;;
    *)
      echo "未知 scope: $scope（应为 fe|be|shared|all）" >&2
      usage
      exit 1
      ;;
  esac
}

emit_rg_hints() {
  local sym="${1:-SYMBOL}"
  cat <<EOF
# 建议在仓库根目录执行（按需删改路径/glob）

# 符号引用（TS/JS）
rg -n --glob '!*node_modules*' '$sym'

# 从当前改动文件向上：谁 import 了该文件（将 PATH 换成实际路径）
# rg -n "from ['\\\"].*PATH" --glob '!*node_modules*'

# Python
rg -n '$sym' --glob '*.py' --glob '!**/.venv/**'

# Go
rg -n '$sym' --glob '*.go'

# 路由 / API path 字符串
rg -n '$sym' --glob '*.{ts,tsx,js,jsx,vue,go,py,java,kt}'

# 环境变量键（将 KEY 换成实际名）
# rg -n 'KEY' --glob '*.{env*,ts,js,yml,yaml,json,toml}'
EOF
}

cmd="${1:-}"
case "$cmd" in
  template)  emit_template ;;
  checklist) emit_checklist "${2:-all}" ;;
  rg-hints)  emit_rg_hints "${2:-SYMBOL}" ;;
  changed-files)
    sub="${2:-}"
    case "$sub" in
      vs)
        ref="${3:-}"
        wd="${4:-.}"
        if [[ -z "$ref" ]]; then
          echo "用法: changed-files vs <ref> [WORKDIR]" >&2
          exit 1
        fi
        require_git_repo "$wd"
        git -C "$wd" diff --name-only "$ref"...HEAD
        ;;
      unstaged|staged|local)
        wd="${3:-.}"
        require_git_repo "$wd"
        case "$sub" in
          unstaged) git -C "$wd" diff --name-only ;;
          staged)   git -C "$wd" diff --cached --name-only ;;
          local)    git -C "$wd" diff --name-only HEAD ;;
        esac
        ;;
      *)
        echo "changed-files: 需要 unstaged | staged | local | vs <ref> [WORKDIR]" >&2
        usage
        exit 1
        ;;
    esac
    ;;
  diff-stat)
    sub="${2:-}"
    case "$sub" in
      vs)
        ref="${3:-}"
        wd="${4:-.}"
        if [[ -z "$ref" ]]; then
          echo "用法: diff-stat vs <ref> [WORKDIR]" >&2
          exit 1
        fi
        require_git_repo "$wd"
        git -C "$wd" diff --stat "$ref"...HEAD
        ;;
      unstaged|staged|local)
        wd="${3:-.}"
        require_git_repo "$wd"
        case "$sub" in
          unstaged) git -C "$wd" diff --stat ;;
          staged)   git -C "$wd" diff --cached --stat ;;
          local)    git -C "$wd" diff --stat HEAD ;;
        esac
        ;;
      *)
        echo "diff-stat: 需要 unstaged | staged | local | vs <ref> [WORKDIR]" >&2
        usage
        exit 1
        ;;
    esac
    ;;
  -h|--help|help|'') usage ;;
  *)
    echo "未知命令: $cmd" >&2
    usage
    exit 1
    ;;
esac
