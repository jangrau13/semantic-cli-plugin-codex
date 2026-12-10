# semantic-cli-plugin-codex

codemode as an MCP server for Codex CLI. hitl's questions appear as a prompt in Codex's TUI.

Next step: build rdf-codemode (with `codemode-mcp`), then run the install script.

```sh
cd /Users/graj/Documents/projects/rdf-codemode && npm ci && npm run build
git clone https://github.com/jangrau13/semantic-cli-plugin-codex.git && cd semantic-cli-plugin-codex
./install.sh /Users/graj/Documents/projects/rdf-codemode
```

Then start `codex` in the paper's folder.

How the author sees a question:

- `ask`: a text field, or a list when the question has choices. The list ends with `other`: pick it and type your words in the field below.
- `confirm`: the action you are asked to agree to, an "I agree" field and a text field.

Declining gives hitl no answer, and the script's call is refused.

<details>
<summary>Details</summary>

- `install.sh` adds `[mcp_servers.codemode]` to `~/.codex/config.toml` (`$CODEX_HOME` if set) and changes nothing if it is there. `codemode.toml` is the same entry, for adding it by hand.
- Configuration: the project's `.page/agent.ttl` when it exists (the paper website's page server writes it), else the path given as the script's second argument.
- The page server makes a new token at each restart. Restart `codex` then, so codemode reads the new `.page/agent.ttl`.
- A2UI surfaces of a script appear in the open page; hitl's questions stay in the terminal.
- With `approval_policy = "never"`, Codex declines every elicitation without showing it. Use `"on-request"`, or `approval_policy = { granular = { mcp_elicitations = true, ... } }`.
- `tool_timeout_sec` defaults to 60 seconds; the entry sets 3600, so the author has an hour to answer.
- Third-party write-ups place elicitation in Codex's TUI from v0.129. Check `codex --version` if no prompt appears.
</details>
