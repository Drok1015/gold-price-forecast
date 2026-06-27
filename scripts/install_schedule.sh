#!/bin/bash
# 安装 macOS 每日 9:00 定时任务（launchd）
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PLIST_SRC="$ROOT/launchd/com.drok.gold-price-report.plist"
PLIST_DST="$HOME/Library/LaunchAgents/com.drok.gold-price-report.plist"
LABEL="com.drok.gold-price-report"

mkdir -p "$ROOT/scripts/logs"
chmod +x "$ROOT/scripts/run_daily_gold_report.sh"
chmod +x "$ROOT/scripts/run_daily_gold_report.py"

if [[ ! -f "$ROOT/.env" ]]; then
  cp "$ROOT/.env.example" "$ROOT/.env"
  echo "已创建 .env，请编辑并填入 CURSOR_API_KEY"
fi

if [[ ! -d "$ROOT/.venv" ]]; then
  echo "创建 Python 虚拟环境..."
  python3 -m venv "$ROOT/.venv"
  "$ROOT/.venv/bin/pip" install -q --upgrade pip cursor-sdk
else
  "$ROOT/.venv/bin/pip" install -q cursor-sdk
fi

launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null || true
cp "$PLIST_SRC" "$PLIST_DST"
launchctl bootstrap "gui/$(id -u)" "$PLIST_DST"

echo ""
echo "✓ 定时任务已安装：每天 9:00 运行"
echo "  工作区: $ROOT"
echo "  日志:   $ROOT/scripts/logs/"
echo ""
echo "手动测试: bash $ROOT/scripts/run_daily_gold_report.sh"
echo "卸载:     launchctl bootout gui/$(id -u)/$LABEL && rm $PLIST_DST"
