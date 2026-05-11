#!/bin/bash
# Hermes Agent 啟動時自動備份腳本
# 在 hermes gateway 啟動前執行

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_SCRIPT="$SCRIPT_DIR/backup_sessions.py"

echo "=== 啟動前備份檢查 ==="

# 檢查 Python
if ! command -v python3 &> /dev/null; then
    echo "錯誤：找不到 python3"
    exit 1
fi

# 檢查備份腳本
if [ ! -f "$BACKUP_SCRIPT" ]; then
    echo "警告：備份腳本不存在，跳過備份"
    exit 0
fi

# 執行備份（帶超時）
echo "執行會話備份..."
timeout 300 python3 "$BACKUP_SCRIPT" || {
    echo "警告：備份執行失敗或超時"
    # 不中斷啟動流程
}

echo "=== 備份檢查完成 ==="
