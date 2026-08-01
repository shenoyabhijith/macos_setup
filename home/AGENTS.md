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
- For token-efficient output, use an AXI tool when one exists for the domain (`gh-axi` for GitHub, `chrome-devtools-axi` for browser work, `lavish-axi` for HTML artifacts). Otherwise use the plain command. `rtk` is no longer used.

## Delegation

- Use the `Explore` subagent for broad read-only searches, and the `Plan` subagent for architecture or risky multi-step changes.
- Use parallel subagents only for independent, non-conflicting work, then do one integration and verification pass afterward.
- Before using dynamic workflows, ultracode, or any feature that immediately spawns a large swarm of subagents, explain the tradeoffs and ask for explicit approval.

## firstmate

- firstmate at `~/Projects/firstmate` is the default harness for substantial work: anything multi-step, parallel, or worth running a crew on. Launch it with `cd ~/Projects/firstmate && claude`.
- Quick questions and single edits stay direct. Do not spin up a crew for a one-line fix.
- When a task clearly warrants a crew and is being done directly, say so before starting.
- Its runtime backend is herdr, selected in the gitignored `config/backend`. Not tmux.
- Inside firstmate, its own AGENTS.md loads on top of this one. These rules stay authoritative: if a firstmate rule contradicts one here, stop and raise it rather than silently picking a side.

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
