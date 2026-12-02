---
name: mem0
description: How to read and write the owner's shared cross-tool memory in the mem0 MCP server (mem0-mcp). Load before any mem0-mcp call (add_memory, search_memories, get_memories, get_event_status).
---

# mem0

- Shared cross-tool memory lives in the mem0 MCP server `mem0-mcp` (hosted, `https://mcp.mem0.ai/mcp`), shared by Claude, Codex, and openclaw. Free tier = **1 project**, so partition logically with metadata — never by separate projects.
- **Identity:** always pass `user_id: "ivanwng97"` on every call (`add_memory`/`search_memories`/`get_memories`); the hosted endpoint has no pinned default. **Never set `agent_id`** (fragments scope, breaks reads) and **never AND two entity IDs** — e.g. `AND(user_id, app_id)` returns empty due to null-default mismatch.
- **Repo scoping lives in `metadata`, not entity IDs.** Every write carries `metadata.scope`:
  - cross-repo profile fact → `metadata={"scope":"global"}`
  - repo-specific fact (architecture, bug root-cause, runbook, local convention) → `metadata={"scope":"repo","repo":"<repo-name>"}`
- **Reads must AND the metadata** — a bare `user_id` filter mixes global + every repo together. Metadata keys MUST be nested under a `metadata` clause; a bare top-level `{"repo":…}`/`{"scope":…}` ERRORS (only `user_id`/`agent_id`/`app_id`/`run_id`/`metadata`/`categories`/timestamps are valid top-level filter keys — verified vs the live hosted API 2026-06-30):
  - repo: `filters={"AND":[{"user_id":"ivanwng97"},{"metadata":{"repo":"<repo-name>"}}]}`
  - profile: `filters={"AND":[{"user_id":"ivanwng97"},{"metadata":{"scope":"global"}}]}`
- Free-tier budget: **~1,000 searches/mo (~33/day)** is the binding limit; 10,000 writes/mo. Guard searches, not writes. ≤1 `search_memories` per session (`top_k=3`, default threshold, no rerank); reuse it. Use `get_memories(filters=...)` (list op) for "everything in scope". The SessionStart hook already loads the global profile.
- Write: batch durable facts into **one `add_memory`** with `infer=true` (extracts atomic memories + MD5-dedups). Store only durable signal — preferences, decisions, env, corrections — **never** secrets, scratch output, or speculation. No per-turn chatter; writes are model-judged (no auto Stop-hook). Don't mix `infer=true`/`false` for the same fact (double-stores).
- Verify a write **for free** via `get_event_status(event_id)`; never re-`search` to confirm.
- A repo's own `metadata.repo` tag is declared in that repo's agent guide (`AGENTS.md`, or `CLAUDE.md` where the repo has one; one line).
