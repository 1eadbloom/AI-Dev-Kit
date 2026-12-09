---
name: ai-start
description: 開工流程：依 docs/ai/STATE.md 與 TODO.md 挑 1～2 個最小原子任務，只載入相關的 1～3 個檔案後開始實作。當使用者說「開工」「繼續」「接著做」「下一個任務」「ai-start」或在新對話開頭要求接續進度時使用。
---

# ai-start：開工

目標：用最少 context 接上進度。**不要**回顧舊對話、不要掃整個 repo。

1. `docs/ai/STATE.md` 已透過 CLAUDE.md 載入；若沒有，讀它。若 `docs/ai/` 不存在，建議先執行 ai-init 並停止。
2. 讀 `docs/ai/TODO.md`。任務選擇：
   - 使用者有指定 → 用指定的；
   - 否則 → 取 STATE「下一步最小行動」對應的項目，最多 2 項。
   - 任務太大（預估需改 >3 個檔案或 >1 個關注點）→ 先拆成原子任務寫回 TODO.md，只做第一個。
3. 用 grep/glob 定位相關檔案，只讀 1～3 個。需要時查 `docs/ai/DECISIONS.md` 中相關條目（grep 關鍵字，不要整份讀）。
4. 開始前只回覆 ≤5 行：
   ```
   本回合任務：…
   會動的檔案：…
   完成標準：…（怎樣算做完、用什麼驗證）
   ```
   然後直接實作；若任務屬「修 Bug」，改用 ai-bugfix 的流程。
5. 完成後依 AI_CONTRACT 給三段式摘要，並提示可執行 ai-wrap 收尾。
