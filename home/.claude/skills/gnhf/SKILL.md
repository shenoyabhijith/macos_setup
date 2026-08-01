---
name: gnhf
description: Run gnhf, the autonomous orchestrator that keeps a single coding agent looping on one objective until a stop condition, max iterations, or a token cap. Use when Abhijith wants a long unattended grind on one goal - overnight or while away - rather than a supervised crew, or when he says gnhf, "let it run", "keep going until", or asks about an in-flight gnhf run. Covers choosing gnhf over firstmate, the required bounds on every run, worktree and branch flags, and running it in its own visible herdr tab.
---

# gnhf

`gnhf` is an orchestrator that keeps one coding agent running autonomously on one objective.
Its own tagline: "Before I go to bed, I tell my agents: good night, have fun."
Installed declaratively from `~/.dotfiles/pkgs/gnhf.nix`.

## gnhf or firstmate

They solve different problems, and picking wrong wastes hours.

| | firstmate | gnhf |
| --- | --- | --- |
| Shape | many tasks, one liaison, a supervised crew | one objective, one agent, a loop |
| Ends when | the first mate reports outcomes to the captain | `--stop-when` is met, or a bound trips |
| Delivers | PRs, approved merges, investigation reports | commits on a branch |
| Best for | parallel project work you want to steer | a single grind nobody needs to watch |

Default to firstmate.
Reach for gnhf when the objective is genuinely one thing, the finish line is mechanically checkable, and nobody will be at the keyboard.

## Always confirm before starting a run

A gnhf run is long, spends real tokens, and writes commits.
State the exact command, the bounds, and the branch it will land on, then get a yes.

## Shape of a run

```sh
gnhf --agent claude \
     --worktree \
     --stop-when "the full test suite passes and lint is clean" \
     --max-iterations 30 \
     --prevent-sleep on \
     "Fix every failing test in this repo without weakening assertions"
```

Conventions to hold to:

- **Always bound it.** `--max-iterations` or `--max-tokens`, or both. An unbounded loop on a bad objective burns a quota window.
- **Always `--stop-when`.** Write a condition the agent can actually check, not a mood. "tests pass and lint is clean" is checkable; "the code is good" is not. Resumes reuse the stored condition; pass a new value to overwrite it, or `""` to clear.
- **`--worktree` unless there is a reason not to.** It isolates the run so parallel work on the same repo does not collide, which matters because firstmate crewmates may be in that repo too.
- **`--current-branch` only when asked.** By default gnhf creates its own `gnhf` branch, which is the safer default.
- **`--push` only with explicit approval**, and never onto a shared branch.
- **`--prevent-sleep on` for anything meant to survive a closed lid.**
- `--meteor-frequency <0-5>` is cosmetic; `0` disables. `--mock` is for dry checks.

Supported `--agent` values: `claude`, `codex`, `rovodev`, `opencode`, `copilot`, `pi`, or `acp:<target-or-command>`.

## Give it a visible tab

Run it in its own herdr tab so it is watchable and does not occupy the captain's session:

```sh
herdr tab create --cwd <repo> --label gnhf-<objective> --focus   # note pane_id
```

Then start gnhf in that pane.
Check on it later with `herdr agent read <pane_id> --lines 60 --format text`.

## Verify

- `gnhf --version` confirms it is on PATH (currently 0.1.43).
- `gnhf --help` is authoritative; check it before relying on a flag, since the CLI moves.

## Related

- `firstmate` skill - the supervised-crew path, and the default for substantial work.
