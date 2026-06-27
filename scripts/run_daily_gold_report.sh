#!/bin/bash
# 每日金价预测报告入口（供 launchd / cron 调用）
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

# 加载 API Key（若存在）
if [[ -f "$ROOT/.env" ]]; then
  set -a
  # shellcheck disable=SC1091
  source "$ROOT/.env"
  set +a
fi

export RUN_DATE="$(date +%Y-%m-%d)"
export PATH="/usr/local/bin:/opt/homebrew/bin:$HOME/.local/bin:$PATH"

# 优先使用项目内 venv
PYTHON="$ROOT/.venv/bin/python3"
if [[ ! -x "$PYTHON" ]]; then
  PYTHON="$(command -v python3)"
fi

exec "$PYTHON" "$ROOT/scripts/run_daily_gold_report.py" >> "$ROOT/scripts/logs/cron.log" 2>&1
