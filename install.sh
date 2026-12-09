#!/usr/bin/env bash
# ai-dev-kit 安裝腳本（不想用 plugin 機制時的替代方案）
#   ./install.sh user              把 ai-* skills 複製到 ~/.claude/skills/（本機所有專案可用）
#   ./install.sh project <目錄>    在專案建立 docs/ai/ 狀態檔 + CLAUDE.md import，並把 skills vendor 進專案（雲端版可用）
#   ./install.sh state <目錄>      只建立 docs/ai/ 狀態檔 + CLAUDE.md import（本機已裝 plugin 時用）
set -euo pipefail
KIT="$(cd "$(dirname "$0")" && pwd)"
SKILLS="$KIT/plugins/ai-handoff/skills"
INIT="$SKILLS/ai-init/scripts/init.sh"

case "${1:-}" in
  user)
    mkdir -p "$HOME/.claude/skills"
    for s in "$SKILLS"/ai-*; do
      rm -rf "$HOME/.claude/skills/$(basename "$s")"
      cp -R "$s" "$HOME/.claude/skills/"
      echo "安裝: ~/.claude/skills/$(basename "$s")"
    done ;;
  project) bash "$INIT" "${2:?需要專案目錄}" --vendor ;;
  state)   bash "$INIT" "${2:?需要專案目錄}" ;;
  *) sed -n '2,6p' "$0"; exit 1 ;;
esac
