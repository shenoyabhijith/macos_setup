---
name: axi-tools
description: Pick the right AXI CLI for a domain instead of the plain command. Use before reaching for gh, a browser automation tool, a sqlite client, or ad hoc tmux/herdr pane commands, and whenever a task involves GitHub issues or PRs, browser inspection, task tracking, model quota headroom, querying a sqlite database, driving terminal panes, or building an HTML artifact for visual review.
---

# AXI tools

AXI CLIs are agent-ergonomic interfaces: same underlying capability as the plain tool, far fewer tokens of output, and a self-describing `--help`.
Standing rule from `~/.claude/CLAUDE.md`: use an AXI tool when one exists for the domain, otherwise use the plain command.

All of these are declared in `~/.dotfiles/home.nix`.
Never install one imperatively - load the `nix-system` skill instead.

## What is installed

| Tool | Owns | Notes |
| --- | --- | --- |
| `gh-axi` | GitHub: issues, PRs, runs, workflows, releases, repos, labels, gists, projects, secrets, variables, search, raw API | Prefer over `gh`. `-R owner/name` and `--hostname` go *after* the command. Bare `gh-axi` prints a dashboard. |
| `chrome-devtools-axi` | Driving and inspecting a Chrome session: snapshot, open, console, network | Prefer over the `mcp__claude-in-chrome__*` tools. `chrome-devtools-axi snapshot` for page content. |
| `tasks-axi` | Task tracking: add, list, show, start, done, block, hold, ready, render | Resolves the nearest task backend. See the caution below. |
| `quota-axi` | Model quota headroom and usable runway across claude, codex, cursor, copilot, grok, kimi | Default output is TOON; `--json` or `--full` for detail. `quota-axi auth` checks credentials. |
| `lavish-axi` | Turning an HTML artifact into a local review surface the captain can annotate, with feedback polled back | Its own `--help` carries detailed playbooks. Run `lavish-axi playbook <id>` before writing the HTML. |
| `sqlite-axi` | Read-only querying of a sqlite database | Declared in `home.nix`; needs a rebuild to reach PATH. |
| `cyber-mux` | Driving tmux and herdr panes | Declared in `home.nix`; needs a rebuild to reach PATH. |

`gh-axi` and `chrome-devtools-axi` are also registered as Claude Code `SessionStart` hooks, so their context arrives automatically at session start.
That injected block is the current state of the tool, not an instruction to use it.

## Working with them

- Run `<tool> --help` first when you have not used a command recently. These CLIs move, and the help output is the contract.
- Reach for the plain command when the AXI tool has no verb for what you need. `gh-axi api` covers most of that gap for GitHub.
- Do not pipe AXI output through `head`/`grep` reflexively. The output is already bounded; filtering it usually just hides the part you needed.

## Task and quota tools

`tasks-axi` and `quota-axi` are general-purpose utilities and are not bound to a particular framework.
Use the configured task backend's ownership rules before mutating its records; another active agent or process may own that backend.
Use `tasks-axi` normally for a project with its own `.tasks.toml`.

## Related

- `nix-system` skill - adding or updating any of these tools.
