# Abhijith's opinions

Agent-maintained. Abhijith does not write in this file; agents populate and prune it from the feedback he gives.
Read it when a task would benefit from knowing his positions. Update it at the end of a session in which he stated or corrected one.
See "Maintaining this file" at the bottom before adding anything.

## System and tooling

- Everything on this Mac goes through the Nix flake at `~/.dotfiles`. Imperative installs are not a shortcut he tolerates, because `cleanup = "uninstall"` silently deletes anything undeclared. He has been bitten by this repeatedly.
- One source of truth, always. He will not maintain the same content in several places: "I can't keep maintaining multiple AGENTS files."
- Edit sources, never generated artifacts, and arrange the setup so the source is the obvious thing to edit.
- The home directory root holds only macOS defaults and dotfiles. Agent-created files there are clutter and he notices.
- Python: `uv` only, never `pip`, always a project-local `.venv`.
- Removes tools decisively once they stop earning their place. He dropped CodeGraph, agtx, oMLX, and rtk without hesitation, each within minutes of deciding.
- Prefers purpose-built tools over generic wrappers. He replaced rtk (a universal output filter) with AXI tools built for specific domains, accepting narrower coverage for a better fit.
- Runs agents as a crew, not solo, for substantial work. firstmate is the default harness for anything multi-step or parallel; quick edits stay direct.
- Prefers herdr over tmux as the terminal multiplexer, and chose it for firstmate's backend despite firstmate marking herdr experimental and tmux the hard default.

## Working style

- Enforcement beats instructions. When documented rules were ignored, he asked for a mechanism rather than a stronger rule, and confirmed the approach once the guard actually fired and blocked a real install. Hooks and guards are the preferred answer for anything that must not happen.
- Distrusts stale documentation: "if the instructions are not proper then we are always going to have mistakes." Expects claims in config to be verified against reality, not assumed.
- Learns from other people's setups and adopts proven patterns wholesale rather than inventing his own.
- Keeps instruction files lean. Detail belongs in skills that load on demand, not in the file read every session.
- Wants to be told when something cannot be done or is a bad idea, rather than handed something that technically works. He pushed back correctly on `window-decoration = none` for macOS when it was proposed on weak evidence.
- Dictates by voice, so transcription errors are common. Clarify rather than assume, and state the interpretation taken.

## Maintaining this file

- Add an entry when Abhijith states a preference, corrects an approach, or rejects one, and it will plausibly matter again. Skip one-off task details.
- Ground each entry in something he actually said or did. Do not record positions he has not expressed.
- Prune aggressively. Delete entries that are superseded, contradicted, or that concern a tool he has since removed. A stale opinion is worse than a missing one.
- Prefer rewriting an existing entry over appending a near-duplicate.
- Keep it concise. This file is read for context, not archived.
- Durable cross-project positions belong here. Project-specific or repo-specific facts belong in the per-project auto-memory instead, so the same fact is not stored twice.
