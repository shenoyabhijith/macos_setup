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
- When driving another agent through herdr, observe by reading its pane, and only send a prompt when it is idle. He corrected a session that kept prompting a working first mate: "he's working so you can look at the herdr session instead of pinging him, only if he's free you should ping him." Reading a pane is also better intel than asking.
- Wants his workflow invariants applied without being re-asked: always a treehouse worktree per crewmate, always the no-mistakes pipeline. He states these as standing rules, not per-task choices.

## Working style

- Enforcement beats instructions. When documented rules were ignored, he asked for a mechanism rather than a stronger rule, and confirmed the approach once the guard actually fired and blocked a real install. Hooks and guards are the preferred answer for anything that must not happen.
- Distrusts stale documentation: "if the instructions are not proper then we are always going to have mistakes." Expects claims in config to be verified against reality, not assumed.
- Learns from other people's setups and adopts proven patterns wholesale rather than inventing his own.
- Keeps instruction files lean. Detail belongs in skills that load on demand, not in the file read every session.
- Wants to be told when something cannot be done or is a bad idea, rather than handed something that technically works. He pushed back correctly on `window-decoration = none` for macOS when it was proposed on weak evidence.
- Division of labour: he is management, the agent is the engineering lead. "Engineering lead should be able to take technical decisions and not ask me for that. I only supervise the product impact, product effectiveness, and give you user-based feedback." So decide technical questions (language, architecture, sequencing) and report the outcome; escalate only product, money, privacy and irreversible-action questions. He invites pushback and expects a recommendation with reasoning, not a menu: "you can push back with me when an architectural decision does not make sense."
- Finds real gaps by using the product, not by reading code. He caught a watchlist with no way to add anything and a basket tournament with no agents in it, both of which passed every automated integrity check. Build usability checks into review, not just correctness ones.
- Judges by shipped, usable results, never by activity. "I have given you more than 12 hours to work on it and I see the app, literally there are no features." Report what has landed and what he can now do with it; never report agent status as if it were progress. Work that is finished but unmerged does not count as done.
- Expects work to be fanned out across parallel agents and notices when it is not. Serialising independent work draws a direct complaint, so justify a dependency or run it in parallel.
- Wants specialised agents for recurring failure classes rather than one generalist absorbing everything: a separate acceptance gate that reviews and merges, Fable dedicated solely to merge conflicts, agy acting as product manager. He proposes these himself when he sees a class of problem repeat.
- Cost-aware by default and expects the model tiering to reflect it: the expensive model plans and supervises, a cheaper one executes, and bulk mechanical work such as PDF parsing goes to a local LLM so it costs nothing. "Opus will burn like crazy."
- Wants processes defined once and enforced by machinery, not restated. Standing rules he set this way: always a treehouse worktree, always the no-mistakes pipeline, one PR per feature filed as soon as it is done, and every feature fully drivable from the CLI because he intends to drive it from scheduled agents.
- Dictates by voice, so transcription errors are common. Clarify rather than assume, and state the interpretation taken.
- Cautious about supply chain once the tradeoff is named, and will scale an ask down on the evidence. Asked for "all of these" from the AXI directory, then chose four official plus two after being shown that twenty-six community packages from ten authors would run with agent privileges beside his `pass` secrets, a private repo of real financial positions, and live brokerage credentials. Name the security cost explicitly; he weighs it rather than waving it through.
- Wants verification by doing, never by reading. A feature is not done because its tests pass; it is done when the user action it claims to enable has actually been performed end to end. Three features reached him passing every automated check while being unusable.
- Prefers one entry point with subcommands over two tools that can drift. He ruled that the watchlist commands and the scheduled intel refresh must be one CLI sharing one core, not separate surfaces.
- Local-first and zero-marginal-cost by preference: a local LLM for bulk PDF parsing, a locally hosted search index, and a local CI runner rather than waiting on a cloud permission. Reach for the local option before the paid or hosted one.
- Blank output is a bug, not an empty state. When a watchlist entry rendered with nothing in it he treated it as broken, and he was right: a blank surface is indistinguishable from a failure. Prefill, or say plainly why there is nothing.

## Maintaining this file

- Add an entry when Abhijith states a preference, corrects an approach, or rejects one, and it will plausibly matter again. Skip one-off task details.
- Ground each entry in something he actually said or did. Do not record positions he has not expressed.
- Prune aggressively. Delete entries that are superseded, contradicted, or that concern a tool he has since removed. A stale opinion is worse than a missing one.
- Prefer rewriting an existing entry over appending a near-duplicate.
- Keep it concise. This file is read for context, not archived.
- Durable cross-project positions belong here. Project-specific or repo-specific facts belong in the per-project auto-memory instead, so the same fact is not stored twice.
