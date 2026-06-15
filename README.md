# Slide Hub

我的簡報中心。每份簡報都是一個靜態 HTML deck（用 [html-ppt](https://github.com/lewislulu/html-ppt-skill) 製作），
集中放在這裡，推到 GitHub 後由 **Vercel 自動部署**。

- **首頁** `index.html` — 點進去看最新一份，往下看過往作品，每張卡片可刪除。
- **資料來源** `manifest.json` — 所有簡報的清單。
- **共用資源** `assets/` — 主題、動畫、字型，所有 deck 共用。

## 日常操作

```bash
# 新增（deck 用 html-ppt 做好後）
bash scripts/add-slide.sh <deck資料夾> "標題" "描述" [YYYY-MM-DD]

# 刪除
bash scripts/remove-slide.sh <deck-id>

# 發佈到線上（在 Mac 上執行）
bash scripts/publish.sh "提交訊息"
```

詳細流程見 [`CLAUDE.md`](./CLAUDE.md)。

## 本機預覽

```bash
cd slide-hub
python3 -m http.server
# 開 http://localhost:8000
```
