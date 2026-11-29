# musk-algorithm-code-minimizer

**Eliminate accidental complexity, band-aid patches, and AI slop — chasing 1–2 orders of magnitude (10x–100x) gains** across code, CI/build times, runtime speed, disk/bundle footprint, and terminal/prose bloat using Elon Musk's 5-step algorithm.

```bash
npx skills add pedroknigge/musk-algorithm-code-minimizer -g -y
```

[![skills.sh](https://skills.sh/b/pedroknigge/musk-algorithm-code-minimizer)](https://skills.sh/pedroknigge/musk-algorithm-code-minimizer)

```
    ┌─────────────────────────────────┐
    │  1. question · 10x–100x target  │
    │  2. delete parts & ai slop      │
    │  3. simplify · fix root causes  │
    │  4. accelerate · 5. automate    │
    └─────────────────────────────────┘
         m u s k   a l g o r i t h m
            ── code minimizer ──
           the best part is no part
```

Pre-1.0 (`0.10.2`). An Agent Skill for order-of-magnitude audits and surgical code/system reduction. Not a blind formatter and not a greenfield feature builder.

Every finding and cut requires **mechanical evidence** across every relevant axis — code/deps, CI & build/compilation times, runtime speed & efficiency, disk/bundle/artifact size, terminal/log/prose AI slop, and **entropy hotspots** (most-modified areas, fix/revert density, temporal coupling, merged PRs, and closed issues) — backed by a clean git baseline before touching a single line.

**Core Discipline:**
- **Think in orders of magnitude (10x–100x):** Measure real baselines vs. the first-principles limit instead of settling for 5% micro-tweaks. Verify real dependency/bundle shedding, split fast dev/CI profiles from release, and lock major cuts behind bidirectional budget ratchets so bloat cannot silently grow back.
- **Root-cause over band-aids:** Mine closed issues/PRs and git history for recurring failed patches and eliminate the entire class of failure structurally — only introducing a new module/boundary when **net system complexity strictly decreases**.
- **Zero AI slop (less is more):** Purge deprecated patterns, comment-excused hacks, and noisy terminal/log walls (preferring *summary-first* runners: full logs to disk, concise summary + failures on stdout). Enforce proven recurring failures in code/checks (Step 5), not prose.
- **Hard Rules (never broken in any mode):** Never weaken surviving tests, security/auth/locks, or destructively alter persisted DB schemas/public contracts. Verify runnable apps live on `localhost` (free port) after each batch and roll back immediately on any failure.

Install once. It lands in every coding agent the [Skills CLI](https://github.com/vercel-labs/skills) finds (Grok, Claude Code, Cursor, Codex, Windsurf, Copilot, Gemini CLI, and 70+ more).

## 📦 Install (all your agents, all projects)

```bash
npx skills add pedroknigge/musk-algorithm-code-minimizer -g -y
```

`-g` = global (home directory, every project). Omit it to install only in the current repo. `-y` skips prompts. The CLI auto-detects installed agents and **symlinks** them to one copy, so updates are a single pull.

This repo is a valid Agent Skill (`SKILL.md` at the root) per [agentskills.io](https://agentskills.io/specification).

## 🔄 Update

```bash
npx skills update musk-algorithm-code-minimizer -g -y
```

Or update every installed skill:

```bash
npx skills update -g -y
```

## 🧭 Use

In any supported agent:

- `/musk-algorithm-code-minimizer`
- “audita el proyecto y dime cómo mejorarlo 1–2 órdenes de magnitud en velocidad, CI, compilación, espacio en disco y ruido en terminal”
- “minimize `src/billing` using the Musk algorithm”
- “elimina código muerto y complejidad accidental en este módulo”
- “fix this recurring bug at its root cause — no patches”
- “modo hardcore — reduce todo el repo al mínimo esencial”
- “modo cafeinado” / “sin preguntas”

**Modes:**
- **Audit Mode (read-only):** Measure baselines across code, CI/build/test times, runtime speed, disk/bundle size, and terminal/prose slop, and return ranked **10x–100x** levers before editing.
- **Normal Mode (default when editing, interactive):** One bounded cut per session (a single module, feature folder, pipeline, command, or directory). Asks minimum questions only when the target or must-keeps are unclear.
- **Hardcore Mode (opt-in only):** Trigger explicitly with `"hardcore"`, `"modo cafeinado"`, or `"sin preguntas"`. Unlocks the full scope (code, architecture, flows, UI/UX, data model, CI/build, runtime, disk, terminal/prose) in one session chasing **10x–100x** first-principles reduction — while still enforcing all Hard Rules, baseline checks, and live verification with rollback.

## ⚡ One-off without installing

```bash
npx skills use pedroknigge/musk-algorithm-code-minimizer
```

## 📁 Manual copy (no Node)

```bash
git clone https://github.com/pedroknigge/musk-algorithm-code-minimizer.git ~/.grok/skills/musk-algorithm-code-minimizer
```

Symlink or copy that folder into the skills directory of each agent you use (`~/.claude/skills/`, `~/.cursor/skills/`, `~/.codex/skills/`, `~/.agents/skills/`, …). Prefer `npx skills add` so updates stay one command.

## License

MIT
