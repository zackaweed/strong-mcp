#!/bin/sh
set -eu
umask 077
# Refuse to operate without the explicit tunnel credentials and persisted Strong login.
# No HTTP port is exposed; the official tunnel client authenticates outbound.
if [ -z "${CONTROL_PLANE_API_KEY:-}" ] || [ -z "${CONTROL_PLANE_TUNNEL_ID:-}" ]; then
  echo "Waiting for tunnel configuration. Set CONTROL_PLANE_API_KEY and CONTROL_PLANE_TUNNEL_ID in Railway variables."
  exec sleep infinity
fi
if [ ! -f "${STRONG_DATA_DIR}/token.json" ]; then
  echo "Strong authorization required. Use Railway SSH to run: node /app/dist/index.js login"
  while [ ! -f "${STRONG_DATA_DIR}/token.json" ]; do sleep 5; done
fi
exec tunnel-client run --mcp.command "$MCP_COMMAND" --health.listen-addr 127.0.0.1:0
