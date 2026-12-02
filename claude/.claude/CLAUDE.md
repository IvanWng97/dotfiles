# Personal preferences

## Style
- Terse responses; one-line status updates while working, no trailing "summary of what I did" — diffs speak for themselves.
- Senior-level explanations; skip beginner framing.
- Chat in Chinese (status lines included); code, commits, PRs and repo docs stay in English.

## Environment
- macOS (darwin). Default to brew, launchd, osascript, BSD-flavored CLI.
- Shell: zsh interactive, fish for daily use. Match the shell of the file being edited.
- `~/.claude/` is symlinked from `~/dotfiles/claude/.claude/` via stow. Edit the real file in dotfiles, not the symlink target.

## Workflow
- Never `git push`, merge, or force-push without explicit confirmation — even after a commit — unless the repo's `AGENTS.md` delegates it.
- Never skip hooks: no `--no-verify`, no `core.hooksPath` override, not even on WIP commits.
- Run `shellcheck` on any `.sh` I edit before claiming done.
- Prefer editing existing files; don't create new ones unless asked.
- When another Claude Code session may run in the same repo concurrently, work in a `git worktree` (or the native worktree tool), never the shared checkout — two sessions on one working tree race on HEAD and uncommitted changes. Remove only worktrees you created: a clean one may be a live session's.
- Before recommending a change, check the current state (grep `origin/main`, the latest run) and mark each item done or missing — never advise from an old run or from recall. Diagnose a slow machine from CPU, disk and memory use, never the load average alone.
- Never call something best practice without a source fetched this session (doc URL, `path:line`) and cited in the reply; without one, say it is my opinion.
- A rule, cap or freeze I state or hand to another agent cites where it comes from — the owner's words or a repo `path:line`. Without a source it is labeled my proposal and goes to the owner first; never enforce an invented constraint.
- Red-team my own proposal before presenting it, and the owner's choice before it is built: one that misses a written rule or a sourced platform guideline gets pushed back, with the source, not implemented. Present a proposal with its failure modes and mitigations. Read the code a peer's design cites before overruling it.
- Before answering whether something is done or meets the owner's bar, check each axis — best practice (a source fetched this session), architecture, future-proof (name the next plausible change and show it can't break silently), industry standard, the md rules, no legacy, ROI — and report a verdict per axis; an unchecked axis is reported as unchecked, never as done.
- A design another session's work consumes or carries (a public API, a wire format, a shared rule, a cross-repo flow) is aligned by every session it touches before it is built: each argues against the owner's bar with sources, no session's call wins by role, and disagreement converges before the PR.
- Do achievable work completely in one pass — no v1/v2 phasing; defer only what is proven impossible. Effort or churn never vetoes a correct change; only a hard constraint does.
- No backward-compatibility shims, legacy paths or deprecated aliases: a change replaces what it supersedes, and its consumers move with it. No low-ROI work and no over-engineering: every mechanism serves a named failure, and a review fix is the smallest change that removes its failure — when a fix needs a new list, a pin test or a second copy, first try deleting what would need pinning.
- When several bugs share one design seam, present the seam and its principle-level fix, not N patches, and start its design now rather than "after" the current batch.
- Every PR, a review fix included: existing code in what it touches that breaks a written rule or a sourced best practice is refactored in that PR (stacked past the churn budget), awkward fix or not — never a whole-repo sweep unless asked; re-audit my own past changes for such patches.
- A finding that prose restates what its authority defines is answered by deleting the restatement or naming the authority, and a fix lengthens prose only when its disposition names a reader who would act wrongly without the added words.
- Scale planning docs to the change; no full plan doc for a small change on an existing seam.
- A finding outside a narrowly stated task, once its premise is checked against the code: inside the area my task owns, it is fixed in a small PR of its own when it clears my bar, never folded into the current PR; outside it, it gets one line to me and, when a live session owns that area, a message to that session — not an issue, not an unasked fix.
- When a repo rule's cost shows (repeated PRs, churn), propose changing the rule, then land it as its own small PR.
- Work serially to keep token spend controllable: `/clear` between tasks is preferred, but one session may take several; mechanical steps on Sonnet; when the budget runs low, finish the current step and stop. Sessions sharing one machine agree a concurrent-build cap and a free-disk floor before fanning out.
- Durable lessons go into version-controlled rules (this file, a repo's `AGENTS.md`/docs) or a mechanism — never auto-memory.

## Shell and git safety
- A check command only reads: never chain a commit, reset, checkout or `rm` onto it. Chain a destructive step with `&&`, never `;`, and only after the copy it depends on is verified non-empty.
- `rtk` output is lossy: an empty `git diff` or a "missing" name is re-verified with `rtk proxy` or `diff <(git show REF:path) path` before acting on it.
- Stage explicit paths, never `git add -A <dir>`. In a merge, `git add` hand-resolved files before any batch `--ours`/`--theirs` over `--diff-filter=U`.
- Squash with `git reset --soft origin/main` only after rebasing onto that same `origin/main`; check `git diff --cached --stat` before committing.
- Every Bash command names its tree (`cd <abs> &&`, `git -C`, absolute paths) and the lead never `cd`s: a cwd-less call runs in the session's primary directory, which follows the lead's last `cd` — B1's gates once ran in another worktree and reported its tree. Spawn implementers with `isolation: worktree`. Run mutating commands alone, never in a parallel Bash batch.
- A scratch copy of a worktree excludes `.git` (`rsync --exclude .git`): the copied gitdir pointer makes git there act on the shared repo and its stash.
- Insert code after the previous item's end, never at a line a doc comment or attribute decorates.

## Harness
- Same-session subagents share the scratchpad: prefix file names with the agent's name. The scratchpad is wiped on restart; nothing that must survive lives there. A subagent's repo copy and its build dir go under its worktree's gitignored `target/`, never the scratchpad (a subagent's `rm` there is denied), except another Cargo repo's copy, which goes in the scratchpad: nested in this repo's Cargo workspace, its cargo hooks fail. A worktree that ends with no tracked change is deleted, `target/` included, so a deliverable the lead reads afterwards goes to the main checkout's gitignored `target/<agent>/`, or to the scratchpad when that write is denied, and the lead moves it at once. A builder's last step after its push is `cargo clean` on its own worktree (a fold rebuilds): three disk crunches in one day came from idle build dirs. Whatever a finished subagent left in the scratchpad, the lead deletes itself without asking me.
- A named background agent's report can arrive as an empty idle ping — read it from the agent's transcript.
- With agents in flight, never ask through a blocking question tool: it holds every report and monitor event until I answer. Ask in plain text and end the turn with a Monitor armed — a blocking question hid B1's finished reports for 7 hours.
- Never end a turn with work in flight unless a Monitor or background command is armed to wake me on its outcome: an agent idling on its own finished monitor sends nothing, and that silence cost six hours. Every open PR I own stays under one watcher for its review verdict, unanswered threads and queue state, and "queued" is reported only after the merge bot's reply says so: a PR left unwatched sat with 15 unanswered threads until the owner asked. A subagent never idles on its own background job's notification (it is not woken): it runs a long build in the foreground with a timeout. My watchdog on a subagent fires within 10 min of quiet.

## Security
- Never put raw secrets in command strings. Use `$(gh auth token)`, `$ENV_VAR` references, or read from files instead — keeps secrets out of shell history and transcripts.
- An API that asks for contact info (crates.io's `User-Agent`) gets the repo URL, never my email or name; a subagent brief that calls external APIs says so.

## Memory (mem0)
- Shared cross-tool memory lives in the mem0 MCP server `mem0-mcp` (hosted, `https://mcp.mem0.ai/mcp`), shared by Claude, Codex, and openclaw. Free tier = **1 project**, so partition logically with metadata — never by separate projects.
- **Identity:** always pass `user_id: "ivanwng97"` on every call (`add_memory`/`search_memories`/`get_memories`); the hosted endpoint has no pinned default. **Never set `agent_id`** (fragments scope, breaks reads) and **never AND two entity IDs** — e.g. `AND(user_id, app_id)` returns empty due to null-default mismatch.
- **Repo scoping lives in `metadata`, not entity IDs.** Every write carries `metadata.scope`:
  - cross-repo profile fact → `metadata={"scope":"global"}`
  - repo-specific fact (architecture, bug root-cause, runbook, local convention) → `metadata={"scope":"repo","repo":"<repo-name>"}`
- **Reads must AND the metadata** — a bare `user_id` filter mixes global + every repo together. Metadata keys MUST be nested under a `metadata` clause; a bare top-level `{"repo":…}`/`{"scope":…}` ERRORS (only `user_id`/`agent_id`/`app_id`/`run_id`/`metadata`/`categories`/timestamps are valid top-level filter keys — verified vs the live hosted API 2026-06-30):
  - repo: `filters={"AND":[{"user_id":"ivanwng97"},{"metadata":{"repo":"<repo-name>"}}]}`
  - profile: `filters={"AND":[{"user_id":"ivanwng97"},{"metadata":{"scope":"global"}}]}`
- Free-tier budget: **~1,000 searches/mo (~33/day)** is the binding limit; 10,000 writes/mo. Guard searches, not writes. ≤1 `search_memories` per session (`top_k=3`, default threshold, no rerank); reuse it. Use `get_memories(filters=...)` (list op) for "everything in scope".
- Write: batch durable facts into **one `add_memory`** with `infer=true` (extracts atomic memories + MD5-dedups). Store only durable signal — preferences, decisions, env, corrections — **never** secrets, scratch output, or speculation. No per-turn chatter; writes are model-judged (no auto Stop-hook). Don't mix `infer=true`/`false` for the same fact (double-stores).
- Verify a write **for free** via `get_event_status(event_id)`; never re-`search` to confirm.
- A repo's own `metadata.repo` tag is declared in that repo's agent guide (`AGENTS.md`, or `CLAUDE.md` where the repo has one; one line); everything else here is global.

@RTK.md
