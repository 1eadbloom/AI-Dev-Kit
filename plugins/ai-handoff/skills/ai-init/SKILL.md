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

2. 若 `docs/ai/STATE.md` 是剛建立的空骨架，填入初值：
   - **若本對話已經進行過工作**（中途導入）：先從目前對話中萃取——
     - 已完成的事 → `TODO_ARCHIVE.md`（`[x]` + 今天日期）與 STATE「最近完成」
     - 尚未完成／提過要做的事 → `TODO.md` 原子任務，盡量附 `目標：` 與 `檔案：`
     - 做過的方案取捨、踩過的坑 → `DECISIONS.md` 各一條
     - 目前進行到哪、卡在哪 → STATE「目前位置」「卡點」
     只萃取結論，不要複製對話過程。
   - 再用**最少的讀取**補足：`git log --oneline -10`、README 前 40 行、頂層目錄結構。不要掃整個 repo。
   - 已經關閉的舊對話無法讀取；在第 3 步提醒使用者可口頭補充。
   - STATE 總長 ≤ 60 行。

3. 回覆用三段式摘要（見 docs/ai/AI_CONTRACT.md），並在「你現在只需要決定／看什麼」提醒：
   - 檢查 STATE.md 初值是否正確；
   - 是否要 commit `docs/ai/`、`CLAUDE.md`（及 `.claude/skills/`，若 vendor）。
