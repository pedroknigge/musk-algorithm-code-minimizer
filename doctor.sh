#!/usr/bin/env bash
# skill-place.sh
# contract: skill-install-contract-v1
# sha256: f8cff3da187c6f6295ef8b01a2a64a2cdec65321c1613132ce67dbe77e3dc53c
# Vendored shared placement module. Verbs: install, cleanup_legacy, doctor, uninstall.
# Body starts after the SHA256_BODY marker.
# SHA256_BODY
set -euo pipefail

SKILL_NAME="musk-algorithm-code-minimizer"
CONTRACT_VERSION="skill-install-contract-v1"

SCRIPT_PATH="${BASH_SOURCE[0]}"
SCRIPT_DIR="$(cd "$(dirname "$SCRIPT_PATH")" && pwd)"

VERB=""
SCOPE="global"
SCOPE_ROOT=""
JSON=0
FIX=0
HELP=0

usage() {
  cat <<'EOF'
Usage: doctor.sh [install|cleanup_legacy|doctor|uninstall] [options]

Place one real copy of this skill in .agents/skills and keep harness folders clean.

Verbs:
  doctor           Scan skill roots (default). Dry run unless --fix.
  install          Copy this skill to the canonical folder, add the Claude adapter, clean legacy copies.
  cleanup_legacy   Move owned legacy copies and leftover links to trash.
  uninstall        Move owned copies and the Claude adapter to trash.

Options:
  --global         Use the user home (default).
  --project        Use the current directory as the project root.
  --root PATH      Scope root (home for --global, project dir for --project).
  --json           Machine-readable report.
  --fix            With doctor: move owned duplicates to trash and create the Claude adapter.
  -h, --help       Show this help.

Exit codes: 0 clean, 1 findings, 2 usage error.
EOF
}

die_usage() {
  echo "doctor.sh: $*" >&2
  usage >&2
  exit 2
}

is_windows() {
  case "$(uname -s 2>/dev/null || true)" in
    MINGW*|MSYS*|CYGWIN*|Windows_NT) return 0 ;;
  esac
  [ "${OS:-}" = "Windows_NT" ]
}

abspath() {
  local p="$1"
  if [ -d "$p" ]; then
    (cd "$p" && pwd)
  elif [ -e "$p" ] || [ -L "$p" ]; then
    local d b
    d="$(dirname "$p")"
    b="$(basename "$p")"
    (cd "$d" && printf '%s/%s\n' "$(pwd)" "$b")
  else
    local d b
    d="$(dirname "$p")"
    b="$(basename "$p")"
    if [ -d "$d" ]; then
      (cd "$d" && printf '%s/%s\n' "$(pwd)" "$b")
    else
      printf '%s\n' "$p"
    fi
  fi
}

realpath_safe() {
  local p="$1"
  if command -v realpath >/dev/null 2>&1; then
    realpath "$p" 2>/dev/null || abspath "$p"
  else
    python3 -c 'import os,sys; print(os.path.realpath(sys.argv[1]))' "$p" 2>/dev/null || abspath "$p"
  fi
}

relpath() {
  python3 -c 'import os,sys; print(os.path.relpath(sys.argv[1], sys.argv[2]))' "$1" "$2"
}

path_present() {
  [ -e "$1" ] || [ -L "$1" ]
}

is_link() {
  [ -L "$1" ]
}

is_junction() {
  # Directory junctions are a Windows reparse point. On Unix this is always false.
  return 1
}

is_dir_link() {
  is_link "$1" || is_junction "$1"
}

link_target() {
  if is_link "$1"; then
    readlink "$1"
  else
    printf '\n'
  fi
}

frontmatter_name() {
  local skill_md="$1"
  [ -f "$skill_md" ] || return 1
  awk '
    BEGIN { in_fm=0 }
    NR==1 && $0 ~ /^---[[:space:]]*$/ { in_fm=1; next }
    in_fm && $0 ~ /^---[[:space:]]*$/ { exit }
    in_fm && $0 ~ /^name:[[:space:]]*/ {
      sub(/^name:[[:space:]]*/, "")
      gsub(/^["'\'']|["'\'']$/, "")
      sub(/[[:space:]]+$/, "")
      print
      exit
    }
  ' "$skill_md"
}

skill_owned_dir() {
  local dir="$1"
  local name
  [ -d "$dir" ] || return 1
  is_dir_link "$dir" && return 1
  [ -f "$dir/SKILL.md" ] || return 1
  name="$(frontmatter_name "$dir/SKILL.md" || true)"
  [ "$name" = "$SKILL_NAME" ]
}

canonical_dir() {
  printf '%s/.agents/skills/%s\n' "$SCOPE_ROOT" "$SKILL_NAME"
}

claude_home() {
  if [ "$SCOPE" = "global" ]; then
    if [ -n "${CLAUDE_CONFIG_DIR:-}" ]; then
      printf '%s\n' "$CLAUDE_CONFIG_DIR"
    else
      printf '%s/.claude\n' "$SCOPE_ROOT"
    fi
  else
    printf '%s/.claude\n' "$SCOPE_ROOT"
  fi
}

claude_skills_dir() {
  printf '%s/skills\n' "$(claude_home)"
}

claude_adapter_path() {
  printf '%s/%s\n' "$(claude_skills_dir)" "$SKILL_NAME"
}

agents_skills_dir() {
  printf '%s/.agents/skills\n' "$SCOPE_ROOT"
}

claude_skills_is_canonical_store() {
  local cs as
  cs="$(claude_skills_dir)"
  as="$(agents_skills_dir)"
  path_present "$cs" || return 1
  path_present "$as" || return 1
  [ "$(realpath_safe "$cs")" = "$(realpath_safe "$as")" ]
}

claude_present() {
  local ch
  ch="$(claude_home)"
  [ -d "$ch" ] || [ -d "$(claude_skills_dir)" ] || path_present "$(claude_adapter_path)"
}

trash_root() {
  printf '%s/.agents/.skill-trash\n' "$SCOPE_ROOT"
}

mtime_of() {
  local p="$1"
  if stat -c '%Y' "$p" >/dev/null 2>&1; then
    stat -c '%Y' "$p"
  else
    stat -f '%m' "$p"
  fi
}

json_escape() {
  python3 -c 'import json,sys; print(json.dumps(sys.argv[1]))' "$1"
}

# Roots: label|absolute path
collect_roots() {
  local home_or_proj="$SCOPE_ROOT"
  ROOT_LABELS=()
  ROOT_PATHS=()

  add_root() {
    ROOT_LABELS+=("$1")
    ROOT_PATHS+=("$2")
  }

  if [ "$SCOPE" = "global" ]; then
    add_root ".agents/skills" "$home_or_proj/.agents/skills"
    if [ -n "${CLAUDE_CONFIG_DIR:-}" ]; then
      add_root ".claude/skills" "${CLAUDE_CONFIG_DIR}/skills"
    else
      add_root ".claude/skills" "$home_or_proj/.claude/skills"
    fi
    if [ -n "${CODEX_HOME:-}" ]; then
      add_root ".codex/skills" "${CODEX_HOME}/skills"
    else
      add_root ".codex/skills" "$home_or_proj/.codex/skills"
    fi
    if [ -n "${GROK_HOME:-}" ]; then
      add_root ".grok/skills" "${GROK_HOME}/skills"
    else
      add_root ".grok/skills" "$home_or_proj/.grok/skills"
    fi
    add_root ".cursor/skills" "$home_or_proj/.cursor/skills"
    if [ -n "${FX_HOME:-}" ]; then
      add_root ".fx/skills" "${FX_HOME}/skills"
    else
      add_root ".fx/skills" "$home_or_proj/.fx/skills"
    fi
    add_root ".opencode/skills" "$home_or_proj/.opencode/skills"
    if [ -n "${OPENCODE_CONFIG_DIR:-}" ]; then
      add_root ".config/opencode/skills" "${OPENCODE_CONFIG_DIR}/skills"
    else
      add_root ".config/opencode/skills" "$home_or_proj/.config/opencode/skills"
    fi
    if [ -n "${QWEN_HOME:-}" ]; then
      add_root ".qwen/skills" "${QWEN_HOME}/skills"
    else
      add_root ".qwen/skills" "$home_or_proj/.qwen/skills"
    fi
    add_root ".orca/skills" "$home_or_proj/.orca/skills"
    add_root ".gemini/skills" "$home_or_proj/.gemini/skills"
    add_root ".gemini/config/skills" "$home_or_proj/.gemini/config/skills"
    add_root ".gemini/antigravity-cli/skills" "$home_or_proj/.gemini/antigravity-cli/skills"
    add_root ".gemini/antigravity/skills" "$home_or_proj/.gemini/antigravity/skills"
    add_root ".copilot/skills" "$home_or_proj/.copilot/skills"
    add_root ".config/devin/skills" "$home_or_proj/.config/devin/skills"
    add_root ".codeium/windsurf/skills" "$home_or_proj/.codeium/windsurf/skills"
  else
    add_root ".agents/skills" "$home_or_proj/.agents/skills"
    add_root ".claude/skills" "$home_or_proj/.claude/skills"
    add_root ".codex/skills" "$home_or_proj/.codex/skills"
    add_root ".grok/skills" "$home_or_proj/.grok/skills"
    add_root ".cursor/skills" "$home_or_proj/.cursor/skills"
    add_root ".fx/skills" "$home_or_proj/.fx/skills"
    add_root ".opencode/skills" "$home_or_proj/.opencode/skills"
    add_root ".qwen/skills" "$home_or_proj/.qwen/skills"
    add_root ".gemini/skills" "$home_or_proj/.gemini/skills"
    add_root ".github/skills" "$home_or_proj/.github/skills"
    add_root ".windsurf/skills" "$home_or_proj/.windsurf/skills"
    add_root ".devin/skills" "$home_or_proj/.devin/skills"
    add_root ".agent/skills" "$home_or_proj/.agent/skills"
  fi
}

FINDING_KINDS=()
FINDING_PATHS=()
FINDING_DETAILS=()
FINDING_OWNED=()
MOVED_PATHS=()
TRASH_STAMP=""
CANONICAL_STATE="missing"

add_finding() {
  FINDING_KINDS+=("$1")
  FINDING_PATHS+=("$2")
  FINDING_DETAILS+=("$3")
  FINDING_OWNED+=("$4")
}

reset_findings() {
  FINDING_KINDS=()
  FINDING_PATHS=()
  FINDING_DETAILS=()
  FINDING_OWNED=()
  CANONICAL_STATE="missing"
}

resolves_to_canonical() {
  local p="$1"
  local canon
  canon="$(canonical_dir)"
  path_present "$canon" || return 1
  [ -e "$p" ] || return 1
  [ "$(realpath_safe "$p")" = "$(realpath_safe "$canon")" ]
}

broken_link_owned() {
  local p="$1"
  local tgt suffix
  is_link "$p" || return 1
  [ -e "$p" ] && return 1
  tgt="$(link_target "$p")"
  suffix=".agents/skills/${SKILL_NAME}"
  case "$tgt" in
    *"$suffix") return 0 ;;
  esac
  return 1
}

link_owned() {
  local p="$1"
  if broken_link_owned "$p"; then
    return 0
  fi
  if is_dir_link "$p" && resolves_to_canonical "$p"; then
    return 0
  fi
  return 1
}

classify_path() {
  local label="$1"
  local root="$2"
  local p="$root/$SKILL_NAME"
  local canon
  canon="$(canonical_dir)"

  path_present "$p" || return 0

  if [ "$label" = ".claude/skills" ] && claude_skills_is_canonical_store; then
    return 0
  fi

  if [ "$label" = ".agents/skills" ]; then
    if is_dir_link "$p"; then
      if [ ! -e "$p" ]; then
        add_finding "broken-link" "$p" "canonical path is a broken link" "1"
        CANONICAL_STATE="broken-link"
      elif skill_owned_dir "$(realpath_safe "$p")"; then
        add_finding "canonical" "$p" "canonical is a link; expected a real folder" "1"
        CANONICAL_STATE="link"
      else
        add_finding "foreign" "$p" "canonical link does not resolve to this skill" "0"
        CANONICAL_STATE="foreign"
      fi
    elif skill_owned_dir "$p"; then
      add_finding "canonical" "$p" "real folder" "1"
      CANONICAL_STATE="ok"
    else
      add_finding "foreign" "$p" "canonical folder is not this skill" "0"
      CANONICAL_STATE="foreign"
    fi
    return 0
  fi

  if is_dir_link "$p"; then
    if [ ! -e "$p" ]; then
      if broken_link_owned "$p"; then
        add_finding "broken-link" "$p" "link target missing: $(link_target "$p")" "1"
      else
        add_finding "foreign" "$p" "broken link with a foreign target" "0"
      fi
      return 0
    fi
    if [ "$label" = ".claude/skills" ] && resolves_to_canonical "$p"; then
      add_finding "adapter-ok" "$p" "Claude adapter -> $(link_target "$p")" "1"
      return 0
    fi
    if resolves_to_canonical "$p"; then
      add_finding "redundant-link" "$p" "link to canonical; this harness reads .agents/skills" "1"
      return 0
    fi
    add_finding "foreign" "$p" "link does not resolve to the canonical skill" "0"
    return 0
  fi

  if [ -d "$p" ]; then
    if skill_owned_dir "$p"; then
      if [ "$CANONICAL_STATE" = "ok" ]; then
        add_finding "duplicate-copy" "$p" "real copy beside canonical" "1"
      else
        add_finding "legacy-copy" "$p" "owned copy outside canonical" "1"
      fi
    else
      add_finding "foreign" "$p" "different frontmatter name or no SKILL.md" "0"
    fi
    return 0
  fi

  add_finding "foreign" "$p" "not a skill folder" "0"
}

scan() {
  reset_findings
  collect_roots
  local i label root
  # Classify canonical first so later copies can be tagged duplicate vs legacy.
  for i in "${!ROOT_LABELS[@]}"; do
    if [ "${ROOT_LABELS[$i]}" = ".agents/skills" ]; then
      classify_path "${ROOT_LABELS[$i]}" "${ROOT_PATHS[$i]}"
    fi
  done
  for i in "${!ROOT_LABELS[@]}"; do
    label="${ROOT_LABELS[$i]}"
    root="${ROOT_PATHS[$i]}"
    [ "$label" = ".agents/skills" ] && continue
    classify_path "$label" "$root"
  done
  add_double_load_findings
  add_adapter_missing_finding
}

count_owned_loads_under() {
  local root="$1"
  local p="$root/$SKILL_NAME"
  path_present "$p" || { printf '0\n'; return; }
  if is_dir_link "$p"; then
    if [ -e "$p" ] && skill_owned_dir "$(realpath_safe "$p")"; then
      printf '1\n'
    elif broken_link_owned "$p"; then
      printf '0\n'
    else
      printf '0\n'
    fi
    return
  fi
  if skill_owned_dir "$p"; then
    printf '1\n'
  else
    printf '0\n'
  fi
}

add_double_load_findings() {
  local canon_ok=0
  [ "$CANONICAL_STATE" = "ok" ] && canon_ok=1

  local fx_root="" claude_root=""
  local i
  collect_roots
  for i in "${!ROOT_LABELS[@]}"; do
    case "${ROOT_LABELS[$i]}" in
      .fx/skills) fx_root="${ROOT_PATHS[$i]}" ;;
      .claude/skills) claude_root="${ROOT_PATHS[$i]}" ;;
    esac
  done

  local fx_n=0
  [ "$canon_ok" = 1 ] && fx_n=$((fx_n + 1))
  if [ -n "$fx_root" ]; then
    fx_n=$((fx_n + $(count_owned_loads_under "$fx_root")))
  fi
  if [ "$fx_n" -ge 2 ]; then
    add_finding "double-load" "$fx_root/$SKILL_NAME" "fx: two or more copies; \$${SKILL_NAME} loads neither" "1"
  fi

  local adapter_ok=0
  for i in "${!FINDING_KINDS[@]}"; do
    [ "${FINDING_KINDS[$i]}" = "adapter-ok" ] && adapter_ok=1
  done

  # Codex reads both canonical and ~/.codex/skills.
  local codex_root=""
  for i in "${!ROOT_LABELS[@]}"; do
    [ "${ROOT_LABELS[$i]}" = ".codex/skills" ] && codex_root="${ROOT_PATHS[$i]}"
  done
  if [ "$canon_ok" = 1 ] && [ -n "$codex_root" ] && [ "$(count_owned_loads_under "$codex_root")" = 1 ]; then
    add_finding "double-load" "$codex_root/$SKILL_NAME" "Codex: canonical and .codex/skills can both appear" "1"
  fi

  if [ "$adapter_ok" = 1 ]; then
    add_finding "double-load" "$(claude_adapter_path)" "Claude adapter seen by Grok/OpenCode/Agents Window/Copilot: possible, unverified" "0"
  fi
}

add_adapter_missing_finding() {
  claude_skills_is_canonical_store && return 0
  local adapter
  adapter="$(claude_adapter_path)"
  if path_present "$adapter"; then
    return 0
  fi
  if claude_present && [ "$CANONICAL_STATE" = "ok" ]; then
    add_finding "adapter-missing" "$adapter" "Claude is present and the adapter is missing" "1"
  fi
}

actionable_findings() {
  local i kind
  for i in "${!FINDING_KINDS[@]}"; do
    kind="${FINDING_KINDS[$i]}"
    case "$kind" in
      canonical|adapter-ok|foreign) continue ;;
      double-load)
        # Informational unverified warning does not fail a clean tree by itself
        # when it is the only extra note besides canonical + adapter-ok.
        case "${FINDING_DETAILS[$i]}" in
          *"possible, unverified"*) continue ;;
        esac
        return 0
        ;;
      *) return 0 ;;
    esac
  done
  [ "$CANONICAL_STATE" = "ok" ] || return 0
  return 1
}

print_human() {
  local i
  echo "skill: $SKILL_NAME"
  echo "scope: $SCOPE"
  echo "root: $SCOPE_ROOT"
  echo "canonical: $CANONICAL_STATE $(canonical_dir)"
  if [ "${#FINDING_KINDS[@]}" -eq 0 ]; then
    echo "findings: none"
    return
  fi
  echo "findings:"
  for i in "${!FINDING_KINDS[@]}"; do
    printf '  %s  %s  %s\n' "${FINDING_KINDS[$i]}" "${FINDING_PATHS[$i]}" "${FINDING_DETAILS[$i]}"
  done
}

print_json() {
  local i first=1
  printf '{'
  printf '"skill":%s,' "$(json_escape "$SKILL_NAME")"
  printf '"scope":%s,' "$(json_escape "$SCOPE")"
  printf '"root":%s,' "$(json_escape "$SCOPE_ROOT")"
  printf '"canonical":%s,' "$(json_escape "$CANONICAL_STATE")"
  printf '"canonical_path":%s,' "$(json_escape "$(canonical_dir)")"
  printf '"findings":['
  for i in "${!FINDING_KINDS[@]}"; do
    [ "$first" = 1 ] || printf ','
    first=0
    printf '{"kind":%s,"path":%s,"detail":%s,"owned":%s}' \
      "$(json_escape "${FINDING_KINDS[$i]}")" \
      "$(json_escape "${FINDING_PATHS[$i]}")" \
      "$(json_escape "${FINDING_DETAILS[$i]}")" \
      "${FINDING_OWNED[$i]}"
  done
  printf '],"moved":['
  first=1
  for i in "${!MOVED_PATHS[@]}"; do
    [ "$first" = 1 ] || printf ','
    first=0
    printf '%s' "$(json_escape "${MOVED_PATHS[$i]}")"
  done
  printf ']}\n'
}

ensure_trash_stamp() {
  if [ -z "$TRASH_STAMP" ]; then
    TRASH_STAMP="$(date +%Y%m%d-%H%M%S)"
  fi
}

move_to_trash() {
  local src="$1"
  local label="$2"
  local dest_dir dest
  ensure_trash_stamp
  dest_dir="$(trash_root)/$TRASH_STAMP/$label"
  dest="$dest_dir/$SKILL_NAME"
  mkdir -p "$dest_dir"
  if path_present "$dest"; then
    dest="$dest_dir/${SKILL_NAME}.$(date +%s)"
  fi
  mv "$src" "$dest"
  MOVED_PATHS+=("$src -> $dest")
}

label_for_path() {
  local p="$1"
  local i
  collect_roots
  for i in "${!ROOT_PATHS[@]}"; do
    case "$p" in
      "${ROOT_PATHS[$i]}/$SKILL_NAME")
        printf '%s\n' "${ROOT_LABELS[$i]}"
        return
        ;;
    esac
  done
  printf 'unknown\n'
}

newest_owned_legacy() {
  local i best="" best_m=0 m
  for i in "${!FINDING_KINDS[@]}"; do
    case "${FINDING_KINDS[$i]}" in
      legacy-copy|duplicate-copy)
        [ "${FINDING_OWNED[$i]}" = 1 ] || continue
        m="$(mtime_of "${FINDING_PATHS[$i]}")"
        if [ -z "$best" ] || [ "$m" -ge "$best_m" ]; then
          best="${FINDING_PATHS[$i]}"
          best_m="$m"
        fi
        ;;
    esac
  done
  printf '%s\n' "$best"
}

promote_legacy_to_canonical() {
  local src
  [ "$CANONICAL_STATE" = "ok" ] && return 0
  src="$(newest_owned_legacy)"
  [ -n "$src" ] || return 0
  mkdir -p "$(agents_skills_dir)"
  mv "$src" "$(canonical_dir)"
  MOVED_PATHS+=("$src -> $(canonical_dir)")
}

remove_link_only() {
  local p="$1"
  # Never follow the link into the target tree.
  if is_link "$p"; then
    rm -f "$p"
  elif is_junction "$p"; then
    rmdir "$p"
  fi
}

create_adapter_link() {
  local adapter parent target rel
  adapter="$(claude_adapter_path)"
  parent="$(claude_skills_dir)"
  target="$(canonical_dir)"
  mkdir -p "$parent"
  rel="$(relpath "$target" "$parent")"
  if is_windows; then
    local abs_target
    abs_target="$(realpath_safe "$target")"
    if cmd.exe /c "mklink /J \"$(cygpath -w "$adapter" 2>/dev/null || printf '%s' "$adapter")\" \"$(cygpath -w "$abs_target" 2>/dev/null || printf '%s' "$abs_target")\"" >/dev/null 2>&1; then
      return 0
    fi
    if ln -s "$rel" "$adapter" 2>/dev/null; then
      return 0
    fi
    cp -R "$target" "$adapter"
    echo "adapter-copy: copied Claude adapter because junction and symlink failed" >&2
    return 0
  fi
  ln -s "$rel" "$adapter"
}

ensure_claude_adapter() {
  local adapter
  claude_skills_is_canonical_store && return 0
  [ "$CANONICAL_STATE" = "ok" ] || [ -d "$(canonical_dir)" ] || return 0
  skill_owned_dir "$(canonical_dir)" || return 0
  adapter="$(claude_adapter_path)"
  if path_present "$adapter"; then
    if is_dir_link "$adapter" && resolves_to_canonical "$adapter"; then
      return 0
    fi
    return 0
  fi
  if claude_present || path_present "$adapter"; then
    create_adapter_link
  fi
}

copy_skill_tree() {
  local src="$1"
  local dest="$2"
  mkdir -p "$(dirname "$dest")"
  if [ "$(realpath_safe "$src")" = "$(realpath_safe "$dest" 2>/dev/null || printf '')" ]; then
    return 0
  fi
  if path_present "$dest"; then
    if is_dir_link "$dest"; then
      remove_link_only "$dest"
    elif skill_owned_dir "$dest"; then
      # Refresh owned canonical in place without touching foreign folders.
      rm -rf "$dest"
    else
      echo "doctor.sh: refusing to overwrite foreign path $dest" >&2
      return 1
    fi
  fi
  mkdir -p "$dest"
  # Copy skill files; skip VCS metadata.
  local item
  shopt -s dotglob nullglob
  for item in "$src"/*; do
    [ "$(basename "$item")" = ".git" ] && continue
    cp -a "$item" "$dest/"
  done
  shopt -u dotglob nullglob
}

fix_owned() {
  local i kind path owned label
  MOVED_PATHS=()
  scan
  if [ "$CANONICAL_STATE" != "ok" ]; then
    promote_legacy_to_canonical
    scan
  fi
  # Re-scan after promotion so remaining copies are duplicates.
  for i in "${!FINDING_KINDS[@]}"; do
    kind="${FINDING_KINDS[$i]}"
    path="${FINDING_PATHS[$i]}"
    owned="${FINDING_OWNED[$i]}"
    [ "$owned" = 1 ] || continue
    case "$kind" in
      duplicate-copy|legacy-copy|redundant-link|broken-link)
        path_present "$path" || continue
        if [ "$kind" = "broken-link" ] || [ "$kind" = "redundant-link" ]; then
          link_owned "$path" || continue
        elif ! skill_owned_dir "$path"; then
          continue
        fi
        # Never delete through a Claude skills dir that is the canonical store.
        if claude_skills_is_canonical_store; then
          case "$path" in
            "$(claude_skills_dir)/$SKILL_NAME") continue ;;
          esac
        fi
        label="$(label_for_path "$path")"
        move_to_trash "$path" "$label"
        ;;
    esac
  done
  scan
  ensure_claude_adapter
}

cmd_doctor() {
  if [ "$FIX" = 1 ]; then
    fix_owned
    scan
    if [ "$JSON" = 1 ]; then
      print_json
    else
      print_human
      if [ "${#MOVED_PATHS[@]}" -gt 0 ]; then
        echo "moved:"
        local m
        for m in "${MOVED_PATHS[@]}"; do
          echo "  $m"
        done
        echo "trash: $(trash_root)/$TRASH_STAMP"
      else
        echo "moved: none"
      fi
    fi
    if actionable_findings; then
      return 1
    fi
    return 0
  fi

  scan
  if [ "$JSON" = 1 ]; then
    print_json
  else
    print_human
  fi
  if actionable_findings; then
    return 1
  fi
  return 0
}

cmd_cleanup_legacy() {
  FIX=1
  cmd_doctor
}

cmd_install() {
  local src dest
  src="$SCRIPT_DIR"
  dest="$(canonical_dir)"
  if ! skill_owned_dir "$src" && [ ! -f "$src/SKILL.md" ]; then
    echo "doctor.sh: SKILL.md not found next to doctor.sh" >&2
    return 2
  fi
  mkdir -p "$(agents_skills_dir)"
  if [ "$CANONICAL_STATE" = "foreign" ]; then
    echo "doctor.sh: canonical path is foreign; not overwriting" >&2
    return 1
  fi
  scan
  if [ "$CANONICAL_STATE" != "ok" ]; then
    promote_legacy_to_canonical
  fi
  copy_skill_tree "$src" "$dest"
  scan
  ensure_claude_adapter
  FIX=1
  cmd_doctor
}

cmd_uninstall() {
  local i kind path owned label
  MOVED_PATHS=()
  scan
  for i in "${!FINDING_KINDS[@]}"; do
    kind="${FINDING_KINDS[$i]}"
    path="${FINDING_PATHS[$i]}"
    owned="${FINDING_OWNED[$i]}"
    [ "$owned" = 1 ] || continue
    case "$kind" in
      canonical|adapter-ok|duplicate-copy|legacy-copy|redundant-link|broken-link)
        path_present "$path" || continue
        if claude_skills_is_canonical_store; then
          case "$path" in
            "$(claude_skills_dir)/$SKILL_NAME")
              # This path is the canonical folder; handle as canonical below.
              ;;
          esac
        fi
        if [ "$kind" = "canonical" ] && is_dir_link "$path"; then
          continue
        fi
        if [ "$kind" = "canonical" ] && ! skill_owned_dir "$path"; then
          continue
        fi
        label="$(label_for_path "$path")"
        move_to_trash "$path" "$label"
        ;;
    esac
  done
  scan
  if [ "$JSON" = 1 ]; then
    print_json
  else
    print_human
    echo "moved: ${#MOVED_PATHS[@]}"
  fi
  return 0
}

parse_args() {
  if [ "$#" -eq 0 ]; then
    VERB="doctor"
    return
  fi
  case "$1" in
    install|cleanup_legacy|doctor|uninstall)
      VERB="$1"
      shift
      ;;
    -h|--help)
      HELP=1
      return
      ;;
    --*)
      VERB="doctor"
      ;;
    *)
      die_usage "unknown verb: $1"
      ;;
  esac

  while [ "$#" -gt 0 ]; do
    case "$1" in
      --global)
        if [ "$SCOPE" = "project" ] && [ -n "$SCOPE_ROOT" ]; then
          die_usage "use only one of --global and --project"
        fi
        SCOPE="global"
        ;;
      --project)
        SCOPE="project"
        ;;
      --root)
        shift
        [ "$#" -gt 0 ] || die_usage "--root needs a path"
        SCOPE_ROOT="$1"
        ;;
      --json) JSON=1 ;;
      --fix) FIX=1 ;;
      -h|--help) HELP=1 ;;
      *) die_usage "unknown option: $1" ;;
    esac
    shift
  done
}

main() {
  parse_args "$@"
  if [ "$HELP" = 1 ]; then
    usage
    exit 0
  fi
  if [ "$FIX" = 1 ] && [ "$VERB" != "doctor" ] && [ "$VERB" != "cleanup_legacy" ]; then
    die_usage "--fix is valid with doctor"
  fi

  if [ -z "$SCOPE_ROOT" ]; then
    if [ "$SCOPE" = "project" ]; then
      SCOPE_ROOT="$(pwd)"
    else
      SCOPE_ROOT="${HOME:?HOME is not set}"
    fi
  fi
  SCOPE_ROOT="$(abspath "$SCOPE_ROOT")"

  case "$VERB" in
    doctor) cmd_doctor ;;
    install) cmd_install ;;
    cleanup_legacy) cmd_cleanup_legacy ;;
    uninstall) cmd_uninstall ;;
    *) die_usage "unknown verb" ;;
  esac
}

main "$@"
