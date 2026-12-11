#!/bin/sh
# Adds codemode as an MCP server to Codex's config.toml ($CODEX_HOME, else ~/.codex), and the hook that shows each
# script codemode ran, each unless it is there already.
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
home="${CODEX_HOME:-$HOME/.codex}"
config="$home/config.toml"
log="$home/codemode-scripts.jsonl"
mkdir -p "$home"
touch "$config"
if grep -q '^\[mcp_servers\.codemode\]' "$config"; then
  echo "$config has [mcp_servers.codemode] already: not changed"
  grep -q 'CODEMODE_SCRIPTS' "$config" || echo "add env = { CODEMODE_SCRIPTS = \"$log\" } to it for the scripts to show their number and time"
else
  cat >> "$config" <<EOF

[mcp_servers.codemode]
command = "node"
args = [$args]
tool_timeout_sec = 3600
env = { CODEMODE_SCRIPTS = "$log", CODEMODE_WEB = "8095" }
EOF
  echo "added [mcp_servers.codemode] to $config"
fi
if grep -q 'codemode-mcp/dist/scripts.js' "$config"; then
  echo "$config has the hook that shows the scripts already: not changed"
else
  cat >> "$config" <<EOF

[[hooks.PostToolUse]]
matcher = "^mcp__codemode__codemode\$"

[[hooks.PostToolUse.hooks]]
type = "command"
command = "node '$repo/codemode-mcp/dist/scripts.js' hook '$log'"
EOF
  echo "added the hook that shows each script to $config"
fi
grep -q '^approval_policy *= *"never"' "$config" && echo 'approval_policy is "never": Codex declines every question. Set it to "on-request".' || true

# The codemode profile (codex --profile codemode): a layer on top of config.toml, rewritten at each install. Plain
# `codex` does not read it. apply_patch, Codex's own JavaScript wrapper (exec) and the clock tool come from the model
# catalog, not from a setting: the profile gets a copy of the catalog without them.
profile="$home/codemode.config.toml"
here=$(cd "$(dirname "$0")" && pwd)
catalog=""
if [ -f "$home/models_cache.json" ]; then
  node -e '
    const fs = require("node:fs")
    const { models } = JSON.parse(fs.readFileSync(process.argv[1], "utf8"))
    const strip = (m) => ({ ...m, apply_patch_tool_type: null, tool_mode: null, experimental_supported_tools: [] })
    fs.writeFileSync(process.argv[2], JSON.stringify({ models: models.map(strip) }))
  ' "$home/models_cache.json" "$home/codemode-models.json"
  catalog="model_catalog_json = \"$home/codemode-models.json\""
else
  echo "no $home/models_cache.json yet: apply_patch stays on. Start codex once, then run this again."
fi
cat > "$profile" <<EOF
# Written by $here/install.sh. Read only by \`codex --profile codemode\`.
model_instructions_file = "$here/codemode-prompt.md"
$catalog
project_doc_max_bytes = 0
include_permissions_instructions = false
include_apps_instructions = false
include_collaboration_mode_instructions = false
include_environment_context = false
web_search = "disabled"

[features]
shell_tool = false
unified_exec = false
view_image = false
image_generation = false
apps = false
plugins = false
multi_agent = false
multi_agent_v2 = false
goals = false
memories = false
tool_suggest = false
request_permissions_tool = false
sleep_tool = false
browser_use = false
computer_use = false

[tools.update_plan]
enabled = false

[tools.experimental_request_user_input]
enabled = false

[skills]
include_instructions = false

[agents]
enabled = false
EOF
echo "wrote the codemode profile to $profile: start it with codex --profile codemode"
