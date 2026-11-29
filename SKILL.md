---
name: musk-algorithm-code-minimizer
description: "[v0.11.0] Apply Elon Musk's 5-step algorithm, 10x to 100x first-principles analysis, and anti-slop discipline. Remove unnecessary complexity, temporary patches, and generated bloat across code, CI, build time, runtime speed, disk space, and terminal output so everything is easier for people to use and maintain. Use this skill for order-of-magnitude audits, simplification, dead-code removal, build or CI speedups, root-cause fixes, and hardcore full-scope minimization. Do not use this skill for new feature development or pure code formatting."
license: MIT
metadata:
  version: "0.11.0"
  author: pedroknigge
  source: "https://github.com/pedroknigge/musk-algorithm-code-minimizer"
---

# Musk Algorithm Code Minimizer

Apply Elon Musk's 5-step algorithm from first principles: **the best part is no part**.

**Core principle: We make everything easier for people.**
Every analysis, feature simplification, and optimization must make the system easier to use, easier to maintain, faster to operate, and less prone to error.
Do not trade human clarity for clever short code.
If a cut makes a feature harder to use, harder to maintain, or easier to break, reject the cut.

Assume that most code, processes, and outputs are accidental complexity until mechanical evidence proves necessity.
Target gains of **1 to 2 orders of magnitude (10x to 100x)**, not small 5% adjustments.

## Modes and Scope

- **Audit Mode (read-only)**: Use this mode when the user asks for an audit or diagnosis without edits. Measure baselines across all relevant axes. Compare baselines against the first-principles limit. Output ranked **10x to 100x** actions before you edit any file.
- **Normal Mode (default for edits, interactive)**: Make one bounded cut per session. Target one module, feature folder, pipeline, command, or directory. Ask minimum questions only when the target, items to keep, or risk tolerance are unclear.
- **Hardcore Mode (opt-in only)**: Activate this mode only on explicit user request (`"hardcore"`, `"modo cafeinado"`, `"sin preguntas"`). Reduce the full scope in one session: code, architecture, flows, UI, data model, CI, build, runtime, disk, and terminal output. Set an ambitious **10x to 100x** first-principles target. Skip optional questions and infer requirement owners from evidence. Run verified batches until no further removal passes Hard Rules and live checks.

## Hard Rules

Follow these rules in all modes:

- **Tests and coverage**: Do not delete, weaken, or skip tests, assertions, or edge-case checks for active behavior without explicit human approval. You can remove tests that cover only a verified-dead or approved removed feature. Log every removed test. A green test suite after weakened tests is a failure.
- **Security and invariants**: Do not delete or weaken authentication, authorization, input validation, rate limits, concurrency locks, security boundaries, or data-integrity guards. A pass on the normal path does not justify removal of a guard.
- **Persisted data and external contracts**: Do not drop persisted database tables or columns without explicit human approval. Do not rewrite applied migrations or break public API or wire contracts without explicit human approval. In Hardcore Mode, report these items and propose an expand-and-contract migration plan.
- **Stable state and rollback**: Do not proceed while a build, test suite, or app fails. Roll back the last batch immediately if any check fails.

## Root-Cause and Anti-Slop Discipline

- **Fix root causes, not symptoms**: Do not add timers, special-case flags, retries, defensive fallbacks, or comment-justified workarounds to hide symptoms. Identify the true cause of the defect. Build a structural fix (one source of truth, a clear boundary, or a clean module), even with extra effort. Net system complexity must decrease. Add a new module or boundary only when it removes larger complexity or stops an entire class of failure.
- **Check history for failed partial fixes**: Inspect closed issues, pull requests, and git history (`gh issue list --state closed`, `gh pr list`, `git log`) when available. Find repeated patterns where earlier partial fixes failed. Use that evidence to justify a structural fix.
- **Remove AI slop**: The repository and its outputs are the primary input for future agents and engineers. Any leftover hack, deprecated pattern, verbose terminal dump, or unused boilerplate spreads by copy. Remove old bad patterns completely after replacement. Do not write comments to excuse a workaround. Keep final code and output minimal, clear, and easy for people to read and maintain.
- **Enforce in code, not prose (Step 5 only)**: First, design APIs and architecture so invalid states cannot occur. Add deterministic checks only in Step 5 for defects with proven recurrence. Use types, compiler rules, behavioral tests, and lint or boundary checks with root-cause error messages. Do not invent speculative rules during clean refactors. Use prose only for human judgment.

## Preflight and Safety Protocol

Complete these steps before the first edit:

1. **Check git state**: Run `git status`. If the work tree has uncommitted changes, do not run destructive git rollbacks (`checkout -- .`, `reset --hard`). Ask the user to commit or stash first, or limit edits strictly to your own diff. Create a clean checkpoint (branch or commit per batch) for atomic rollback.
2. **Verify the baseline**: Run tests, type checks, build, and local app startup (for runnable apps) before any deletion. Record the baseline. Do not confuse prior failures with new regressions.

## Mechanical Evidence and Order-of-Magnitude Audit (10x to 100x)

Do not rely only on visual inspection.
Do not settle for 5% adjustments when a **10x to 100x** improvement is possible.
Measure objective baselines across every axis that applies to the project:

- **Code and dependencies**: Run dead-code and unused-export tools (`knip`, `ts-prune`, `vulture`, or equivalent). Measure the largest files by LOC, unused dependencies, and symbol caller counts. Check dynamic and external callers before you mark zero static callers as dead code. Inspect reflection, dynamic imports, framework conventions, CLI or SDK exports, webhooks, crons, CI/CD, and infra entrypoints.
- **CI, build, and test time**: Measure workflow and job durations, duplicate matrix or sequential steps, cold caches, compile bottlenecks, and slow test setup.
- **Runtime speed and efficiency**: Measure hot-path latency, CPU and memory waste, duplicate I/O, N+1 calls, and unneeded serialization.
- **Disk, bundle, and artifact size**: Measure dependency trees, build outputs, Docker image layers, dead assets, and oversized caches.
- **Terminal, log, and prose bloat (AI slop)**: Measure verbose CLI output, log spam, long error dumps, and bloated docs or comments that hide signal.
- **Entropy hotspots and change history**: Rank the most modified files and folders, fix and revert counts, and files that always change together. Inspect merged PRs and closed issues (`git log --name-only`, `git log --grep="fix\|revert"`, `gh pr list --state merged`, `gh issue list --state closed`). Cross high churn with file size and complexity. Prioritize cuts and root-cause fixes at maximum-entropy hotspots.

## Preservation Criteria

Keep essential complexity required for scalability, maintainability, resilience, compensation, security, observability, and data integrity.
Choose the simplest mechanism that preserves both the property and human clarity.
Document all trade-offs.

## Live Verification on Localhost

Use this procedure for any runnable app (web, API, CLI server, or service):

1. **Check side effects**: Verify that `.env` and config files do not point to production databases, billing, email, or external write APIs.
2. **Start the app**: Select a free port and start the app with the standard project command.
3. **Confirm liveness**: Verify that the process responds to a health check, root endpoint, or smoke request.
4. **Verify each batch**: After each major batch, restart or re-check the app. Exercise critical functional paths through direct requests or test clients, and use a browser when a UI exists.
5. **Roll back on failure**: If any check fails, roll back the last batch immediately to the previous checkpoint. Record the failure, restore the minimum required code, and continue or stop.
6. **Handle boot blockers**: If external services or absent secrets block local startup, document the exact blocker. Fall back to tests, type checks, and build, or ask the user. Do not loop.
7. **Stop the process**: Terminate the local server process when verification finishes so no orphan process stays active.

For pure libraries or non-runnable targets, verify with the test suite, type checks, and build.

## The 5 Steps (Strict Order)

1. **Question requirements**: Challenge each requirement and trace it to a named owner or real human need. Measure the gap between the baseline and a **10x to 100x** first-principles target. In Hardcore Mode, infer owners from evidence and list challenged assumptions in the report.
2. **Delete**: Remove whole modules, layers, flags, redundant CI jobs, dead artifacts, and terminal or prose slop with mechanical evidence. Evaluate dependencies in shared-subtree cohorts. Verify on the resolved dependency graph, bundle, or artifact that removed items are gone, not kept transitively. Treat Musk's ~10% add-back rate as a diagnostic signal, not a quota for reckless cuts.
3. **Simplify and optimize what stays**: Fix structural root causes instead of workarounds. Collapse indirection, flatten call paths, prefer simple data, and remove deprecated patterns so they cannot spread. Keep features and code easier for people to use, maintain, and debug with fewer errors. Add a new module only when net complexity decreases and stops a class of complexity or repeated failure.
4. **Accelerate**: Improve speed, efficiency, and signal-to-noise by orders of magnitude only after Steps 1 to 3. Split fast dev and CI profiles from release profiles. Remove unneeded LTO, debug symbols, and rebuilds; enable `cancel-in-progress`, fast linkers, and caches; optimize measured dev bottlenecks. Wrap noisy runners as *summary-first*: write full logs to a file, and print short summaries and failures to stdout.
5. **Automate**: Convert proven repeated defects into deterministic checks only after Steps 1 to 4. Use types, behavioral tests, CI gates, and lint or boundary rules with root-cause error messages. Lock major cuts with **bidirectional budget ratchets**: fail on regression and require a lower limit after improvement. Skip new rules when no repeated defect or major cut exists.

## Output

Write a Markdown report with these items:

- Scope, mode, and **10x to 100x** first-principles target.
- Preflight and baseline status.
- Mechanical evidence across audited axes, including the **entropy hotspot ranking** and repeated patterns from closed issues, PRs, and git history.
- Ranked **10x to 100x** actions (baseline, first-principles limit, concrete step, and how it makes work easier for people).
- Questioned requirements, deletion log, and add-back ratio.
- Structural root-cause fixes, deterministic checks, and budget ratchets added.
- Before-and-after metrics (LOC, CI/build/test time, runtime, disk/bundle size, terminal/prose output, maintainability, and error reduction).
- Residual risks, including deferred database or contract cuts.
- Verification results (tests, build, localhost port, live checks, and process teardown confirmation).
