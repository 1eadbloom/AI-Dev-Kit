#!/usr/bin/env bash
# PostToolUse：AI 改了某個檔案後，找出 docs/ai/TODO.md 中「檔案：」欄位相符的未完成項目並提示 AI。
# 同一個對話中，同一項只提示一次。只用 bash/grep/sed，Windows Git Bash 也能跑。
IN="$(cat)"
PROJ="${CLAUDE_PROJECT_DIR:-$PWD}"
TODO="$PROJ/docs/ai/TODO.md"
[ -f "$TODO" ] || exit 0

field() { printf '%s' "$IN" | grep -o "\"$1\"[[:space:]]*:[[:space:]]*\"[^\"]*\"" | head -1 | sed 's/.*:[[:space:]]*"//; s/"$//'; }
FILE="$(field file_path | sed 's#\\\\#/#g; s#\\#/#g')"
SID="$(field session_id)"
[ -n "$FILE" ] || exit 0
case "$FILE" in */docs/ai/*|docs/ai/*) exit 0 ;; esac

SEEN="${TMPDIR:-/tmp}/ai-handoff-seen-${SID:-nosession}"
touch "$SEEN" 2>/dev/null || SEEN=/dev/null
HITS=""; N=0
while IFS= read -r line; do
  paths="$(printf '%s' "$line" | sed -nE 's/.*檔案(：|:)[[:space:]]*//p' | sed -E 's/(｜|\|).*//; s/，/,/g')"
  [ -n "$paths" ] || continue
  IFS=',' read -ra arr <<< "$paths"
  for p in "${arr[@]}"; do
    p="$(printf '%s' "$p" | sed 's/^[[:space:]`]*//; s/[[:space:]`]*$//; s#^\./##; s#\\#/#g')"
    [ -n "$p" ] || continue
    case "/$FILE" in
      */"$p"|*/"$p"/*|*/"${p%/}"/*)
        key="$(printf '%s' "$line" | cksum | cut -d' ' -f1)"
        if ! grep -qx "$key" "$SEEN" 2>/dev/null; then
          echo "$key" >> "$SEEN"
          HITS="${HITS}${line}\\n"; N=$((N+1))
        fi
        break ;;
    esac
  done
  [ "$N" -ge 3 ] && break
done < <(grep -E '^[[:space:]]*- \[ \]' "$TODO")

[ "$N" -gt 0 ] || exit 0
MSG="[ai-handoff] 相關待辦（剛修改 ${FILE##*/}）：\\n${HITS}若本次改動已完成其中一項，收工時移到 TODO_ARCHIVE；若只是相關，回覆第三段提一行即可，不要擴大範圍。"
MSG="$(printf '%s' "$MSG" | sed 's/"/\\"/g')"
printf '{"hookSpecificOutput":{"hookEventName":"PostToolUse","additionalContext":"%s"}}\n' "$MSG"
