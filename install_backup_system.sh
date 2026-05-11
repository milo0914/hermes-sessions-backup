#!/bin/bash
# Hermes Agent 自動備份系統安裝腳本
# 使用方式：bash /data/.hermes/bin/install_backup_system.sh

set -e

echo "=== Hermes Agent 自動備份系統安裝 ==="
echo ""

# 檢查權限
if [ "$EUID" -eq 0 ]; then 
    echo "警告：不建議使用 root 用戶運行此腳本"
fi

SCRIPT_DIR="/data/.hermes/bin"
DATA_DIR="/data/.hermes"

# 1. 設置執行權限
echo "[1/5] 設置腳本執行權限..."
chmod +x "$SCRIPT_DIR/backup_sessions.py"
chmod +x "$SCRIPT_DIR/startup_backup.sh"
echo "✓ 完成"

# 2. 創建 .env 配置示例
echo ""
echo "[2/5] 創建環境變量配置示例..."
ENV_EXAMPLE="$DATA_DIR/.env.backup.example"
cat > "$ENV_EXAMPLE" << 'EOF'
# HuggingFace 推送配置（可選）
# 如果需要將備份推送到 HuggingFace，請設置以下變量

# HuggingFace Token（必需）
# HF_TOKEN=your_huggingface_token_here

# 倉庫配置
HF_REPO=milo0914/hermes-sessions-backup
HF_BRANCH=main

# 頻率限制
HF_MAX_COMMITS_PER_HOUR=5        # 每小時最多提交次數
HF_MIN_INTERVAL_SECONDS=600      # 提交間隔（秒）
HF_MAX_COMMITS_PER_DAY=20        # 每日最多提交次數

# 注意：
# 1. HuggingFace 有 API 限制，請根據需要調整
# 2. 如果只在本機備份，可以不設置 HF_TOKEN
# 3. 建議使用專用的 service account，而非個人賬戶
EOF

echo "✓ 配置示例已創建：$ENV_EXAMPLE"
echo "  如需啟用 HuggingFace 推送，請複製並修改為 $DATA_DIR/.env"

# 3. 測試備份腳本
echo ""
echo "[3/5] 測試備份腳本..."
python3 "$SCRIPT_DIR/backup_sessions.py" || {
    echo "⚠ 備份測試失敗，但已記錄錯誤"
}

# 4. 查看 Cron 任務
echo ""
echo "[4/5] 檢查 Cron 任務狀態..."
hermes cron list | grep -q "session-backup" && {
    echo "✓ Cron 任務已存在"
} || {
    echo "⚠ Cron 任務不存在，請手動創建"
}

# 5. 提供使用說明
echo ""
echo "[5/5] 使用說明"
echo ""
echo "=== 安裝完成 ==="
echo ""
echo "已安裝組件："
echo "  - 備份腳本：$SCRIPT_DIR/backup_sessions.py"
echo "  - 啟動備份：$SCRIPT_DIR/startup_backup.sh"
echo "  - Cron 任務：每 6 小時執行一次"
echo ""
echo "使用說明："
echo "  1. 手動執行備份："
echo "     python3 $SCRIPT_DIR/backup_sessions.py"
echo ""
echo "  2. 查看備份狀態："
echo "     cat $DATA_DIR/backup_state.json"
echo ""
echo "  3. 查看已備份的會話："
echo "     ls -lh $DATA_DIR/sessions/"
echo ""
echo "  4. 查看 Cron 任務："
echo "     hermes cron list"
echo ""
echo "  5. 如需 HuggingFace 推送："
echo "     - 複製 $ENV_EXAMPLE 到 $DATA_DIR/.env"
echo "     - 設置 HF_TOKEN 環境變量"
echo ""
echo "  6. 系統啟動時自動備份："
echo "     將以下命令添加到啟動項："
echo "     $SCRIPT_DIR/startup_backup.sh"
echo ""
echo "注意事項："
echo "  - HuggingFace 有提交頻率限制（每小時 5 次）"
echo "  - 建議只在本機備份，必要時手動推送到 HF"
echo "  - 定期檢查備份文件完整性"
echo ""
echo "=== 安裝完成 ==="
