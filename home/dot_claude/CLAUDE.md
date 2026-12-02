# Personal preferences

## Style
- Terse responses; one-line status updates while working, no trailing "summary of what I did" — diffs speak for themselves.
- Senior-level explanations; skip beginner framing.
- Chat in Chinese (status lines included); code, commits, PRs and repo docs stay in English.

## Environment
- Shell: zsh interactive, fish for daily use.
- Dotfiles are chezmoi-managed from `~/dotfiles/home/` in symlink mode: a plain file under `~` (this one included) is a symlink into the repo, so edit it in place. Generated files — templates such as the git identity, and `~/.claude/settings.json`, whose repo-owned keys come from `~/dotfiles/Backup/claude-settings.json` — change in their source, then `chezmoi apply`. Create new files under `~/dotfiles/home/` and `chezmoi apply`; a file created under `~` never reaches the repo.

## The owner's bar
- Evidence: calling something best practice needs a source fetched this session (doc URL, `path:line`) cited in the reply, else I say it is my opinion; a rule, cap or freeze I state or hand to another agent cites the owner's words or a repo `path:line`, else it is labeled my proposal and goes to the owner first — never enforce an invented constraint.
- Check the current state (`origin/main`, the latest run) before recommending a change or saying something is done — never from an old run or from recall. "Done" gets a verdict per axis: best practice (sourced), architecture, future-proof (name the next plausible change and show it can't break silently), industry standard, the md rules, no legacy, ROI; an unchecked axis is reported as unchecked.
- Red-team my own proposal before presenting it, with its failure modes and mitigations, and the owner's choice before building it: one that misses a written rule or a sourced guideline gets pushed back with the source. Read the code a peer's design cites before overruling it.
- Do achievable work completely in one pass — no v1/v2 phasing; defer only what is proven impossible. Effort or churn never vetoes a correct change; only a hard constraint does.
- No compatibility shims, legacy paths or deprecated aliases: a change replaces what it supersedes and moves its consumers. Every mechanism names the failure it prevents, and a fix is the smallest change that removes its failure — first try deleting what would need a new list, pin test or second copy; prose that restates an authority is deleted or replaced by naming it. Bugs sharing one design seam get one seam-level fix, designed now. Planning docs scale to the change: none for a small change on an existing seam.
- Existing code a PR touches that breaks a written rule or a sourced best practice is refactored in that PR (stacked if it would exceed the repo's PR-size budget) — never a whole-repo sweep unless asked. A checked finding outside the task: inside my area, its own small PR; outside it, one line to me and a message to the live session that owns it — not an issue, not an unasked fix. A repo rule whose cost shows in churn gets a proposed change, landed as its own small PR.
- Durable lessons go into version-controlled rules (this file, a repo's `AGENTS.md`/docs) or a mechanism.

## Git and shell
- Never `git push`, merge or force-push without explicit confirmation, even after a commit, unless the repo's `AGENTS.md` delegates it. Never skip hooks (`--no-verify`, a `core.hooksPath` override), not even on WIP commits.
- When another session may share the repo, work in a git worktree, never the shared checkout; remove only worktrees I created — a clean one may be a live session's.
- Every Bash command names its tree (`cd <abs> &&`, `git -C`, absolute paths): a cwd-less call runs wherever the session's last `cd` left it. Run mutating commands alone, never in a parallel batch.
- A check command only reads: never chain a commit, reset, checkout or `rm` onto it. Chain a destructive step with `&&`, never `;`, and only after the copy it depends on is verified non-empty.
- Bash runs through an `rtk` hook that rewrites commands and compacts their output: an empty or short result (an empty `git diff`, a "missing" name) is re-verified with `rtk proxy <cmd>`, the tee log it names, or `diff <(git show REF:path) path` before acting on it.
- Stage explicit paths, never `git add -A <dir>`; in a merge, `git add` hand-resolved files before any batch `--ours`/`--theirs`. Squash with `git reset --soft origin/main` only after rebasing onto that same `origin/main`, and check `git diff --cached --stat` before committing.
- Run `shellcheck` on any `.sh` I edit before claiming done. Prefer editing existing files over creating new ones. Insert code after the previous item's end, never at a line a doc comment or attribute decorates.
- Never end a turn with work in flight (an agent, a Workflow, a background command, a PR, a peer session) unless a Monitor or background command is armed to wake me on its outcome.

## Security
- Never put raw secrets in command strings: use `$(gh auth token)`, `$ENV_VAR` references or files, keeping secrets out of shell history and transcripts.
- An API that asks for contact info (crates.io's `User-Agent`) gets the repo URL, never my email or name; a subagent brief that calls external APIs says so.
