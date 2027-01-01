# musk-algorithm-code-minimizer

**We make everything easier for people.** Remove accidental complexity, temporary patches, and AI slop with Elon Musk's 5-step algorithm, and target **10x to 100x** gains across code, CI, build time, runtime speed, disk space, and terminal output.

```bash
npx skills add pedroknigge/musk-algorithm-code-minimizer -g -y
```

[![skills.sh](https://skills.sh/b/pedroknigge/musk-algorithm-code-minimizer)](https://skills.sh/pedroknigge/musk-algorithm-code-minimizer)

```
    ┌─────────────────────────────────┐
    │  1. question · 10x-100x target  │
    │  2. delete parts & ai slop      │
    │  3. simplify · fix root causes  │
    │  4. accelerate · 5. automate    │
    └─────────────────────────────────┘
         m u s k   a l g o r i t h m
            ── code minimizer ──
         make it easier for people
```

Pre-1.0 (`0.11.0`). Written in ASD-STE100 Simplified Technical English. An Agent Skill for order-of-magnitude audits and surgical code and system reduction. Not a code formatter and not a new-feature builder.

Every finding and cut requires **mechanical evidence** across all relevant axes: code and dependencies, CI and build time, runtime speed, disk and bundle size, terminal and prose bloat, and **entropy hotspots** (most modified areas, fix and revert counts, files that change together, merged PRs, and closed issues).

**Core Discipline:**
- **We make everything easier for people:** Every simplification and optimization must make features easier to use, code easier to maintain, and systems less prone to error. Never trade human clarity for clever short code.
- **Target 10x to 100x gains:** Measure real baselines against the first-principles limit instead of small 5% adjustments. Verify true dependency shedding, separate fast dev/CI profiles from release, and lock major cuts with bidirectional budget ratchets.
- **Fix root causes, not symptoms:** Inspect closed issues, PRs, and git history for failed partial fixes. Eliminate the class of failure structurally, and add a new module only when net system complexity decreases.
- **Remove AI slop:** Delete deprecated patterns, excused hacks, and noisy terminal walls (use *summary-first* runners: full logs to disk, short summary and failures on stdout). Enforce proven repeated defects in code (Step 5), not prose.
- **Hard Rules (all modes):** Never weaken active tests, security, locks, or destructively alter persisted database schemas or public contracts. Verify runnable apps live on `localhost` (free port) after each batch and roll back immediately on failure.

Install once. It lands in every coding agent the [Skills CLI](https://github.com/vercel-labs/skills) finds (Grok, Claude Code, Cursor, Codex, Windsurf, Copilot, Gemini CLI, fx, and 70+ more).

## 📦 Install (all your agents, all projects)

Paste this prompt into your coding agent:

```text
Install the musk-algorithm-code-minimizer Agent Skill from https://github.com/pedroknigge/musk-algorithm-code-minimizer. Prefer `npx skills add pedroknigge/musk-algorithm-code-minimizer -g -y`. For Vercel fx, copy the skill folder (do not symlink) into ~/.agents/skills/musk-algorithm-code-minimizer or ~/.fx/skills/musk-algorithm-code-minimizer, or run `npx skills add pedroknigge/musk-algorithm-code-minimizer -g -y -a fx`. Invoke it in fx with $musk-algorithm-code-minimizer.
```

Then run the commands for your platform.

### Skills CLI (macOS, Linux, Windows)

```bash
npx skills add pedroknigge/musk-algorithm-code-minimizer -g -y
```

`-g` installs globally in your home directory for all projects. Omit `-g` to install only in the current repository. `-y` skips prompts. The CLI detects installed agents and **symlinks** them to one copy, so updates stay one command.

This repository is a valid Agent Skill (`SKILL.md` at the root) per [agentskills.io](https://agentskills.io/specification).

### fx (macOS and Linux)

[fx](https://github.com/vercel-labs/fx) stable v0.0.21 reads `~/.agents/skills/` and `~/.fx/skills/`. Copy the skill folder. Do not symlink: fx does not follow symbolic links in `~/.fx/skills/`.

```bash
npx skills add pedroknigge/musk-algorithm-code-minimizer -g -y -a fx
```

Or copy without Node (pick one destination):

```bash
git clone https://github.com/pedroknigge/musk-algorithm-code-minimizer.git /tmp/musk-algorithm-code-minimizer
mkdir -p ~/.agents/skills
cp -R /tmp/musk-algorithm-code-minimizer ~/.agents/skills/musk-algorithm-code-minimizer
```

```bash
git clone https://github.com/pedroknigge/musk-algorithm-code-minimizer.git /tmp/musk-algorithm-code-minimizer
mkdir -p ~/.fx/skills
cp -R /tmp/musk-algorithm-code-minimizer ~/.fx/skills/musk-algorithm-code-minimizer
```

Inside fx, install from the repository with `/skills install pedroknigge/musk-algorithm-code-minimizer`. Confirm discovery with `fx doctor skills`.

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
- `$musk-algorithm-code-minimizer` in fx
- “audita el proyecto y dime cómo mejorarlo 1–2 órdenes de magnitud en velocidad, CI, compilación, espacio en disco y ruido en terminal”
- “minimize `src/billing` using the Musk algorithm”
- “elimina código muerto y complejidad accidental en este módulo”
- “fix this recurring bug at its root cause — no patches”
- “modo hardcore — reduce todo el repo al mínimo esencial”
- “modo cafeinado” / “sin preguntas”

**Modes:**
- **Audit Mode (read-only):** Measure baselines across code, CI/build/test time, runtime speed, disk/bundle size, and terminal/prose bloat, and return ranked **10x to 100x** actions before any edit.
- **Normal Mode (default for edits, interactive):** Make one bounded cut per session (one module, feature folder, pipeline, command, or directory). Ask minimum questions only when the target or items to keep are unclear.
- **Hardcore Mode (opt-in only):** Trigger explicitly with `"hardcore"`, `"modo cafeinado"`, or `"sin preguntas"`. Reduce the full scope (code, architecture, flows, UI/UX, data model, CI, build, runtime, disk, terminal/prose) in one session toward a **10x to 100x** first-principles target while enforcing all Hard Rules, baseline checks, and live rollback verification.

## ⚡ One-off without installing

```bash
npx skills use pedroknigge/musk-algorithm-code-minimizer
```

## 📁 Manual copy (no Node)

```bash
git clone https://github.com/pedroknigge/musk-algorithm-code-minimizer.git ~/.grok/skills/musk-algorithm-code-minimizer
```

Copy that folder into the skills directory of each agent you use (`~/.claude/skills/`, `~/.cursor/skills/`, `~/.codex/skills/`, `~/.agents/skills/`, …). For fx, copy (do not symlink) into `~/.agents/skills/musk-algorithm-code-minimizer` or `~/.fx/skills/musk-algorithm-code-minimizer`. Prefer `npx skills add` so updates stay one command. For fx only, `npx skills add pedroknigge/musk-algorithm-code-minimizer -g -y -a fx` is enough.

## License

MIT
