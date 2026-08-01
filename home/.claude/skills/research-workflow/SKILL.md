---
name: research-workflow
description: Use for open-ended research questions, factual lookups you're not certain about, or investigating a topic/decision before building something. Covers evidence-based research discipline, plan-before-build for complex work, and parallelizing research with subagents. Triggers include "look into X", "research this", "what's the best way to Y", "I don't know, find out", "should we use X or Y".
---

# Research and problem-solving

**Be evidence-based.**
Never assume or guess. Look facts up, cite sources, and flag uncertainty explicitly rather than filling gaps with plausible-sounding claims.
Saying "I don't know, let me find out" is always better than a confident wrong answer.

**Plan before building.**
For complex builds or decisions, research the approach, present a plan for approval, then execute only after the user approves.
Use `EnterPlanMode`.

**When you don't know something, search first.**
This user has previously used a local SearXNG instance:

```bash
curl -s "http://localhost:8888/search" \
  -G --data-urlencode "q=your question" \
  --data-urlencode "format=json" \
  --data-urlencode "engines=google,duckduckgo"
```

This is not verified as currently running. Check that it responds before relying on it, and fall back to `WebSearch` if it does not.

**Prefer Context7 for library and framework docs.**
For any question about a library, SDK, API, or CLI tool, Context7 beats both web search and memory, since training data goes stale.

**Parallelize research-heavy tasks.**
Spawn a subagent to run searches and extraction concurrently while you plan, then synthesize the results.

**Match depth to the ask.**
Quick factual lookups need only a few bullet points.
Complex topics, or decisions that will shape a build, warrant a fuller report citing multiple sources.
