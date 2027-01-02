#!/usr/bin/env bash
# Real E2E tests for doctor.sh against a temp HOME and temp project trees.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DOCTOR="$ROOT/doctor.sh"
SKILL_NAME="musk-algorithm-code-minimizer"
PASS=0
FAIL=0

assert() {
  local msg="$1"
  shift
  if "$@"; then
    PASS=$((PASS + 1))
    echo "ok  $msg"
  else
    FAIL=$((FAIL + 1))
    echo "not ok  $msg" >&2
  fi
}

assert_eq() {
  local msg="$1" got="$2" want="$3"
  if [ "$got" = "$want" ]; then
    PASS=$((PASS + 1))
    echo "ok  $msg"
  else
    FAIL=$((FAIL + 1))
    echo "not ok  $msg (got '$got' want '$want')" >&2
  fi
}

assert_contains() {
  local msg="$1" hay="$2" needle="$3"
  if printf '%s' "$hay" | grep -F -q -- "$needle"; then
    PASS=$((PASS + 1))
    echo "ok  $msg"
  else
    FAIL=$((FAIL + 1))
    echo "not ok  $msg (missing '$needle')" >&2
    printf '%s\n' "$hay" >&2
  fi
}

seed_harness_dirs() {
  local base="$1"
  mkdir -p \
    "$base/.claude" \
    "$base/.codex" \
    "$base/.grok" \
    "$base/.gemini/config" \
    "$base/.gemini/antigravity-cli" \
    "$base/.cursor" \
    "$base/.config/opencode" \
    "$base/.fx" \
    "$base/.qwen" \
    "$base/.orca"
}

copy_skill() {
  local dest="$1"
  mkdir -p "$dest"
  cp "$ROOT/SKILL.md" "$dest/SKILL.md"
  cp "$ROOT/doctor.sh" "$dest/doctor.sh"
}

write_foreign_skill() {
  local dest="$1"
  mkdir -p "$dest"
  cat >"$dest/SKILL.md" <<'EOF'
---
name: some-other-skill
description: foreign folder with the same directory name
---
# foreign
EOF
}

write_unrelated_skill() {
  local dest="$1"
  mkdir -p "$dest"
  cat >"$dest/SKILL.md" <<'EOF'
---
name: unrelated-skill
description: unrelated skill that must stay put
---
# unrelated
EOF
}

seed_legacy_global() {
  local home="$1"
  seed_harness_dirs "$home"
  copy_skill "$home/.agents/skills/$SKILL_NAME"
  copy_skill "$home/.fx/skills/$SKILL_NAME"
  copy_skill "$home/.grok/skills/$SKILL_NAME"
  copy_skill "$home/.claude/skills/$SKILL_NAME"
  copy_skill "$home/.codex/skills/$SKILL_NAME"
  copy_skill "$home/.cursor/skills/$SKILL_NAME"
  write_foreign_skill "$home/.qwen/skills/$SKILL_NAME"
  write_unrelated_skill "$home/.agents/skills/unrelated-skill"
}

seed_legacy_project() {
  local proj="$1"
  mkdir -p "$proj/.claude" "$proj/.codex" "$proj/.grok" "$proj/.cursor" "$proj/.fx" "$proj/.qwen" "$proj/.gemini"
  copy_skill "$proj/.agents/skills/$SKILL_NAME"
  copy_skill "$proj/.fx/skills/$SKILL_NAME"
  copy_skill "$proj/.grok/skills/$SKILL_NAME"
  copy_skill "$proj/.claude/skills/$SKILL_NAME"
  copy_skill "$proj/.codex/skills/$SKILL_NAME"
  copy_skill "$proj/.cursor/skills/$SKILL_NAME"
  write_foreign_skill "$proj/.qwen/skills/$SKILL_NAME"
  write_unrelated_skill "$proj/.agents/skills/unrelated-skill"
}

count_real_copies() {
  local base="$1"
  local n=0
  local p
  while IFS= read -r p; do
    if [ -d "$p" ] && [ ! -L "$p" ] && [ -f "$p/SKILL.md" ]; then
      if grep -q "^name: ${SKILL_NAME}$" "$p/SKILL.md"; then
        n=$((n + 1))
      fi
    fi
  done < <(find "$base" \( -path '*/.skill-trash/*' -o -path '*/.git/*' \) -prune -o \( -type d -o -type l \) -name "$SKILL_NAME" -print 2>/dev/null)
  printf '%s\n' "$n"
}

tree_fingerprint() {
  local base="$1"
  (cd "$base" && find . -print | LC_ALL=C sort | while IFS= read -r p; do
    if [ -L "$p" ]; then
      printf 'L %s -> %s\n' "$p" "$(readlink "$p")"
    elif [ -d "$p" ]; then
      printf 'D %s\n' "$p"
    elif [ -f "$p" ]; then
      printf 'F %s %s\n' "$p" "$(cksum "$p" | awk '{print $1" "$2}')"
    else
      printf 'O %s\n' "$p"
    fi
  done)
}

other_roots_global() {
  printf '%s\n' \
    .codex/skills .grok/skills .cursor/skills .fx/skills \
    .opencode/skills .config/opencode/skills .qwen/skills .orca/skills \
    .gemini/skills .gemini/config/skills .gemini/antigravity-cli/skills \
    .gemini/antigravity/skills .copilot/skills .config/devin/skills \
    .codeium/windsurf/skills
}

other_roots_project() {
  printf '%s\n' \
    .codex/skills .grok/skills .cursor/skills .fx/skills \
    .opencode/skills .qwen/skills .gemini/skills .github/skills \
    .windsurf/skills .devin/skills .agent/skills
}

echo "== 1. Clean install (global) =="
HOME1="$(mktemp -d)"
seed_harness_dirs "$HOME1"
set +e
out="$(HOME="$HOME1" bash "$DOCTOR" install --global 2>&1)"
rc=$?
set -e
echo "$out"
assert_eq "clean install exits 0" "$rc" "0"
assert "canonical is a real folder" test -d "$HOME1/.agents/skills/$SKILL_NAME"
assert "canonical is not a symlink" test ! -L "$HOME1/.agents/skills/$SKILL_NAME"
assert "canonical has SKILL.md" test -f "$HOME1/.agents/skills/$SKILL_NAME/SKILL.md"
assert "Claude adapter is a symlink" test -L "$HOME1/.claude/skills/$SKILL_NAME"
adapter_target="$(readlink "$HOME1/.claude/skills/$SKILL_NAME")"
assert_eq "Claude adapter relative target" "$adapter_target" "../../.agents/skills/$SKILL_NAME"
assert "adapter resolves to canonical" test "$(realpath "$HOME1/.claude/skills/$SKILL_NAME")" = "$(realpath "$HOME1/.agents/skills/$SKILL_NAME")"
while IFS= read -r rel; do
  assert "no skill in $rel" test ! -e "$HOME1/$rel/$SKILL_NAME" -a ! -L "$HOME1/$rel/$SKILL_NAME"
done < <(other_roots_global)
assert "nothing under .fx/skills" test ! -e "$HOME1/.fx/skills/$SKILL_NAME"
assert_eq "exactly one real owned copy" "$(count_real_copies "$HOME1")" "1"

echo "== 2. Upgrade from legacy (global install) =="
HOME2="$(mktemp -d)"
seed_legacy_global "$HOME2"
set +e
out="$(HOME="$HOME2" bash "$DOCTOR" install --global 2>&1)"
rc=$?
set -e
echo "$out"
assert_eq "legacy install exits 0" "$rc" "0"
assert_eq "one real copy after upgrade" "$(count_real_copies "$HOME2")" "1"
assert "legacy fx moved" test ! -e "$HOME2/.fx/skills/$SKILL_NAME"
assert "legacy grok moved" test ! -e "$HOME2/.grok/skills/$SKILL_NAME"
assert "legacy claude real copy replaced by adapter" test -L "$HOME2/.claude/skills/$SKILL_NAME"
assert "legacy codex moved" test ! -e "$HOME2/.codex/skills/$SKILL_NAME"
assert "legacy cursor moved" test ! -e "$HOME2/.cursor/skills/$SKILL_NAME"
assert "foreign qwen folder untouched" test -f "$HOME2/.qwen/skills/$SKILL_NAME/SKILL.md"
assert_contains "foreign frontmatter kept" "$(cat "$HOME2/.qwen/skills/$SKILL_NAME/SKILL.md")" "name: some-other-skill"
assert "unrelated skill untouched" test -f "$HOME2/.agents/skills/unrelated-skill/SKILL.md"
trash_hit="$(find "$HOME2/.agents/.skill-trash" -name "$SKILL_NAME" | wc -l | tr -d ' ')"
assert "trash holds moved legacy paths" test "$trash_hit" -ge 4

echo "== 3. Doctor before/after (global) =="
HOME3="$(mktemp -d)"
seed_legacy_global "$HOME3"
before="$(tree_fingerprint "$HOME3")"
set +e
out="$(HOME="$HOME3" bash "$DOCTOR" doctor --global 2>&1)"
rc=$?
set -e
echo "$out"
assert_eq "doctor on legacy exits 1" "$rc" "1"
assert_contains "doctor lists fx legacy" "$out" "$HOME3/.fx/skills/$SKILL_NAME"
assert_contains "doctor lists grok legacy" "$out" "$HOME3/.grok/skills/$SKILL_NAME"
assert_contains "doctor lists claude copy" "$out" "$HOME3/.claude/skills/$SKILL_NAME"
assert_contains "doctor lists codex legacy" "$out" "$HOME3/.codex/skills/$SKILL_NAME"
assert_contains "doctor lists cursor legacy" "$out" "$HOME3/.cursor/skills/$SKILL_NAME"
after="$(tree_fingerprint "$HOME3")"
assert_eq "doctor dry-run leaves disk unchanged" "$after" "$before"

set +e
out="$(HOME="$HOME3" bash "$DOCTOR" doctor --fix --global 2>&1)"
rc=$?
set -e
echo "$out"
assert_eq "doctor --fix exits 0" "$rc" "0"
assert_eq "one real copy after --fix" "$(count_real_copies "$HOME3")" "1"
assert "fx gone after --fix" test ! -e "$HOME3/.fx/skills/$SKILL_NAME"
assert "claude adapter after --fix" test -L "$HOME3/.claude/skills/$SKILL_NAME"
trash_hit="$(find "$HOME3/.agents/.skill-trash" -name "$SKILL_NAME" | wc -l | tr -d ' ')"
assert "trash holds moved paths after --fix" test "$trash_hit" -ge 4
assert "foreign still present after --fix" test -f "$HOME3/.qwen/skills/$SKILL_NAME/SKILL.md"
assert "unrelated still present after --fix" test -f "$HOME3/.agents/skills/unrelated-skill/SKILL.md"

set +e
out="$(HOME="$HOME3" bash "$DOCTOR" doctor --global 2>&1)"
rc=$?
set -e
echo "$out"
assert_eq "doctor after fix exits 0" "$rc" "0"

before="$(tree_fingerprint "$HOME3")"
set +e
out="$(HOME="$HOME3" bash "$DOCTOR" doctor --fix --global 2>&1)"
rc=$?
set -e
echo "$out"
assert_eq "second doctor --fix exits 0" "$rc" "0"
assert_contains "second --fix moves nothing" "$out" "moved: none"
after="$(tree_fingerprint "$HOME3")"
assert_eq "second --fix leaves disk unchanged" "$after" "$before"

echo "== 4. Broken Claude link =="
HOME4="$(mktemp -d)"
seed_harness_dirs "$HOME4"
mkdir -p "$HOME4/.claude/skills"
ln -s "../../.agents/skills/$SKILL_NAME" "$HOME4/.claude/skills/$SKILL_NAME"
set +e
out="$(HOME="$HOME4" bash "$DOCTOR" doctor --global 2>&1)"
rc=$?
set -e
echo "$out"
assert_eq "broken link doctor exits 1" "$rc" "1"
assert_contains "doctor lists broken-link" "$out" "broken-link"
set +e
out="$(HOME="$HOME4" bash "$DOCTOR" doctor --fix --global 2>&1)"
rc=$?
set -e
echo "$out"
assert "broken link moved off adapter path" test ! -L "$HOME4/.claude/skills/$SKILL_NAME"
trash_link="$(find "$HOME4/.agents/.skill-trash" -name "$SKILL_NAME" | head -n 1)"
assert "broken link landed in trash" test -n "$trash_link"
assert "trashed path is still a symlink" test -L "$trash_link"

echo "== 5. Install twice =="
HOME5="$(mktemp -d)"
seed_harness_dirs "$HOME5"
HOME="$HOME5" bash "$DOCTOR" install --global >/dev/null
first="$(tree_fingerprint "$HOME5")"
HOME="$HOME5" bash "$DOCTOR" install --global >/dev/null
second="$(tree_fingerprint "$HOME5")"
assert_eq "second install leaves identical tree" "$second" "$first"

echo "== 6a. Project clean install =="
PROJ1="$(mktemp -d)"
HOME6="$(mktemp -d)"
seed_harness_dirs "$PROJ1"
set +e
out="$(HOME="$HOME6" bash "$DOCTOR" install --project --root "$PROJ1" 2>&1)"
rc=$?
set -e
echo "$out"
assert_eq "project install exits 0" "$rc" "0"
assert "project canonical real folder" test -d "$PROJ1/.agents/skills/$SKILL_NAME"
assert "project canonical not a symlink" test ! -L "$PROJ1/.agents/skills/$SKILL_NAME"
assert "project Claude adapter symlink" test -L "$PROJ1/.claude/skills/$SKILL_NAME"
assert_eq "project adapter target" "$(readlink "$PROJ1/.claude/skills/$SKILL_NAME")" "../../.agents/skills/$SKILL_NAME"
while IFS= read -r rel; do
  assert "project has no skill in $rel" test ! -e "$PROJ1/$rel/$SKILL_NAME" -a ! -L "$PROJ1/$rel/$SKILL_NAME"
done < <(other_roots_project)
assert "project nothing under .fx/skills" test ! -e "$PROJ1/.fx/skills/$SKILL_NAME"
assert "project install did not write HOME canonical" test ! -e "$HOME6/.agents/skills/$SKILL_NAME"
assert_eq "project exactly one real copy" "$(count_real_copies "$PROJ1")" "1"

echo "== 6b. Project doctor before/after =="
PROJ3="$(mktemp -d)"
HOME6B="$(mktemp -d)"
seed_legacy_project "$PROJ3"
before="$(tree_fingerprint "$PROJ3")"
set +e
out="$(HOME="$HOME6B" bash "$DOCTOR" doctor --project --root "$PROJ3" 2>&1)"
rc=$?
set -e
echo "$out"
assert_eq "project doctor exits 1" "$rc" "1"
assert_contains "project doctor lists fx" "$out" "$PROJ3/.fx/skills/$SKILL_NAME"
assert_contains "project doctor lists grok" "$out" "$PROJ3/.grok/skills/$SKILL_NAME"
after="$(tree_fingerprint "$PROJ3")"
assert_eq "project doctor dry-run unchanged" "$after" "$before"

set +e
out="$(HOME="$HOME6B" bash "$DOCTOR" doctor --fix --project --root "$PROJ3" 2>&1)"
rc=$?
set -e
echo "$out"
assert_eq "project doctor --fix exits 0" "$rc" "0"
assert_eq "project one real copy after --fix" "$(count_real_copies "$PROJ3")" "1"
assert "project trash exists" test -d "$PROJ3/.agents/.skill-trash"
assert "project foreign untouched" test -f "$PROJ3/.qwen/skills/$SKILL_NAME/SKILL.md"
assert "project unrelated untouched" test -f "$PROJ3/.agents/skills/unrelated-skill/SKILL.md"

set +e
out="$(HOME="$HOME6B" bash "$DOCTOR" doctor --project --root "$PROJ3" 2>&1)"
rc=$?
set -e
assert_eq "project doctor after fix exits 0" "$rc" "0"

before="$(tree_fingerprint "$PROJ3")"
set +e
out="$(HOME="$HOME6B" bash "$DOCTOR" doctor --fix --project --root "$PROJ3" 2>&1)"
rc=$?
set -e
assert_eq "project second --fix exits 0" "$rc" "0"
assert_contains "project second --fix moves nothing" "$out" "moved: none"
after="$(tree_fingerprint "$PROJ3")"
assert_eq "project second --fix disk unchanged" "$after" "$before"

echo "== 7. fx doctor skills =="
if command -v fx >/dev/null 2>&1; then
  HOME7="$(mktemp -d)"
  seed_harness_dirs "$HOME7"
  HOME="$HOME7" bash "$DOCTOR" install --global >/dev/null
  set +e
  fx_out="$(HOME="$HOME7" fx doctor skills 2>&1)"
  fx_rc=$?
  set -e
  echo "$fx_out"
  count="$(printf '%s\n' "$fx_out" | grep -c "$SKILL_NAME" || true)"
  assert_eq "fx doctor skills lists the skill once" "$count" "1"
  assert_eq "fx doctor skills exits 0" "$fx_rc" "0"
else
  echo "skip  fx is not installed on this runner"
fi

echo "== usage error =="
set +e
HOME="$(mktemp -d)" bash "$DOCTOR" doctor --not-a-flag >/dev/null 2>&1
rc=$?
set -e
assert_eq "unknown flag exits 2" "$rc" "2"

echo
echo "passed: $PASS"
echo "failed: $FAIL"
if [ "$FAIL" -ne 0 ]; then
  exit 1
fi
exit 0
