# semantic-cli-plugin-codex

codemode as an MCP server for Codex CLI. hitl's questions appear as a prompt in Codex's TUI.

Next step: build rdf-codemode (with `codemode-mcp`), then run the install script.

```sh
cd /Users/graj/Documents/projects/rdf-codemode && npm ci && npm run build
git clone https://github.com/jangrau13/semantic-cli-plugin-codex.git && cd semantic-cli-plugin-codex
./install.sh /Users/graj/Documents/projects/rdf-codemode
```

Then start `codex` in the paper's folder.

## Codemode profile

Start Codex with codemode as its only tool and its own prompt:

```sh
codex --profile codemode
```

Plain `codex` stays as it was. `install.sh` writes the profile to `~/.codex/codemode.config.toml`, a layer Codex reads only with `--profile codemode`.

<details>
<summary>What the profile changes</summary>

- Prompt: `model_instructions_file` replaces Codex's built-in instructions with `codemode-prompt.md`.
- Project context: `project_doc_max_bytes = 0` skips the project's AGENTS.md. `include_environment_context = false` drops the block with the folder, shell and date. The permission, apps and collaboration blocks and the skills list are off too.
- Tools: the shell, images, web search, plan, agents, apps, plugins and the question tool are off. apply_patch, Codex's JavaScript wrapper (`exec`) and the clock are set by the model catalog, so the profile reads a copy without them (`~/.codex/codemode-models.json`). Run `install.sh` again after a Codex update to refresh that copy.
- Still there: Codex adds `list_mcp_resources`, `list_mcp_resource_templates` and `read_mcp_resource` whenever an MCP server is set up, and no setting removes them. A global `~/.codex/AGENTS.md` (or `AGENTS.override.md`) is still read; there is none now. Other MCP servers in `config.toml` stay on.
</details>

How the author sees a question:

- `ask`: a text field, or a list when the question has choices. The list ends with `other`: pick it and type your words in the field below.
- `confirm`: the action you are asked to agree to, an "I agree" field and a text field.

Declining gives hitl no answer, and the script's call is refused.

How the author sees a script: under each codemode call a hook line (`Hook · codemode  #3  10:15:02  0.4 s  done`) is followed by the TypeScript, highlighted, and the first line of its result.

<details>
<summary>Details</summary>

- `install.sh` adds `[mcp_servers.codemode]` and a `PostToolUse` hook to `~/.codex/config.toml` (`$CODEX_HOME` if set), each only if it is not there. `codemode.toml` is the same, for adding it by hand. An entry from an earlier install lacks `CODEMODE_SCRIPTS`: add the `env` line, or the hook shows the script without its number and time. With `CODEMODE_WEB` (8095) the server also shows the log as a page at http://127.0.0.1:8095/.
- The server logs each script to `~/.codex/codemode-scripts.jsonl`; the hook (`scripts.js hook`) shows the matching entry as its `systemMessage`. Hooks need Codex's `hooks` feature, on by default (`codex features list`).
- Configuration: the project's `.page/agent.ttl` when it exists (the paper website's page server writes it), else the path given as the script's second argument.
- The page server makes a new token at each restart. Restart `codex` then, so codemode reads the new `.page/agent.ttl`.
- A2UI surfaces of a script appear in the open page; hitl's questions stay in the terminal.
- With `approval_policy = "never"`, Codex declines every elicitation without showing it. Use `"on-request"`, or `approval_policy = { granular = { mcp_elicitations = true, ... } }`.
- `tool_timeout_sec` defaults to 60 seconds; the entry sets 3600, so the author has an hour to answer.
- Third-party write-ups place elicitation in Codex's TUI from v0.129. Check `codex --version` if no prompt appears.
</details>
