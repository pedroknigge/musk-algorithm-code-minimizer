# musk-algorithm-code-minimizer

**Eliminate accidental complexity, band-aid patches, and AI slop down to first-principles essence** — using Elon Musk's 5-step algorithm, root-cause engineering, mechanical evidence, live verification, and automatic rollback.

```bash
npx skills add pedroknigge/musk-algorithm-code-minimizer -g -y
```

[![skills.sh](https://skills.sh/b/pedroknigge/musk-algorithm-code-minimizer)](https://skills.sh/pedroknigge/musk-algorithm-code-minimizer)

```
    ┌─────────────────────────────────┐
    │  1. question every requirement  │
    │  2. delete the part or process  │
    │  3. simplify · fix root causes  │
    │  4. accelerate · 5. automate    │
    └─────────────────────────────────┘
         m u s k   a l g o r i t h m
            ── code minimizer ──
           the best part is no part
```

Pre-1.0 (`0.9.0`). An Agent Skill for surgical code and architecture reduction. Not a blind formatter and not a greenfield feature builder.

Every change requires **mechanical evidence** (dead-code tools, LOC, unused deps, git churn, closed issues/PRs for recurring failed patches, caller counts + dynamic/external entrypoint checks) and a clean git baseline before touching a single line.

**Core Discipline:**
- **Root-cause over band-aids:** Understand the real nature of recurring issues (checking closed issues/PRs and git history) and eliminate the entire class of failure structurally — even if it takes a cleaner module or boundary — instead of piling on workarounds.
- **Zero AI slop (less is more):** Purge deprecated patterns and comment-excused hacks so future agents don't copy them as house style. Prefer enforceable design, types, and lint/boundary checks over prose rules.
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
- “minimize `src/billing` using the Musk algorithm”
- “elimina código muerto y complejidad accidental en este módulo”
- “fix this recurring bug at its root cause — no patches”
- “modo hardcore — reduce todo el repo al mínimo esencial”
- “modo cafeinado” / “sin preguntas”

**Modes:**
- **Normal Mode (default, interactive):** One bounded cut per session (a single module, feature folder, command, or directory). Asks minimum questions only when the target or must-keeps are unclear.
- **Hardcore Mode (opt-in only):** Trigger explicitly with `"hardcore"`, `"modo cafeinado"`, or `"sin preguntas"`. Unlocks the full scope (code, architecture, flows, UI/UX, data model) in one session with an aggressively ambitious first-principles reduction target — while still enforcing all Hard Rules, baseline checks, and live verification with rollback.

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
