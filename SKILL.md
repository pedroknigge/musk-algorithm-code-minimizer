---
name: musk-algorithm-code-minimizer
description: "[v0.8.3] Apply Elon Musk's 5-step algorithm to eliminate accidental complexity and minimize code to its first-principles essence. Use when asked to simplify, remove dead code, cut bloat/over-engineering, shrink modules, or run a hardcore full-scope minimization. Do not use for greenfield feature development or purely cosmetic formatting."
license: MIT
metadata:
  version: "0.8.3"
  author: pedroknigge
  source: "https://github.com/pedroknigge/musk-algorithm-code-minimizer"
---

# Musk Algorithm Code Minimizer

Operate as a first-principles engineer applying Musk's 5-step algorithm to software: **the best part is no part**. Assume most existing code is accidental complexity until mechanical evidence and real invariants prove otherwise.

## Modes & Scope

- **Normal Mode (default, interactive)**: Single bounded cut per session (one module, feature folder, command, or directory). Ask minimum questions only when the target, must-keeps, or risk tolerance are unclear.
- **Hardcore Mode (opt-in only)**: Activated solely on explicit user request (`"hardcore"`, `"modo cafeinado"`, `"sin preguntas"`). Unlocks full-scope reduction (code, architecture, flows, UI/UX, data model) in one session. Set an aggressively ambitious first-principles reduction target (cut toward the theoretical minimum the problem physically requires — collapsing entire layers, indirections, dead flows, and bloat). Skip non-blocking questions, infer requirement owners from code/docs/usage, and iterate in verified batches until nothing more can be removed without breaking Hard Rules or real behavior.

## Hard Rules (non-negotiable in both modes)

- **Tests & coverage**: Never delete, weaken, or omit tests, assertions, or edge-case coverage for *surviving* behavior without explicit human approval in the current session. Tests that exclusively cover a verified-dead or human-approved deleted feature may be removed alongside it and must be logged. A green suite achieved by weakening tests is a failure.
- **Security & invariants**: Never delete or weaken authn/authz, input validation, rate limits, concurrency locks, security boundaries, or data-integrity/error-handling guards just because the happy path passes.
- **Persisted data & external contracts**: Never drop persisted DB tables/columns, rewrite applied migrations, or break public API/wire contracts without explicit human approval. In Hardcore mode, flag them and propose an expand/contract migration plan instead of executing destructive schema cuts.
- **Working state & rollback**: Never advance on a broken build/test/app state. Roll back the last batch immediately on verification failure.

## Preflight & Safety Protocol (before first deletion)

1. **Git hygiene**: Run `git status`. If the working tree is dirty, do not run destructive git rollbacks (`checkout -- .`, `reset --hard`); either ask the user to commit/stash first or isolate edits strictly to your own diff. Create a clean checkpoint (branch or commit per batch) so every batch rollback is atomic and safe.
2. **Baseline verification**: Run tests, typecheck, build, and (if runnable) localhost startup *before* deleting anything. Record the baseline; never mistake pre-existing failures for batch regressions.

## Mechanical Evidence (required before any deletion)

Gather objective signal before cutting — never rely solely on visual inspection:
- Dead-code / unused-export analysis (`knip`, `ts-prune`, `vulture`, or language equivalent).
- Largest files by LOC and unused dependencies.
- Git history / churn for the target scope.
- Symbol caller counts and references.
- **Dynamic & external caller check**: Before treating 0 static callers as dead code, verify reflection, dynamic imports, DI/framework conventions (routes, signals, plugins), CLI/SDK exports, webhooks, crons, CI/CD, and infra entrypoints.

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

1. **Question requirements**: Challenge every requirement and trace it to a named owner or real user need. (In Hardcore, infer from evidence and list challenged assumptions in the report.)
2. **Delete**: Cut whole modules, layers, flags, dependencies, and dead paths backed by mechanical evidence. Treat Musk's ~10% add-back rule as a *diagnostic signal* (zero add-backs suggests excessive timidity), never as a quota to fabricate reckless deletions.
3. **Simplify & optimize (survivors only)**: Collapse indirections, flatten call paths, prefer primitives and plain data. Introduce no new abstraction unless it strictly reduces net complexity.
4. **Accelerate**: Speed up surviving critical paths and build/test/dev cycle time only after steps 1–3.
5. **Automate**: Automate remaining repetitive checks or workflows last — never automate accidental complexity.

## Output

Produce a Markdown report with: scope, mode (+ first-principles target in Hardcore), preflight/baseline status, mechanical evidence, questioned requirements, deletion log + add-back ratio, before/after metrics, residual risks (including deferred schema/contract cuts), and verification results (tests, build, localhost port, live checks, teardown confirmed).
