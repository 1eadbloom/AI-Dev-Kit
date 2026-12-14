#!/usr/bin/env bash
# 用法: init.sh <專案目錄> [--vendor]
#   建立 docs/ai/ 狀態檔骨架（已存在的檔案不覆蓋），並在 CLAUDE.md 加入 import 區塊。
#   --vendor：另把 ai-* skills 複製進 <專案>/.claude/skills/，讓雲端版 Claude Code 也能用。
set -euo pipefail
PROJ="${1:?需要專案目錄}"; VENDOR="${2:-}"
HERE="$(cd "$(dirname "$0")" && pwd)"
TPL="$HERE/../templates"
SKILLS_SRC="$(cd "$HERE/../.." && pwd)"   # .../skills

mkdir -p "$PROJ/docs/ai"
for f in AI_CONTRACT.md STATE.md TODO.md TODO_ARCHIVE.md DECISIONS.md; do
  if [ -e "$PROJ/docs/ai/$f" ]; then echo "略過（已存在）: docs/ai/$f"
  else cp "$TPL/$f" "$PROJ/docs/ai/$f"; echo "建立: docs/ai/$f"; fi
done

CM="$PROJ/CLAUDE.md"
if [ -e "$CM" ] && grep -q 'ai-handoff:start' "$CM"; then
  echo "略過（已有 import 區塊）: CLAUDE.md"
else
  [ -e "$CM" ] && printf '\n' >> "$CM"
  cat >> "$CM" <<'BLOCK'
<!-- ai-handoff:start（由 ai-dev-kit 管理；專案專屬規則請寫在此區塊之外） -->
## AI 協作規範
@docs/ai/AI_CONTRACT.md

## 目前專案狀態（自動載入，≤60 行）
@docs/ai/STATE.md

待辦見 `docs/ai/TODO.md`，已完成歷史見 `docs/ai/TODO_ARCHIVE.md`，決策與踩坑見 `docs/ai/DECISIONS.md`（都是需要時才讀）。
<!-- ai-handoff:end -->
BLOCK
  echo "更新: CLAUDE.md（加入 import 區塊）"
fi

if [ "$VENDOR" = "--vendor" ]; then
  mkdir -p "$PROJ/.claude/skills"
  DEST="$(cd "$PROJ/.claude/skills" && pwd)"
  [ "$DEST" = "$SKILLS_SRC" ] && { echo "略過 vendor：skills 已在此專案內"; exit 0; }
  for s in "$SKILLS_SRC"/ai-*; do
    rm -rf "$PROJ/.claude/skills/$(basename "$s")"
    cp -R "$s" "$PROJ/.claude/skills/"
    echo "vendor: .claude/skills/$(basename "$s")"
  done
fi
