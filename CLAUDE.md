# Slide Hub — agent 操作指南

這是一個**靜態簡報中心**：每份簡報是一個 HTML deck，放在 `slides/` 下，由 `manifest.json` 登記，
首頁 `index.html` 讀取 manifest 列出「最新」與「過往」作品。推到 GitHub 後 **Vercel 會自動部署**。

> 給 hermes agent：使用者要「新增一份簡報」或「把某份簡報加到 slide-hub」時，照下面流程做即可。

## 新增一份簡報（最常見）

1. **做 deck** — 用 `html-ppt` skill 生成簡報。輸出一個資料夾，裡面有 `index.html`
   （deck 會用 `../assets/...` 之類的相對路徑引用 skill 的 assets — 不用管，下一步會自動修正）。
2. **收進 hub** — 從 repo 根目錄執行：
   ```bash
   bash scripts/add-slide.sh <做好的deck資料夾或html> "簡報標題" "一句話描述" [YYYY-MM-DD]
   ```
   這會：複製 deck 到 `slides/<日期>-<名稱>/`、把 asset 路徑改成 `../../assets/`、
   自動偵測主題、並寫入 `manifest.json`。日期省略則用今天。
3. **發佈** — 在**使用者的 Mac 上**執行（git 憑證在那裡）：
   ```bash
   bash scripts/publish.sh "add: 簡報標題"
   ```
   約 30 秒後 Vercel 自動更新線上版。

## 刪除一份簡報

```bash
bash scripts/remove-slide.sh <deck-id>      # 例如 2026-06-15-welcome-to-slide-hub
bash scripts/publish.sh "remove: <deck-id>"
```
deck-id = `slides/` 底下的資料夾名稱（也是 manifest 裡的 `id`）。首頁每張卡片的 🗑 會幫你把完整指令複製到剪貼簿。

## 結構

```
slide-hub/
├── index.html          # 首頁：讀 manifest.json，顯示最新 + 過往，含刪除鈕
├── manifest.json       # 作品清單（唯一的事實來源）
├── assets/             # 主題/動畫/字型（所有 deck 共用，已內含在 repo）
├── slides/
│   └── <YYYY-MM-DD-名稱>/index.html   # 每份簡報一個資料夾
└── scripts/            # add-slide / remove-slide / publish / manifest-edit
```

## manifest.json 的 deck 欄位

```json
{ "id": "2026-06-15-welcome-to-slide-hub",
  "title": "標題", "date": "2026-06-15",
  "description": "一句話描述",
  "path": "slides/2026-06-15-welcome-to-slide-hub/index.html",
  "theme": "aurora" }
```
首頁依 `date` 由新到舊排序，第一筆為「最新」。

## 重要提醒

- **發佈一定在 Mac 上做。** 沙箱環境連不到 GitHub、也沒有憑證；`publish.sh` 需要 Mac 的 git 憑證。
- **assets 已內含在 repo**（vendored）。deck 一律引用 `../../assets/...`，`add-slide.sh` 會自動修正路徑。
- **不要手改 `slides/` 內 deck 的 asset 路徑**；交給 `add-slide.sh`。
- 想用本機預覽首頁：`cd slide-hub && python3 -m http.server`，開 `http://localhost:8000`
  （直接雙擊開檔會因瀏覽器限制讀不到 manifest.json）。
