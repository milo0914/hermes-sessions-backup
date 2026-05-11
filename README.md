# Hermes Agent 智能備份系統

Hermes Agent 會話數據的自動備份解決方案，支持增量備份、HuggingFace 推送和本地 JSON 存儲。

## 功能特性

- ✅ **增量備份**：只備份變更的會話，使用 MD5 哈希比對
- ✅ **自動調度**：通過 cron 每 6 小時自動執行
- ✅ **啟動備份**：系統啟動時自動執行
- ✅ **HuggingFace 集成**：支持推送到 HuggingFace Hub（可選）
- ✅ **頻率限制保護**：內置 HuggingFace API 限制（每小時 5 次提交）
- ✅ **鎖定機制**：防止並發執行導致數據損壞
- ✅ **狀態追蹤**：記錄備份歷史和會話哈希值

## 安裝組件

```
/data/.hermes/bin/
├── backup_sessions.py          # 核心備份腳本
├── startup_backup.sh           # 啟動備份腳本
├── install_backup_system.sh    # 安裝脚本
└── setup_backup_cron.py        # Cron 設置脚本

/data/.hermes/
├── backup_state.json           # 備份狀態記錄
├── sessions/                   # JSON 會話備份目錄
└── .env.backup.example         # 環境變量示例
```

## 快速開始

### 1. 安裝備份系統

```bash
# 執行安裝脚本
bash /data/.hermes/bin/install_backup_system.sh
```

### 2. 手動執行備份

```bash
python3 /data/.hermes/bin/backup_sessions.py
```

### 3. 查看備份狀態

```bash
cat /data/.hermes/backup_state.json
ls -lh /data/.hermes/sessions/
```

### 4. 設置系統啟動自動執行

```bash
echo "/data/.hermes/bin/startup_backup.sh" >> ~/.bashrc
```

### 5. 配置 HuggingFace 推送（可選）

```bash
# 複製配置示例
cp /data/.hermes/.env.backup.example /data/.hermes/.env

# 編輯 .env，設置 HF_TOKEN
# HF_TOKEN=your_huggingface_token_here
```

## 環境變量

| 變量名 | 說明 | 預設值 |
|--------|------|--------|
| `HF_REPO` | HuggingFace 倉庫名稱 | `milo0914/hermes-sessions-backup` |
| `HF_BRANCH` | HuggingFace 分支 | `main` |
| `HF_TOKEN` | HuggingFace API Token | （必需，用於推送） |
| `HF_MAX_COMMITS_PER_HOUR` | 每小時最大提交次數 | `5` |
| `HF_MIN_INTERVAL_SECONDS` | 提交最小間隔（秒） | `600` |

## Cron 調度

預設每 6 小時執行一次（`0 */6 * * *`）：
- 00:00
- 06:00
- 12:00
- 18:00

### 查看 Cron 任務

```bash
hermes cron list
```

### 修改 Cron 時間表

```bash
hermes cron update <job_id> --schedule "0 */6 * * *"
```

## 使用場景

### 場景 1：本地備份（推薦）

僅將會話備份到本地 JSON 文件，適合：
- 單機部署
- 不需要遠程備份
- 快速恢復

### 場景 2：HuggingFace 遠程備份

將備份推送到 HuggingFace Hub，適合：
- 需要遠程備份
- 多機器共享會話數據
- 災難恢復

### 場景 3：混合模式

同時進行本地和遠程備份，提供最強數據保護。

## 文件結構

```
/data/.hermes/
├── bin/
│   ├── backup_sessions.py       # 主備份腳本
│   ├── startup_backup.sh        # 啟動備份
│   ├── install_backup_system.sh # 安裝脚本
│   └── setup_backup_cron.py     # Cron 設置
├── backup_state.json            # 備份狀態
├── sessions/                    # JSON 會話備份
│   ├── session_eph_*.json
│   └── ...
├── state.db                     # SQLite 數據庫
└── .env.backup.example          # 環境變量示例
```

## 備份流程

1. **讀取 SQLite**：從 `state.db` 讀取所有會話
2. **計算哈希**：為每個會話計算 MD5 哈希
3. **比對變更**：與 `backup_state.json` 中的哈希比對
4. **增量更新**：只更新變更的會話到 JSON
5. **鎖定保護**：使用 `fcntl` 防止並發
6. **可選推送**：如果配置了 HF_TOKEN，推送到 HuggingFace
7. **更新狀態**：更新 `backup_state.json`

## 頻率限制說明

HuggingFace 限制：
- 每小時最多 5 次提交
- 每次提交間隔至少 10 分鐘
- 每天最多 20 次提交（建議）

備份腳本自動遵守這些限制，如果超出限制會跳過推送並在日誌中記錄。

## 故障排除

### 鎖定文件未清除

如果備份中斷，可能需要手動刪除鎖定文件：

```bash
rm /data/.hermes/bin/.backup.lock
```

### HuggingFace 推送失敗

1. 檢查 `HF_TOKEN` 是否正確設置
2. 確認倉庫是否存在且有寫入權限
3. 檢查頻率限制是否超出

### 會話未備份

1. 檢查 `backup_state.json` 中的哈希值
2. 確認會話在 SQLite 中存在
3. 查看日誌文件了解詳細信息

## 監控與維護

### 檢查備份狀態

```bash
cat /data/.hermes/backup_state.json | python3 -m json.tool
```

### 查看備份文件大小

```bash
du -sh /data/.hermes/sessions/
```

### 清理舊備份（可選）

```bash
# 刪除超過 30 天的備份
find /data/.hermes/sessions/ -name "*.json" -mtime +30 -delete
```

## 安全建議

1. **保護 HF_TOKEN**：不要將 token 提交到 Git
2. **定期檢查**：定期檢查備份文件完整性
3. **異地備份**：重要數據建議異地備份
4. **權限控制**：確保備份文件權限正確（600）

## 貢獻

歡迎提交 Issue 和 Pull Request！

## 許可證

MIT License

## 相關鏈接

- [Hermes Agent 文檔](https://hermes-agent.nousresearch.com/docs)
- [HuggingFace Hub](https://huggingface.co/docs/hub)
- [Cron 表達式語法](https://crontab.guru/)
