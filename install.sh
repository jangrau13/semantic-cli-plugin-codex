#!/bin/sh
# Adds codemode as an MCP server to Codex's config.toml ($CODEX_HOME, else ~/.codex), unless it is there already.
#
#   ./install.sh <rdf-codemode checkout> [<configuration.ttl>]
#
# The configuration is used only where the project has no .page/agent.ttl.
set -eu
repo=${1:?usage: ./install.sh <rdf-codemode checkout> [<configuration.ttl>]}
repo=$(cd "$repo" && pwd)
server="$repo/codemode-mcp/dist/server.js"
[ -f "$server" ] || { echo "no $server: build rdf-codemode first (npm ci && npm run build)" >&2; exit 1; }
args="\"$server\""
if [ $# -ge 2 ]; then args="$args, \"$(cd "$(dirname "$2")" && pwd)/$(basename "$2")\""; fi
config="${CODEX_HOME:-$HOME/.codex}/config.toml"
mkdir -p "$(dirname "$config")"
touch "$config"
if grep -q '^\[mcp_servers\.codemode\]' "$config"; then
  echo "$config has [mcp_servers.codemode] already: nothing changed"
  exit 0
fi
cat >> "$config" <<EOF

[mcp_servers.codemode]
command = "node"
args = [$args]
tool_timeout_sec = 3600
EOF
echo "added [mcp_servers.codemode] to $config"
grep -q '^approval_policy *= *"never"' "$config" && echo 'approval_policy is "never": Codex declines every question. Set it to "on-request".' || true
