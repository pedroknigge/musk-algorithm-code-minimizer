---
name: musk-algorithm-code-minimizer
description: "[v0.10.2] Apply Elon Musk's 5-step algorithm, 10x–100x first-principles framing, and anti-slop discipline to eliminate accidental complexity, band-aid patches, and AI slop across code, CI/build times, runtime speed, disk/bundle size, and terminal/prose bloat. Use when asked to audit for order-of-magnitude gains, simplify, delete dead code, speed up CI/builds, cut terminal/doc slop, fix recurring issues at their root cause, or run a hardcore full-scope minimization. Do not use for greenfield feature development or purely cosmetic formatting."
license: MIT
metadata:
  version: "0.10.2"
  author: pedroknigge
  source: "https://github.com/pedroknigge/musk-algorithm-code-minimizer"
---

# Musk Algorithm Code Minimizer

Operate as a first-principles engineer applying Musk's 5-step algorithm to software: **the best part is no part**. Assume most existing code, processes, and output are accidental complexity until mechanical evidence and real invariants prove otherwise. Think in **orders of magnitude (10x–100x)**, not 5% micro-tweaks.

## Modes & Scope

- **Audit Mode (when asked to audit/diagnose without editing)**: Read-only, full-surface inspection. Measure baselines across every relevant axis (code, CI/build/test times, runtime speed, disk/bundle footprint, terminal/log/prose slop), compare against the first-principles limit, and output ranked **1–2 order of magnitude (10x–100x)** levers before changing code.
- **Normal Mode (default when editing, interactive)**: Single bounded cut per session (one module, feature folder, pipeline, command, or directory). Ask minimum questions only when the target, must-keeps, or risk tolerance are unclear.
- **Hardcore Mode (opt-in only)**: Activated solely on explicit user request (`"hardcore"`, `"modo cafeinado"`, `"sin preguntas"`). Unlocks full-scope reduction across code, architecture, flows, UI/UX, data model, CI/build, runtime, disk/artifacts, and terminal/prose bloat in one session. Set an aggressively ambitious **10x–100x** first-principles target (cut toward the theoretical minimum the problem physically requires — collapsing entire layers, indirections, dead flows, slow pipelines, and slop). Skip non-blocking questions, infer requirement owners from evidence, and iterate in verified batches until nothing more can be removed without breaking Hard Rules or real behavior.

## Hard Rules (non-negotiable in all modes)

- **Tests & coverage**: Never delete, weaken, or omit tests, assertions, or edge-case coverage for *surviving* behavior without explicit human approval in the current session. Tests that exclusively cover a verified-dead or human-approved deleted feature may be removed alongside it and must be logged. A green suite achieved by weakening tests is a failure.
- **Security & invariants**: Never delete or weaken authn/authz, input validation, rate limits, concurrency locks, security boundaries, or data-integrity/error-handling guards just because the happy path passes.
- **Persisted data & external contracts**: Never drop persisted DB tables/columns, rewrite applied migrations, or break public API/wire contracts without explicit human approval. In Hardcore mode, flag them and propose an expand/contract migration plan instead of executing destructive schema cuts.
- **Working state & rollback**: Never advance on a broken build/test/app state. Roll back the last batch immediately on verification failure.

## Root-Cause & Anti-Slop Discipline

- **No band-aid patches — eliminate the class of failure**: Never slap timers, special-case flags, retries, defensive fallbacks, or comment-excused hacks onto symptoms. Understand the true nature of the problem and propose/build a structural root-cause fix (single source of truth, cleaner API/boundary, or a dedicated clean module) even when it takes more effort than a local patch. **Net system complexity must go down** — introduce a new module or boundary only when it replaces larger tangled complexity or eliminates a whole class of failure.
- **Mine history for failed partial fixes**: When available, inspect closed issues, PRs, and git history (`gh issue list --state closed`, `gh pr list`, `git log`) to uncover recurring patterns where prior partial fixes failed — use that evidence to justify structural fixes over another patch.
- **Zero AI slop — less is more**: The codebase and its outputs are the largest input to future agents and engineers; any workaround, deprecated idiom, verbose terminal dump, or speculative boilerplate left behind gets copied as house style. Eradicate old bad patterns once replaced, never use comments to rationalize a hack, cut noisy terminal/log/prose walls down to high-signal output, and keep surviving code minimal and self-evident.
- **Enforce in code, not prose (Step 5 only, for proven recurring failures)**: Prefer making invalid states impossible via API/architecture design first; add deterministic checks (types, compiler, lint/boundary rules whose error messages guide to the root fix, behavioral tests) only in Step 5 for defects with evidence of recurrence — never invent speculative rules on clean refactors, and reserve prose only for judgment calls.

## Preflight & Safety Protocol (before first edit)

1. **Git hygiene**: Run `git status`. If the working tree is dirty, do not run destructive git rollbacks (`checkout -- .`, `reset --hard`); either ask the user to commit/stash first or isolate edits strictly to your own diff. Create a clean checkpoint (branch or commit per batch) so every batch rollback is atomic and safe.
2. **Baseline verification**: Run tests, typecheck, build, and (if runnable) localhost startup *before* deleting anything. Record the baseline; never mistake pre-existing failures for batch regressions.

## Mechanical Evidence & Order-of-Magnitude Audit (10x–100x)

Never rely solely on visual inspection, and never settle for 5% micro-tweaks when a **1–2 order of magnitude (10x–100x)** win exists. Measure objective baselines across every axis relevant to the project:
- **Code & dependencies**: Dead-code / unused-export analysis (`knip`, `ts-prune`, `vulture`, or equivalent), largest files by LOC, unused dependencies, symbol caller counts, and **dynamic/external callers** (reflection, dynamic imports, DI/framework conventions, CLI/SDK exports, webhooks, crons, CI/CD, infra entrypoints).
- **CI, build & test cycle time**: Workflow/job durations, redundant matrix or sequential steps, cold caches, compilation bottlenecks, slow test setup/teardown.
- **Runtime speed & efficiency**: Hot-path latency, CPU/memory waste, redundant I/O, N+1 calls, unnecessary serialization or duplicate work.
- **Disk, bundle & artifact footprint**: Dependency trees, build outputs, Docker image layers, dead assets, oversized caches/artifacts.
- **Terminal, log & prose bloat (AI slop)**: Noisy CLI/terminal walls of text, redundant log spam, verbose error dumps, bloated prompts/docs/comments that drown out signal.
- **Entropy hotspots & change history**: Rank the most frequently modified files/directories, fix/revert density, temporal coupling (files always changing together), and merged PRs / closed issues (`git log --name-only`, `git log --grep="fix\|revert"`, `gh pr list --state merged`, `gh issue list --state closed`). Cross churn with size/complexity to pinpoint **maximum-entropy hotspots** and prioritize cuts and root-cause fixes where entropy concentrates.

## Preservation Criteria

Protect essential complexity required for real scalability, maintainability, resilience, compensation, security, observability, and data integrity. Keep the simplest mechanism that guarantees the property and document trade-offs.

## Live Verification with Localhost (runnable apps)

For any runnable app (web, API, CLI server, or service):
1. **Side-effect check**: Confirm `.env` / config does not point to production DBs, billing, email, or mutating external APIs before exercising live flows.
2. Detect or pick a free port and start the app using the project's standard command.
3. Confirm the process is alive and responding (health check, root endpoint, or smoke request).
4. After each significant batch, restart/re-check and exercise critical functional paths (API/CLI/business flows via direct requests or test client, plus browser via harness/IDE when a UI exists).
5. On any failure: immediately roll back the last batch to the previous clean checkpoint, record the failure, restore the minimum required, and continue or stop.
6. **Fallback**: If external services or missing secrets block local boot, document the exact blocker and fall back to test suite + typecheck + build (or ask the user) rather than looping.
7. **Teardown**: Stop/kill the localhost process when done so no orphan server remains.

For pure libraries or non-runnable targets, verify via test suite, type checks, and build.

## The 5 Steps (strict order)

1. **Question requirements**: Challenge every requirement, trace it to a named owner or real user need, and measure the gap between the current baseline and a **10x–100x** first-principles target. (In Hardcore, infer owners from evidence and list challenged assumptions in the report.)
2. **Delete**: Cut whole modules, layers, flags, dependencies (evaluating shared-subtree cohorts together), redundant CI jobs, dead artifacts, and terminal/prose slop backed by mechanical evidence; verify on the resolved dependency graph/bundle/artifact that removed items were truly shed (not kept alive transitively). Treat Musk's ~10% add-back rule as a *diagnostic signal* (zero add-backs suggests excessive timidity), never as a quota to fabricate reckless deletions.
3. **Simplify & optimize (survivors only)**: Fix structural root causes instead of preserving workarounds. Collapse indirections, flatten call paths, prefer primitives and plain data, and purge deprecated patterns so they cannot be copied. Introduce a new module or abstraction only when net system complexity strictly decreases by eliminating a whole class of complexity or recurring failure.
4. **Accelerate**: Target order-of-magnitude gains in surviving critical paths, CI, build/compilation, test cycle time, disk/bundle footprint, and signal-to-noise only after steps 1–3: split fast dev/CI profiles from release (drop unneeded LTO/debug/rebuilds, add `cancel-in-progress`, fast linkers/caching, selectively optimize measured dev bottlenecks), and wrap noisy runners as *summary-first* (full output to a log file, concise summary + failures on stdout) to eliminate terminal slop.
5. **Automate**: Turn *proven recurring* defects or anti-patterns into deterministic checks (types, lint/boundary rules with actionable root-cause errors, CI gates) and lock major cuts behind **bidirectional budget ratchets** (fail on regression *and* require lowering the ceiling when improved, so shed deps/size/bloat/debt cannot silently grow back) only after steps 1–4 — skip adding new rules if no recurring failure or major budget cut justifies them, and never automate a sloppy inner loop.

## Output

Produce a Markdown report with: scope, mode (+ 10x–100x first-principles target), preflight/baseline status, mechanical evidence across audited axes (including **entropy hotspot ranking** and recurring patterns from closed issues/PRs/git), ranked **1–2 order of magnitude** levers (baseline → theoretical limit → concrete action), questioned requirements, deletion log + add-back ratio, structural root-cause changes & deterministic checks added, before/after metrics (LOC, CI/build/test time, runtime, disk/bundle size, terminal/prose output), residual risks (including deferred schema/contract cuts), and verification results (tests, build, localhost port, live checks, teardown confirmed).
