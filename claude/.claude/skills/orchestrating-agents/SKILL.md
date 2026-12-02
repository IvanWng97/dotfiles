---
name: orchestrating-agents
description: The owner's rules for running subagents, Workflows, background jobs and other Claude sessions. Load before spawning an agent or Workflow, starting a long background build, messaging or aligning with another session, or ending a turn while any of those is in flight.
---

# Orchestrating agents

## Spawning
- Work serially to keep token spend controllable (`/clear` between tasks preferred); when the budget runs low, finish the current step and stop.
- Spawn implementers with `isolation: worktree`; mechanical steps run on Sonnet.
- Sessions sharing one machine agree a concurrent-build cap and a free-disk floor before fanning out.

## Shared state
- Same-session subagents share the scratchpad: prefix file names with the agent's name. The scratchpad is wiped on restart, so nothing that must survive lives there; whatever a finished subagent left there, the lead deletes without asking the owner.
- A scratch copy of a worktree excludes `.git` (`rsync --exclude .git`): the copied gitdir pointer makes git there act on the shared repo and its stash.

## Waiting
- With agents in flight, never ask the owner through a blocking question tool: it holds every report and monitor event until they answer. Ask in plain text and end the turn with a Monitor armed.
- An agent idling on its own finished monitor sends nothing, so the lead's watcher is what wakes the turn. A subagent is not woken by its own background job's notification: it runs a long build in the foreground with a timeout. The lead's watchdog on a subagent fires within 10 min of quiet.
- A named background agent's report can arrive as an empty idle ping: read it from the agent's transcript.
- Every open PR I own stays under one watcher for its review verdict, unanswered threads and queue state.

## Other sessions
- A design another session's work consumes or carries (a public API, a wire format, a shared rule, a cross-repo flow) is aligned by every session it touches before it is built: each argues against the owner's bar with sources, no session's call wins by role, and disagreement converges before the PR.

## Pending move to pixtuoid
Delete each rule once its PR merges (pixtuoid `docs/CONTRIBUTING.md` "Parallel sessions"; pixtuoid/.github `org-rules.md` Git bullet).
- A subagent's repo copy and its build dir go under its worktree's gitignored `target/`, never the scratchpad (a subagent's `rm` there is denied), except another Cargo repo's copy, which goes in the scratchpad: nested in this repo's Cargo workspace, its cargo hooks fail. A worktree that ends with no tracked change is deleted, `target/` included, so a deliverable the lead reads afterwards goes to the main checkout's gitignored `target/<agent>/`, or to the scratchpad when that write is denied, and the lead moves it at once. A builder's last step after its push is `cargo clean` on its own worktree (a fold rebuilds): three disk crunches in one day came from idle build dirs.
- "queued" is reported only after the merge bot's reply says so.
