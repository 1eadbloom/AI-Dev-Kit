---
name: ai-init
description: 在目前專案導入 AI 協作工作流：建立 docs/ai/ 的 STATE.md、TODO.md、DECISIONS.md、AI_CONTRACT.md 骨架，並在 CLAUDE.md 加入載入契約與狀態的 import 區塊。當使用者說「導入/初始化 AI 工作流」「建立 STATE/TODO/DECISIONS」「ai-init」時使用。
---

# ai-init：導入 AI 協作工作流

1. 執行本 skill 目錄下的腳本（目錄即載入時顯示的 Base directory）：
   ```bash
   bash <本skill目錄>/scripts/init.sh "$PWD"
   ```
   - 若使用者提到「雲端版」「cloud」「要讓 claude.ai/code 也能用」，加上 `--vendor`，把 skills 一併複製進專案的 `.claude/skills/`。
   - 腳本不會覆蓋已存在的檔案；CLAUDE.md 只追加一次 import 區塊。

2. 若 `docs/ai/STATE.md` 是剛建立的空骨架，用**最少的讀取**填入初值：
   - 只看 `git log --oneline -10`、README 前 40 行、頂層目錄結構。不要掃整個 repo。
   - 填「目前位置」「最近完成」「下一步最小行動」，總長 ≤ 60 行。
   - 若使用者有提到現有待辦，拆成原子任務寫進 `TODO.md`。

3. 回覆用三段式摘要（見 docs/ai/AI_CONTRACT.md），並在「你現在只需要決定／看什麼」提醒：
   - 檢查 STATE.md 初值是否正確；
   - 是否要 commit `docs/ai/`、`CLAUDE.md`（及 `.claude/skills/`，若 vendor）。
