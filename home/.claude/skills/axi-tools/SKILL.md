---
name: axi-tools
description: Pick the right AXI CLI for a domain instead of the plain command. Use before reaching for gh, a browser automation tool, a sqlite client, or ad hoc tmux/herdr pane commands, and whenever a task involves GitHub issues or PRs, browser inspection, task tracking, model quota headroom, querying a sqlite database, driving terminal panes, or building an HTML artifact for visual review. Covers what each installed AXI tool owns, when the plain command is still correct, and the cautions around firstmate's own tooling.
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
| `cyber-mux` | Driving tmux and herdr panes | Declared in `home.nix`; needs a rebuild to reach PATH. For firstmate work use the `firstmate` skill's `herdr agent` procedure instead. |

`gh-axi` and `chrome-devtools-axi` are also registered as Claude Code `SessionStart` hooks, so their context arrives automatically at session start.
That injected block is the current state of the tool, not an instruction to use it.

## Working with them

- Run `<tool> --help` first when you have not used a command recently. These CLIs move, and the help output is the contract.
- Reach for the plain command when the AXI tool has no verb for what you need. `gh-axi api` covers most of that gap for GitHub.
- Do not pipe AXI output through `head`/`grep` reflexively. The output is already bounded; filtering it usually just hides the part you needed.

## Caution: firstmate's tooling

`tasks-axi` and `quota-axi` are also firstmate's internal tooling, wrapped by `bin/fm-tasks-axi-lib.sh` and `bin/fm-quota-axi-lib.sh`.

- Reading is always fine: `tasks-axi list`, `tasks-axi show <id>`, `quota-axi`.
- **Never mutate a task backend that belongs to the first mate** from another session. Task state is how the fleet knows what it is doing, and the first mate is its only writer. If a task needs to change, relay that to the first mate - see the `firstmate` skill.
- In an ordinary project with its own `.tasks.toml`, mutations are yours to make normally.

## Related

- `firstmate` skill - relaying work to the crew.
- `nix-system` skill - adding or updating any of these tools.
