---
name: feedback-loop
description: Workflow discipline for building and iterating user-facing apps with Abhijith's live feedback. Use whenever building, fixing, serving, or gathering feedback on an app he will personally test (e.g. patio-garden), when standing up a preview/bench for him, when handling his test reports, or when a session involves landing PRs he is waiting on. Encodes the hard lessons from the patio-garden V1 sessions.
---

# feedback-loop

One principle: he should never test something twice, and every note he makes must land as a shipped
change with a one-line receipt. He judges by what he can see and touch, not by agent status.

## Contract first

- One dated design contract per project, captain-approved, committed as `DESIGN.md` (with a private
  working copy in the fleet home when firstmate runs the work). Every UI worker builds against it.
- Amendments are dated and appended; the latest captain word wins over any earlier spec.
- A conflict between instructions and the contract STOPS work with one question. Never improvise UI
  he did not approve; never build a screen the contract says does not exist.

## Land relentlessly

- Exactly one landing owner at all times. Parallel building without a merge owner is how eleven
  finished branches became an empty app.
- Done means: PR merged with a genuinely green check. Not a local commit, not "checks green" on a
  repo with no CI configured (0 checks reported is absent, not passing), not a status line.
- One PR per feature; his standing exception: keep entangled features together only when splitting
  ships something broken, and say so in the PR description.
- Where he has granted merge-on-green, merge immediately, then in the same breath: fast-forward his
  checkout (`--ff-only` only; dirty or diverged means stop and report) and refresh the live URL.
- Close superseded PRs with containment proof, never silently.

## One live URL, always up

- Serve on the LAN IP (his phone), one URL only; never hand him a second URL or a stale preview.
- The serving processes run under a supervisor loop (auto-restart); a 502 he discovers is a failure
  of ours, not of the app. Announce restarts; never let him test mid-repair.
- Live in-page camera needs a secure context (HTTPS); over plain HTTP ensure the native
  file-capture fallback works, or serve HTTPS (Tailscale Serve pattern).

## The "ready to test" gate

- Ping him "ready to test: <flow>" only after an agent has personally run that exact flow
  end-to-end as a real user, through the real UI, with real services (real API keys, no mocks).
- Fixture/sample data is wiped or unmistakably labeled before his eyes touch the app. Dev-harness
  and demo pages never ship and are never shown - "it's not in the production bundle" is no defence
  once he has seen it.
- Name what "working" looks like in the ping so his pass/fail judgement is instant.

## Data honesty

- Never fabricate a value. Unknown renders as "unknown"; a missing date is asked from him, not
  guessed. He notices invented numbers immediately and it destroys trust in everything else.
- Pre-baked reference data always carries a visible provenance label so it cannot read as live
  agent output.
- Silence on failure is itself a bug (his standing rule: blank output is a bug). Every failure the
  user can trigger must render a plain-language failure state; a 200 with empty payload that
  silently creates an empty record is the worst class of defect.

## Feedback intake

- Visual tweaks: a fresh Lavish session per review round, built from live screenshots of the real
  app, with the previous session's tab explicitly retired - notes sent to a stale tab fork the
  feedback stream and vanish (this happened; poll old session files if his notes "did nothing").
- Broken behavior: chat, screenshot plus one sentence. Treat "I clicked X and nothing happened" as
  a complete, high-quality bug report.
- Every note becomes a task, then a PR, then a one-line receipt back to him naming his note and
  what changed. A note without a receipt is a dropped ball he should call out.

## Ops guards (fleet-side)

- When answering a multi-finding validation gate, list EVERY finding id in one response - findings
  left unselected are silently declined, not left pending.
- Workers never answer their own ask-user findings, and never claim done without the PR URL.
- Keep a captain-visible status board running in Ghostty (never Terminal.app): app up/down, workers
  with their latest word, open PRs, local checkout commit. He should never have to ask what is
  happening in the background.
- Before believing a watcher "FAILED" alarm, check the cycle-exit log for a paired healthy close -
  duplicate-arm artifacts mimic failures; repeated blind "repairs" create the very alarms they fix.
