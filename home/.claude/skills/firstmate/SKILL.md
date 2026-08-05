---
name: firstmate
description: Route work to the live firstmate crew instead of doing it solo in this session. Use whenever a task outside ~/Desktop/Projects/firstmate is multi-step, parallel, spans repos, or is worth a crew; when Abhijith mentions firstmate, the crew, a crewmate, spawning, dispatching, the fleet, or a secondmate; when he asks what the crew is working on; and whenever a session-start nudge reports that a first mate is live. Covers detecting the live first mate over herdr, relaying a request into it, reading its answer back, and starting one when none is running.
---

# Talking to firstmate from any session

firstmate is the default harness for substantial work.
The captain talks to exactly one agent - the first mate - and it runs the crew.
This skill is how a session that is *not* the first mate hands work over to it instead of quietly doing crew-shaped work alone.

The first mate lives at `~/Desktop/Projects/firstmate`, runs under the herdr backend (`config/backend`), and is reachable from any session through `herdr agent`.

## When this skill does not apply

Skip it entirely, without a word, when any of these is true:

- The working directory is inside `~/Desktop/Projects/firstmate`.
  The distro's own `AGENTS.md` governs that session and this skill would contradict it.
- The working directory is inside `~/.treehouse/`.
  That is a crewmate worktree; a crewmate reports to the first mate, it does not relay to it.
- The task is a question, a lookup, a single-file edit, a lint fix, or anything finishable in one focused sitting.
  Do it here. Do not spin up a crew for a one-line fix.
- The work is already in flight in this session and the crew has no context for it.
  Finish it, then mention that similar work belongs with the crew next time.

## Step 1: find the first mate

```sh
herdr agent list | jq -r '.result.agents[]?
  | select(.cwd == "/Users/abhsheno/Desktop/Projects/firstmate")
  | "\(.pane_id)\t\(.agent_status)\t\(.name // "firstmate")"'
```

A hit looks like `w7:p8	idle	firstmate`.
Both the pane id and the name work as a `<TARGET>`; prefer the pane id, because the name is optional.

`agent_status` matters:

- `idle` - relay now.
- `working` - the first mate is mid-turn. A relay queues behind that turn. Send it, and tell the captain it is queued.
- `blocked` - it is waiting on a decision. Read the pane first (step 3) and surface the question instead of piling on.

No hit means no live primary. Go to "When no first mate is running".

## Step 2: decide

Relay when the task is any of:

- multi-step work across several files, or work that splits into independent tasks
- anything that should land as a PR through `no-mistakes` or `direct-PR`
- an investigation worth a standalone report rather than a chat answer
- anything the captain framed as crew work, or anything that will outlast this sitting

Otherwise do it here and say so in one line.

## Step 3: relay, then report

The first mate cannot see this session.
Compose one self-contained request: what to do, the absolute repo path, the acceptance criteria, and any constraint the captain stated.
Never send a fragment that leans on context only this session has, like "do that fix we discussed".

Print the exact line you are about to send, then send it:

```sh
herdr agent prompt w7:p8 "<request>" --wait --until idle --timeout 600000
herdr agent read w7:p8 --lines 80 --format text
```

Then report what the first mate said, in your own words, and name the pane so the captain can jump in:

```sh
herdr agent focus w7:p8     # bring its tab up
herdr agent attach w7:p8    # hand the captain the terminal
```

If the read shows the first mate asking the captain something, surface that question verbatim and stop.
Do not answer on the captain's behalf.

If `agent prompt` reports `agent_prompt_stalled` or times out, say so plainly and stop.
Do not retry blind - a request that landed twice spawns the work twice.

## When no first mate is running

Confirm the lock is genuinely stale before doing anything:

```sh
cat ~/Desktop/Projects/firstmate/state/.lock     # a pid, or absent
ps -p "$(cat ~/Desktop/Projects/firstmate/state/.lock)" -o pid,command
```

A live pid means a primary session exists somewhere herdr cannot see it.
Say that and stop rather than starting a second one.

If it is genuinely stale or absent, **ask the captain before starting one**.
Starting a primary acquires the session lock, runs bootstrap, and arms supervision - it is not a free action.
With approval:

```sh
herdr tab create --cwd ~/Desktop/Projects/firstmate --label firstmate --focus   # note pane_id in the JSON
herdr agent start firstmate --kind claude --pane <pane_id>
```

Give it a moment to run its own session start, then relay per step 3.

## Hard rules

- **Only the first mate.** Never `herdr agent prompt` a crewmate pane, and never run `bin/fm-send.sh`, `bin/fm-spawn.sh`, or any other `fm-*` script from outside the firstmate session. One liaison is the whole design; going around it corrupts the fleet's picture of its own work.
- **Read-only over firstmate's home.** Never write to `~/Desktop/Projects/firstmate/state/`, `data/`, or `config/` from another session.
- **Never start a second primary** while `state/.lock` names a live pid.
- **No secrets in a relay.** Reference `pass show <name>` instead of pasting the value.
- **Report what happened, not what should have happened.** A queued relay is queued, not delivered; a stalled one is stalled.

## Related

- `gnhf` skill - the other autonomous option, for one objective ground out unattended rather than a supervised crew.
- `~/.claude/CLAUDE.md` section "firstmate" - the standing rules this skill implements.
