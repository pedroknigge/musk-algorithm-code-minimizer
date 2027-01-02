# Changelog

## Unreleased

- Follow skill install contract v1: one real copy in `.agents/skills`, a Claude Code adapter symlink, no copies in fx or other harness folders.
- Add vendored `doctor.sh` (`skill-place.sh`) with `doctor`, `doctor --fix`, trash, and restore.
- Rewrite install docs: copy-paste agent prompt first, `npx skills add` without `--copy`, manual clone into `~/.agents/skills` only.

## 0.11.0 - 2026-11-28

- Rewrote `SKILL.md` completely in **ASD-STE100 Simplified Technical English**: short active-voice sentences, imperative instructions, unambiguous vocabulary, and zero idioms or fluff.
- Added **"We make everything easier for people."** as the core first-principles north star: every analysis, feature simplification, and optimization must make the system easier to use, easier to maintain, faster to operate, and less prone to error (explicitly rejecting clever code-golf cuts that hurt human clarity).
- Updated `README.md` to reflect the core principle and ASD-STE100 style.

## 0.10.2 - 2026-11-28

- Integrated four universal optimization patterns (inspired by production practices in `tinyhumansai/openhuman`) directly into Steps 2, 4, and 5 without adding bloat:
  - **Step 2 (`Delete`)**: Evaluate shared-subtree dependency cohorts together and verify on the resolved graph/bundle/artifact that deleted items were truly shed (not kept alive transitively).
  - **Step 4 (`Accelerate`)**: Split fast dev/CI profiles from release (drop unneeded LTO/debug/rebuilds, add `cancel-in-progress`, fast linkers/caching, selectively optimize measured dev bottlenecks) and wrap noisy runners as *summary-first* (full output to log file, concise summary + failures on stdout).
  - **Step 5 (`Automate`)**: Lock major cuts behind **bidirectional budget ratchets** (fail on regression *and* require lowering the ceiling when improved so shed deps/size/bloat/debt cannot silently grow back).

## 0.10.1 - 2026-11-28

- Added **Entropy Hotspot Analysis** to Mechanical Evidence and Output: uses commit frequency, most-modified files/directories, fix/revert density, temporal coupling, merged PRs, and closed issues crossed with size/complexity to mechanically pinpoint maximum-entropy areas and prioritize cuts/root-cause fixes.

## 0.10.0 - 2026-11-28

- Added **Order-of-Magnitude (10x–100x) Framing & Full-Surface Audit**: measure baselines vs. first-principles limits across **code/deps**, **CI/build/compilation/test cycle time**, **runtime speed & efficiency**, **disk/bundle/artifact footprint**, and **terminal/log/prose AI slop** instead of settling for 5% micro-tweaks.
- Added explicit **Audit Mode (read-only)** alongside Normal and Hardcore modes so users can run a full-project 10x–100x diagnosis with ranked levers before executing cuts.
- Expanded `Step 1`, `Step 2`, `Step 4 (Accelerate)`, and `Output` to track multi-axis before/after metrics and ranked 1–2 order of magnitude levers.

## 0.9.1 - 2026-11-28

- Guarded against over-engineering in structural fixes: explicitly required that **net system complexity must strictly decrease** before creating any new module or boundary.
- Scoped deterministic checks/lint rules strictly to **Step 5** and **proven recurring failures** — preventing speculative rule creation during clean refactors.

## 0.9.0 - 2026-11-28

- Added **Root-Cause & Anti-Slop Discipline** (inspired by SpaceXSI's *"All Code Is Slop (Except Mine)"*):
  - Reject band-aid patches (timers, flags, defensive workarounds, comment-excused hacks); diagnose the nature of the failure and fix it structurally (single source of truth, cleaner API/boundary, or a dedicated clean module) even if it requires more effort.
  - Mine closed issues, PRs, and git history/reverts (`gh issue list --state closed`, `gh pr list`, `git log`) to uncover recurring patterns where prior partial fixes failed.
  - Zero AI slop / less is more: purge deprecated patterns so future agents don't copy them as house style, and keep surviving code clean and minimal.
  - Enforce in code, not prose (Trust Pyramid): prioritize design/API boundaries and deterministic checks (types, lint/boundary rules with actionable root-cause errors, behavioral tests) before prose rules — and automate only after removing slop from the inner loop.
- Updated `Output` report schema to include recurring historical patterns and structural/deterministic-check changes.
- Aligned `README.md` with standard public skill documentation format.

## 0.8.3 - 2026-11-27

- Added Preflight & Safety Protocol: check dirty git state, create atomic checkpoints before deleting, and establish a green verification baseline first.
- Protected persisted DB schemas, applied migrations, and public API/wire contracts under Hard Rules (propose expand/contract plans instead of destructive cuts).
- Added dynamic & external caller verification (reflection, framework conventions, webhooks, crons, SDK/CLI exports, CI/CD) to prevent static dead-code false positives.
- Hardened localhost verification: added `.env`/production side-effect guard, explicit fallback when external services block boot, and mandatory process teardown.
- Resolved internal contradictions: aligned to all 5 explicit Musk steps (Question, Delete, Simplify/Optimize, Accelerate, Automate), reframed ~10% add-back as a diagnostic signal rather than a quota, and clarified removal of tests exclusively covering verified-dead/deleted features.
- Sharpened Hardcore Mode around aggressively ambitious first-principles / physics-limit reduction targets while keeping all safety invariants.
- Optimized frontmatter `description` for skill triggering, removed duplicated prose across `SKILL.md`, and cleaned up duplicate install block + Hardcore triggers in `README.md`.

## 0.8.2 - 2026-11-27

- Live verification: launch the application on localhost on a free port for any runnable app (not only UI/UX). Check that the process starts and main functional paths respond. Automatic rollback on failure.
- Hardcore mode explicitly allows full scope in one session. Normal mode keeps single scoped cut.
- Version prefix [v0.8.2] in description.

## 0.8.1 - 2026-11-27

- Hardcore mode allows full scope. Normal mode keeps single scoped cut.

## 0.8.0 - 2026-11-27

- Frozen after audit. Hard rules against deleting tests/security. Mechanical evidence required. Single scoped cut (later adjusted). README drift fixed.

## 0.7.1 - 2026-11-27

- Hardcore Mode opt-in only. Localhost + browser verification with rollback.

## 0.7.0 - 2026-11-27

- Hardcore as default when context clear. Scope expansion.

## 0.6.0 - 2026-11-27

- Version in description. Explicit Hardcore mode.

## 0.5.0 - 2026-11-27

- Data model in scope.

## 0.4.0 - 2026-11-27

- Architecture, feature flows, UI/UX in scope.

## 0.3.0 - 2026-11-27

- Preservation criteria added.

## 0.2.0 - 2026-11-27

- Interactive Phase 0.

## 0.1.0 - 2026-11-27

- Initial release.
