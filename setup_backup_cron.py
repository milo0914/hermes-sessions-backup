#!/usr/bin/env python3
"""
設置 Hermes 會話備份的 Cron 任務
"""

import subprocess
import sys

def create_cron_job():
    """創建定期備份的 Cron 任務"""
    
    # 每 6 小時執行一次備份（避免觸發 HF 限制）
    schedule = "0 */6 * * *"
    
    # Cron 任務的 prompt
    prompt = """備份 Hermes Agent 會話數據
執行步驟：
1. 讀取 /data/.hermes/state.db 中的所有會話
2. 將每個會話導出為 JSON 文件到 /data/.hermes/sessions/
3. 如果設置了 HF_TOKEN，將變更的會話推送到 HuggingFace
4. 遵守頻率限制：每小時最多 5 次提交，每次間隔至少 10 分鐘

注意：
- 使用鎖定機制避免並發執行
- 只備份變更的會話（增量備份）
- 如果備份已在運行，直接退出
"""
    
    # 使用 hermes cron create 命令
    cmd = [
        'hermes', 'cron', 'create',
        '--schedule', schedule,
        '--name', 'session-backup',
        '--prompt', prompt,
        '--deliver', 'local'  # 不通知用戶，靜默執行
    ]
    
    print(f"創建 Cron 任務：{' '.join(cmd)}")
    
    try:
        result = subprocess.run(cmd, capture_output=True, text=True, timeout=30)
        if result.returncode == 0:
            print(f"成功：{result.stdout}")
            return True
        else:
            print(f"失敗：{result.stderr}")
            return False
    except Exception as e:
        print(f"異常：{e}")
        return False

if __name__ == '__main__':
    success = create_cron_job()
    sys.exit(0 if success else 1)
