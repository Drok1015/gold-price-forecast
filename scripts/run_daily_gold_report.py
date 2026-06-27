#!/usr/bin/env python3
"""每日 9:00 金价预测报告 — 通过 Cursor SDK 本地 Agent 执行。"""

from __future__ import annotations

import os
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PROMPT_FILE = ROOT / "scripts" / "daily_prompt.txt"
LOG_DIR = ROOT / "scripts" / "logs"


def main() -> int:
    api_key = os.environ.get("CURSOR_API_KEY", "").strip()
    if not api_key:
        print("错误：请设置环境变量 CURSOR_API_KEY", file=sys.stderr)
        print("获取地址：https://cursor.com/dashboard → API Keys", file=sys.stderr)
        return 1

    if not PROMPT_FILE.is_file():
        print(f"错误：找不到指令文件 {PROMPT_FILE}", file=sys.stderr)
        return 1

    prompt = PROMPT_FILE.read_text(encoding="utf-8")
    model = os.environ.get("CURSOR_MODEL", "composer-2.5")

    try:
        from cursor_sdk import Agent, AgentOptions, CursorAgentError, LocalAgentOptions
    except ImportError:
        print("错误：未安装 cursor-sdk，请运行：pip install cursor-sdk", file=sys.stderr)
        return 1

    LOG_DIR.mkdir(parents=True, exist_ok=True)
    log_path = LOG_DIR / f"run-{os.environ.get('RUN_DATE', 'latest')}.log"

    print(f"工作区: {ROOT}")
    print(f"模型: {model}")
    print(f"日志: {log_path}")

    try:
        result = Agent.prompt(
            prompt,
            AgentOptions(
                api_key=api_key,
                model=model,
                local=LocalAgentOptions(cwd=str(ROOT)),
            ),
        )
    except CursorAgentError as err:
        print(f"启动失败: {err.message} (retryable={err.is_retryable})", file=sys.stderr)
        return 1

    output = result.result or ""
    log_path.write_text(
        f"status={result.status}\n\n{output}",
        encoding="utf-8",
    )

    if result.status == "error":
        print(f"运行失败，详见 {log_path}", file=sys.stderr)
        return 2

    print(output[:2000] + ("..." if len(output) > 2000 else ""))
    print(f"\n完成，完整日志: {log_path}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
