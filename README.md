# ai-dev-kit — 跨專案 AI 協作工作流

把以下三件事做成可匯入任何專案的 Claude Code plugin／skills：
- **記憶外置化**：進度存在 repo 的 `docs/ai/STATE.md`、`TODO.md`、`DECISIONS.md`，不靠對話歷史
- **輸出契約化**：每次回覆固定是三段式人類交接摘要（`docs/ai/AI_CONTRACT.md`）
- **小顆粒、勤開新對話**：每回合只做 1～2 個原子任務，做完存檔就關掉對話

## 內容

| Skill | 何時用 | 觸發 |
|---|---|---|
| `ai-init` | 專案第一次導入 | 「導入 AI 工作流」 |
| `ai-start` | 開新對話接續進度 | 「開工」「繼續」 |
| `ai-wrap` | 子任務完成，準備關對話 | 「收工」「交接」 |
| `ai-explain` | 看不懂改動 | 「白話解釋」 |
| `ai-bugfix` | 修 bug（和主開發線分開） | 貼錯誤訊息、「修 bug」 |

以 plugin 安裝時，指令會帶命名空間，例如 `/ai-handoff:ai-start`；直接說「開工」也會自動觸發。

導入後，專案裡會有：
```
CLAUDE.md                 ← 加一段 import 區塊（契約 + STATE 每次自動載入）
docs/ai/AI_CONTRACT.md    ← 輸出格式契約，所有專案共用同一份規範
docs/ai/STATE.md          ← ≤60 行快照
docs/ai/TODO.md           ← 只放進行中的待辦，每項附「目標」與「檔案」
docs/ai/TODO_ARCHIVE.md   ← 所有已完成項目，只追加不刪除；不會自動載入
docs/ai/DECISIONS.md
```

### 自動提示相關待辦（plugin 安裝才有）
AI 每次修改檔案後，hook 會比對 `TODO.md` 中各項的 `檔案：` 欄位。若有相符的未完成項目，就提示 AI，同一項在一個對話中只提示一次。
```
- [ ] 修正登入逾時 ｜ 目標：30 分鐘後自動登出 ｜ 檔案：src/auth/, src/api/login.ts
```
改到 `src/auth/` 底下任何檔案，或改到 `src/api/login.ts`，AI 就會收到這一項的提示。

### 工作中途才導入
在對話中途執行 `ai-init`，它會從目前這段對話萃取已完成、待辦、決策與踩坑，寫進對應檔案。已經關閉的舊對話讀不到。

## 本機 Claude Code（推薦用 plugin）

把這個資料夾推到 GitHub（例如 `1eadbloom/AI-Dev-Kit`），之後在任何專案的 Claude Code 裡執行：
```
/plugin marketplace add 1eadbloom/AI-Dev-Kit
/plugin install ai-handoff@ai-dev-kit
```
在還沒推到 GitHub 之前，也可以用本機路徑：`/plugin marketplace add /path/to/ai-dev-kit`。

接著在每個要用的專案裡說「導入 AI 工作流」（即 `ai-init`），或執行：
```bash
/path/to/ai-dev-kit/install.sh state /path/to/project
```
如果要更新規範，改 kit 後執行 `/plugin marketplace update ai-dev-kit`，所有專案就會用到新版 skills。

不想用 plugin 的話，可以執行 `./install.sh user`，把 skills 直接複製到 `~/.claude/skills/`。

## 雲端版（claude.ai/code）

雲端每個 session 都是全新容器，本機 `~/.claude/` 裡的 skills 和 plugins **不會**跟著過去。只有 **commit 進 repo 的東西**才保證存在，所以要把 skills 一起放進專案（vendor）：
```bash
/path/to/ai-dev-kit/install.sh project /path/to/old-project
cd /path/to/old-project && git add CLAUDE.md docs/ai .claude/skills && git commit -m "Add AI handoff workflow" && git push
```
之後在雲端開這個 repo 的 session，`CLAUDE.md`、`STATE.md` 會自動載入，`/ai-start`、`/ai-wrap` 也能直接用。

在雲端要特別注意：**狀態檔必須 push**。容器回收後，沒推送的 `docs/ai/` 更新會消失；`ai-wrap` 在雲端會提醒你這件事。

如果要讓雲端也自動拿到最新版，也可以把 kit 公開，在雲端環境的 setup script 加上：
```bash
git clone --depth 1 https://github.com/1eadbloom/AI-Dev-Kit /tmp/ai-dev-kit && /tmp/ai-dev-kit/install.sh user
```
這樣這個環境裡的每個 session 都會裝好最新版 skills。私有 repo 在 setup script 裡無法 clone。

## 自訂

- 所有專案共用的規則改 `plugins/ai-handoff/skills/ai-init/templates/AI_CONTRACT.md`；已導入的專案要重新複製一次，或直接改專案裡的 `docs/ai/AI_CONTRACT.md`。
- 專案專屬規則寫在專案 `CLAUDE.md` 的 `ai-handoff` 區塊外面，避免和共用規範混在一起。
