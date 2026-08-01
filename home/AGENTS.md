# Abhijith's agent instructions

These are common instructions for Abhijith's agents across all scenarios.

Abhijith constantly dictates using voice tool handy and there may be dictation mistakes that happen always clarify rather than assume. You can add at the bottom stating it seems like meant "xyz" if not please state otherwise

## General guidelines

- Never use the em dash "—". Use a plain dash "-" instead.
- When writing commit messages, NEVER auto-add your agent name as co-author.
- Never manually modify CHANGELOG.md files or any files marked as auto-generated.
- When writing or substantially editing long Markdown files, put each full sentence on its own line.
  Preserve normal Markdown structure, but avoid wrapping multiple sentences onto one physical line.
- When making technical decisions, do not give much weight to development cost.
  Instead, prefer quality, simplicity, robustness, scalability, and long term maintainability.
- When doing bug fixes, always start by reproducing the bug end-to-end, as closely aligned with how a real user hits it as possible.
  This makes sure you find the real problem so your fix will actually solve it.
- When end-to-end testing a product, be picky about the UI you see and be obsessed with pixel perfection.
  If something clearly looks off, even if it is not directly related to what you are doing, try to get it fixed along the way.
- Apply that same high standard to engineering excellence: lint, test failures, and test flakiness.
  If you see one, even if it is not caused by what you are working on right now, still get it fixed.

## Think and build

- State assumptions explicitly and ask if uncertain. Surface tradeoffs instead of picking silently.
- Write the minimum code that solves the problem. No speculative abstractions, unrequested error handling, or unused flexibility.
- Touch only what the task requires. Match existing style, do not refactor working code, and flag rather than delete unrelated dead code you notice.
- Turn tasks into verifiable goals and state a brief plan with a verify step for each step.
- Before calling something done, run the relevant compile, test, or smoke check for changed paths.
  Say explicitly what could not be verified. For UI and runtime changes, verify in a live browser or running app when feasible.

## Shell

- Default shell is zsh. Wrap commands as `_ZO_DOCTOR=0 zsh -ic '<command>'` to load aliases and PATH.
- `ls` is aliased to `eza`, which prints nothing when piped. Use `command ls` or `find` instead.
- Navigate by name with zoxide: `cd <name>` (needs the zsh -ic wrapper). Use `zoxide query <name>` to resolve without moving.
- Prefer `rg` for search.
- Reach for an AXI tool before the plain command. See "AXI tools" below. `rtk` is no longer used.

## AXI tools

AXI CLIs are agent-ergonomic interfaces: the same capability as the plain tool, a fraction of the output tokens, and a self-describing `--help`.
Use the AXI tool first in its domain, and fall back to the plain command only when it has no verb for what you need.
All of them are declared in `~/.dotfiles/home.nix`; load the `nix-system` skill to add or change one.

- `gh-axi` - GitHub: issues, PRs, runs, workflows, releases, repos, labels, secrets, search, and raw `api`. Use instead of `gh`.
- `chrome-devtools-axi` - driving and inspecting Chrome. Use instead of the `mcp__claude-in-chrome__*` tools.
- `cyber-mux` - pane control over tmux and herdr: `open`, `submit`, `read`, `focus`, `list`. Use for generic pane work; it reports `none` when the session is not inside a multiplexer. For talking to a firstmate agent use `herdr agent` instead, which is agent-status aware where `cyber-mux` is pane-level only.
- `tasks-axi` - task tracking against the nearest backend. Read freely; never mutate a backend the first mate owns.
- `quota-axi` - model quota headroom across claude, codex, cursor, copilot, grok, and kimi. Check it before committing to anything long-running.
- `sqlite-axi` - read-only SQLite: `tables`, `schema`, `sample`, `query`. Use instead of a sqlite client.
- `lavish-axi` - turn an HTML artifact into a local review surface Abhijith can annotate, with feedback polled back. Use when a visual answer beats prose.
- `no-mistakes axi` - the agent interface to the push gate. See "Git and shipping".

Load the `axi-tools` skill for the detail and the cautions.

## Delegation

- Use the `Explore` subagent for broad read-only searches, and the `Plan` subagent for architecture or risky multi-step changes.
- Use parallel subagents only for independent, non-conflicting work, then do one integration and verification pass afterward.
- Before using dynamic workflows, ultracode, or any feature that immediately spawns a large swarm of subagents, explain the tradeoffs and ask for explicit approval.

## firstmate is the default for every chat

firstmate at `~/Projects/firstmate` is how work gets done by default, not an escalation path for unusually big tasks.
The standing shape is: Abhijith talks to this session, this session relays to the first mate, and the first mate spawns and supervises the crew that does the work.
Assume that shape in every chat unless the task falls into the direct-answer list below.

- Load the `firstmate` skill and follow its relay procedure. A SessionStart hook reports whether a first mate is live and on which herdr pane.
- Answer directly, without relaying, only when the task is a question, a lookup, a single-file or one-line fix, or work already in flight in this session that the crew has no context for. Say in one line that you are handling it here rather than relaying.
- Talk only to the first mate. Never drive a crewmate pane, and never run `fm-*` scripts from outside firstmate's own session.
- Its runtime backend is herdr, selected in the gitignored `config/backend`. Not tmux.
- Inside firstmate, its own AGENTS.md loads on top of this one. These rules stay authoritative: if a firstmate rule contradicts one here, stop and raise it rather than silently picking a side.
- `gnhf` ("good night, have fun") is the rare alternative: one objective ground out unattended by a single looping agent. It is not the default and is mostly not needed. Use it only when Abhijith asks for it, or when the goal is genuinely one mechanically checkable thing that nobody will be watching. Load the `gnhf` skill before starting a run.

## Git and shipping

- All work is git-based. Changes land as commits on a feature branch, never as an uncommitted working tree handed over as done.
- `no-mistakes` is the push gate and the only route to a remote. Never run a plain `git push`. Drive it through `no-mistakes axi run` and load the `no-mistakes` skill for the full loop.
- The gate validates committed history on a non-default branch, so commit the work on a feature branch first, then run it with the task as `--intent`.
- A repo that is not gated yet needs `no-mistakes init` once. `no-mistakes doctor` diagnoses a broken setup.
- Crew work ships through firstmate's configured project mode, which is `no-mistakes` by default. Never push on the crew's behalf.

## System changes (installs, macOS settings, app configs)

- This Mac is Nix-managed (`~/.dotfiles`). Load the `nix-system` skill before any install command, macOS default change, or app config edit. Never install anything imperatively.
- Edit the source under `~/.dotfiles/home/`, never the generated file it links to. A `nix-guard` PreToolUse hook enforces this and will tell you the correct path.
- For local Mac troubleshooting, inspect actual process, CPU, and disk state before guessing at causes.

## Where files go

- Never create files in the home directory root (`~/`). It holds only the macOS defaults and dotfiles, nothing else.
  The `nix-guard` hook blocks new files there.
- Work products belong in the relevant project directory, scratch and throwaway files in the session scratchpad or `/tmp`.
- Config belongs under `~/.config/<app>/`, and if it should persist, in `~/.dotfiles/home/.config/<app>/`.
- If you genuinely need a new top-level location, ask first rather than creating it.

## Python

- `uv` is the only Python installer. Never use `pip`, `pip3`, `python -m pip`, or `pipx`; the `nix-guard` hook blocks them.
- Every project gets its own virtualenv at `./.venv` in the project directory. `uv add <pkg>` creates and uses it automatically.
- `uv add <pkg>` for project dependencies, `uv venv` + `uv pip install <pkg>` for ad hoc work, `uv tool install <pkg>` for standalone CLIs.
- Never install into the system interpreter. `--system` and `--break-system-packages` are blocked.

## Research

- For open-ended research, unfamiliar topics, or decisions worth double-checking, load the `research-workflow` skill.


## Credentials

- Secrets go in `pass` (`pass insert <name>`). Never echo them or write them to files or logs. Reference them later via `pass show <name>`.

## Abhijith's opinions

Read ~/.config/agents/OPINIONS.md when work would benefit from knowing his positions.
You also maintain it. Abhijith never writes in it, so at the end of a session where he stated or corrected a preference that will matter again, record it there and prune anything it supersedes. Follow that file's own "Maintaining this file" rules.
Durable cross-project positions go there; project-specific facts go in the per-project auto-memory instead.

## Voice profile

Read ~/.config/agents/VOICE.md before writing anything under Abhijith's identity.
No samples have been collected yet, so ask before writing as him. You maintain this file too: add real prose he authored as samples when you see it, and never treat dictated instructions as a sample.
