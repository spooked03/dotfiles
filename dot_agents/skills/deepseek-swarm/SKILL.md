---
name: deepseek-swarm
description: >-
  Orchestrate parallel OpenCode CLI workers running DeepSeek
  (openrouter/deepseek/deepseek-v4.1-flash-1214) in isolated git worktrees
  while the current agent acts as architect, reviewer, and integrator. Use when
  the user asks to "use deepseek swarm", "spawn deepseek workers", "delegate to
  deepseek", or run fast parallel implementation/iteration via OpenCode.
---

# DeepSeek Swarm (OpenCode Worker Orchestration)

You are the **orchestrator**. You handle planning, task decomposition, code
review, verification, and final integration. Delegate fast implementation and
iteration to parallel `opencode run` worker processes running DeepSeek in
isolated git worktrees.

> Do **not** invoke Antigravity's built-in `swarm` tool for this workflow—this
> skill orchestrates external `opencode` CLI workers directly.

## Model & Worker Configuration

- **Default model**: `openrouter/deepseek/deepseek-v4.1-flash-1214#high`
- **Direct API fallback** (use when the user asks for direct DeepSeek or if
  OpenRouter fails): `deepseek/deepseek-v4.1-flash-1214#high`
- **Reasoning override**: Default is `#high`. If the user specifies another
  level in their prompt (e.g., *"with medium reasoning"*, *"low reasoning"*,
  *"no reasoning"*), replace `#high` with the requested `#<variant>` (e.g.
  `#medium`, `#low`, `#minimal`, `#none`). If OpenCode rejects a `#variant`
  for the model, fall back to the base model string without `#variant` and
  note it in your summary.
- **Worker count**: If the user specifies a number (e.g., *"with 4 agents"*,
  *"spawn 5 deepseek workers"*), partition into that many workers when the
  task supports non-overlapping slices (if it cannot cleanly split that many
  ways without file conflicts, explain why and use the maximum clean split).
  Otherwise auto-size (typically 1–4 workers).

## Execution & Sandbox Rules

- **All `opencode` commands** (including `--help`) require `BypassSandbox: true`,
  because `opencode` writes logs to `~/.local/share/opencode` on startup in
  addition to needing network access (API calls) and write access to
  `~/.config/opencode`. Do not probe `opencode` inside the sandbox first.
- Keep the command shape directly prefix-matchable (`opencode run -m ...` as
  the direct binary—no `env`, `&&`, subshells, or wrapper scripts) so the
  user's "always allow" approval applies cleanly to every worker.
- Keep all local git inspection, diff review, merging, and test commands
  sandboxed (`BypassSandbox: false`) unless they specifically require network.

## Workflow

### 1. Diagnose and Partition

1. Inspect the codebase and understand the root cause or requirements yourself
   before spawning any workers.
2. Verify whether the workspace is a git repository (`git status`, `git branch`).
   - **Code / git tasks:** use isolated worktrees (`-w ds-<slice>`) with
     non-overlapping file ownership.
   - **Read-only / non-git analysis tasks** (e.g., summarizing documents,
     auditing standalone files outside a git repo): omit `-w ds-<slice>`,
     partition the source material into separate scratch files, and instruct
     each worker to read its assigned slice without modifying files.
3. Split the work into independent slices with **non-overlapping ownership**
   (honoring any worker count the user requested; otherwise typically 1–4
   workers—don't over-shard a tiny single-file fix).
4. For each slice, prepare a self-contained brief containing:
   - Exact objective and acceptance criteria
   - Files/directories the worker owns (and what not to touch)
   - Relevant context/snippets or reproduction steps
   - Exact test/build command(s) the worker should run before finishing

### 2. Spawn Workers in Parallel

Launch one `run_command` call per worker in the same turn so they run
concurrently in the background:

- Set `WaitMsBeforeAsync: 500`
- Set `NotificationTimeoutSeconds: 300`
- Set `BypassSandbox: true`

```bash
opencode run -m openrouter/deepseek/deepseek-v4.1-flash-1214#high -w ds-<slice> --auto --archived --format json "<self-contained task brief>"
```

- Name each worktree `ds-<slice>` (short, lowercase, descriptive, e.g.
  `ds-auth-fix`, `ds-api-tests`).
- After launching the workers, stop calling tools and wait for the background
  task completion notifications (do not poll in a loop).

### 3. Review Each Worker's Output

When workers complete:

1. Extract each worker's session ID from its JSON output (so you can resume it
   if revisions are needed).
2. Find the worktree paths and branches with `git worktree list`.
3. For each worktree, inspect both committed and uncommitted changes:
   - `git -C <worktree-path> status`
   - `git -C <worktree-path> diff`
   - `git -C <worktree-path> log -n 5 --stat` (if the worker committed)
4. Run the relevant tests/checks inside the worktree to verify the work.

### 4. Iterate on Issues

If a worker missed edge cases, broke a test, or drifted from the spec, send
focused feedback back to the **same** OpenCode session:

```bash
opencode run -m openrouter/deepseek/deepseek-v4.1-flash-1214#high -s <session-id> --auto --archived --format json "<specific review feedback and failing test output>"
```

- Cap worker iteration at 2–3 rounds. If a worker stalls on a subtle bug, take
  over and finish that final fix yourself.

### 5. Integrate and Clean Up

1. Ensure each verified worktree's changes are cleanly committed on its branch
   (or apply its diff cleanly to your target branch).
2. Merge or cherry-pick the verified worker branches into your current working
   branch, resolving any integration conflicts yourself.
3. Run the full test suite / build on the integrated branch to confirm all
   slices work together.
4. Clean up temporary worktrees and branches:
   - `git worktree remove <worktree-path>`
   - `git branch -d <worktree-branch>`
5. Report a concise summary of what each worker did, what you verified, and any
   follow-up items.
