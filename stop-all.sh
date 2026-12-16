#!/usr/bin/env bash
set -euo pipefail

# 停止本项目启动的 Node 进程（通过匹配脚本路径，不影响系统其他 Node 进程）
PATTERN="node .*(serial-virtual/virtual-device\.js|serial-db/listener\.js|serial-mcp/server\.js)"
pids=$(pgrep -f "$PATTERN" 2>/dev/null || true)

if [ -n "$pids" ]; then
  echo "Stopping Serial MCP processes (PIDs: $(echo "$pids" | tr '\n' ' '))..."
  while IFS= read -r pid; do
    [ -n "$pid" ] && kill "$pid" 2>/dev/null || true
  done <<< "$pids"
  sleep 1
  remaining=$(pgrep -f "$PATTERN" 2>/dev/null || true)
  if [ -n "$remaining" ]; then
    while IFS= read -r pid; do
      [ -n "$pid" ] && kill -9 "$pid" 2>/dev/null || true
    done <<< "$remaining"
  fi
  echo "Serial MCP processes stopped."
else
  echo "No running Serial MCP processes found."
fi
