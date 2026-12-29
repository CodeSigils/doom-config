#!/usr/bin/env bash
# Deterministic, network-free contracts for repository scripts and documentation.

set -euo pipefail
# shellcheck source=scripts/config.sh
. "$(dirname "$0")/config.sh"
ensure_in_repo

temp_root=$(mktemp -d)
trap 'rm -rf "$temp_root"' EXIT
fixture="$temp_root/repo"
mkdir -p "$fixture"
tar --exclude=.git --exclude=.open-mem -cf - . | tar -xf - -C "$fixture"
git -C "$fixture" init -q
git -C "$fixture" add .
# A fresh index loses tracked files matching ignore rules, such as the ##
# Markdown snippet. Preserve only those exceptions present in the source.
git ls-files --cached --ignored --exclude-standard -z |
  while IFS= read -r -d '' path; do
    if [[ -e "$fixture/$path" || -L "$fixture/$path" ]]; then
      git -C "$fixture" --literal-pathspecs add -f -- "$path"
    fi
  done

printf '=== Python compilation ===\n'
python3 -m compileall -q "$fixture/scripts"

expect_failure() {
  local label="$1"
  shift
  if "$@" >"$temp_root/output" 2>&1; then
    printf 'FAIL: %s unexpectedly succeeded\n' "$label" >&2
    return 1
  fi
  printf 'OK: %s\n' "$label"
}

printf '=== Baseline documentation contracts ===\n'
(cd "$fixture" && bash scripts/check-stale-patterns.sh)

printf '=== Source lookup against a minimal Doom checkout ===\n'
(
  cd "$fixture"
  export EMACSDIR="$temp_root/doom source"
  mkdir -p "$EMACSDIR/lisp" "$EMACSDIR/modules/editor/format"
  printf '(defmacro add-hook! (hooks &rest rest))\n' >"$EMACSDIR/lisp/doom-lib.el"
  printf '* add-hook!\n' >"$EMACSDIR/lisp/demos.org"
  printf '(defvar +format-with nil)\n' >"$EMACSDIR/modules/editor/format/config.el"
  bash scripts/ai-context.sh --lookup 'add-hook!' | grep -F 'doom-lib.el:1:' >/dev/null
  bash scripts/ai-context.sh --lookup '+format-with' | grep -F 'format/config.el:1:' >/dev/null
  bash scripts/ai-context.sh --module editor/format | grep -F 'format/config.el' >/dev/null
  expect_failure "invalid module path" bash scripts/ai-context.sh --module ../lisp
)

printf '=== Hook dispatcher and partial staging ===\n'
(
  cd "$fixture"
  # Exercise installation and argument forwarding offline. CI also runs
  # the real pinned detector against an accepted and a rejected message.
  mkdir -p "$temp_root/bin" .git/hooks
  cat >"$temp_root/bin/uv" <<'STUB'
#!/usr/bin/env bash
set -euo pipefail
mkdir -p "$UV_TOOL_BIN_DIR"
cat >"$UV_TOOL_BIN_DIR/ai-repo-sanitize" <<'GUARD'
#!/usr/bin/env bash
set -euo pipefail
if [[ $1 == --version ]]; then exit 0; fi
[[ $# == 3 && $1 == check && $2 == --message-file ]]
grep -Fxq accepted "$3"
GUARD
chmod +x "$UV_TOOL_BIN_DIR/ai-repo-sanitize"
STUB
  chmod +x "$temp_root/bin/uv"
  export PATH="$temp_root/bin:$PATH"
  printf 'existing hook\n' >.git/hooks/commit-msg
  bash scripts/install-hooks.sh
  grep -Fxq 'existing hook' .git/hooks/commit-msg.backup.*/commit-msg
  bash scripts/install-hooks.sh
  message="$temp_root/proposed message"
  printf 'accepted\n' >"$message"
  .git/hooks/commit-msg "$message"
  printf 'rejected\n' >"$message"
  expect_failure "rejected commit message blocks the commit" .git/hooks/commit-msg "$message"
  # The staged tree includes packages.el with its declaration header.
  .git/hooks/pre-commit >"$temp_root/output" 2>&1 || { cat "$temp_root/output"; exit 1; }
  cp sections/input.el "$temp_root/input.el"
  # Keep the purpose comment on line two so only the cookie check fails.
  sed '1s/lexical-binding: t/lexical-binding: nil/' "$temp_root/input.el" >sections/input.el
  git add sections/input.el
  cp "$temp_root/input.el" sections/input.el
  expect_failure "staged missing cookie survives unstaged fix" .git/hooks/pre-commit
  grep -F 'sections/input.el: Missing lexical-binding cookie' "$temp_root/output" >/dev/null
  git add sections/input.el
  printf '\nActive example: %s\n' 'doom clean' >>README.md
  .git/hooks/pre-commit >/dev/null 2>&1
  git add README.md
  sed -i '$d' README.md
  expect_failure "staged stale guidance survives unstaged fix" .git/hooks/pre-commit
  grep -F 'STALE: README.md' "$temp_root/output" >/dev/null
  git add README.md
  printf '%s\n' 'printf "dispatcher refreshed\\n"' >scripts/pre-commit-hook.sh
  .git/hooks/pre-commit >"$temp_root/output" 2>&1
  grep -F 'dispatcher refreshed' "$temp_root/output" >/dev/null
  git restore --worktree scripts/pre-commit-hook.sh
)

printf '=== Stale-guidance suppression contract ===\n'
# shellcheck disable=SC2016 # Deliberate literal backticks in Markdown fixtures.
printf '%s\n' \
  '' \
  'Historical example: `doom clean` <!-- stale-check: allow -->' \
  >>"$fixture/README.md"
(cd "$fixture" && bash scripts/check-stale-patterns.sh >/dev/null)
# shellcheck disable=SC2016 # Deliberate literal backticks in Markdown fixtures.
printf '%s\n' 'Active example: `doom clean`' >>"$fixture/README.md"
expect_failure "active stale guidance is rejected" \
  bash -c "cd '$fixture' && bash scripts/check-stale-patterns.sh"

printf '=== Cross-reference contract ===\n'
sed -i '$d' "$fixture/README.md"
printf 'test\n' >"$fixture/references/space file.md"
printf '\nSee [present](<references/space file.md>) and [encoded](references/space%%20file.md).\n' >>"$fixture/README.md"
(cd "$fixture" && bash scripts/check-stale-patterns.sh >/dev/null)
sed -i '$d' "$fixture/README.md"
printf '\nSee [missing](<references/missing file.md>).\n' >>"$fixture/README.md"
expect_failure "missing angle-bracketed path is rejected" \
  bash -c "cd '$fixture' && bash scripts/check-stale-patterns.sh"
grep -F 'references/missing file.md' "$temp_root/output" >/dev/null

sed -i '$d' "$fixture/README.md"
# Bounded non-goals: anchors, external URLs, and external mailto are ignored;
# local file targets with fragments resolve by file path.
printf '\n[anchor](#local-section) [external](https://example.com/path) [mail](mailto:test@example.com) [fragmented](<references/space file.md#heading>)\n' >>"$fixture/README.md"
(cd "$fixture" && bash scripts/check-stale-patterns.sh >/dev/null)
sed -i '$d' "$fixture/README.md"
# Local image/link targets are still checked when present.
printf '\n![missing image](references/missing-image.png)\n' >>"$fixture/README.md"
expect_failure "missing local image path is rejected" \
  bash -c "cd '$fixture' && bash scripts/check-stale-patterns.sh"
grep -F 'references/missing-image.png' "$temp_root/output" >/dev/null
sed -i '$d' "$fixture/README.md"

printf '\nSee [wrong relative target](README.md).\n' >>"$fixture/references/jinx.md"
expect_failure "nested Markdown link does not resolve against repository root" \
  bash -c "cd '$fixture' && bash scripts/check-stale-patterns.sh"
grep -F 'references/jinx.md:' "$temp_root/output" >/dev/null
sed -i '$d' "$fixture/references/jinx.md"

printf '=== Script inventory contract ===\n'
printf '#!/usr/bin/env bash\n' >"$fixture/scripts/unregistered-example.sh"
expect_failure "unregistered script is rejected" \
  bash -c "cd '$fixture' && bash scripts/check-stale-patterns.sh"
rm -f "$fixture/scripts/unregistered-example.sh"

printf '=== Skill identity contract ===\n'
sed -i 's/^name: doom-emacs$/name: wrong-name/' "$fixture/.agents/skills/doom-emacs/SKILL.md"
expect_failure "skill name must match its directory" \
  bash -c "cd '$fixture' && bash scripts/check-stale-patterns.sh"
grep -F 'SKILL.md name does not match its directory' "$temp_root/output" >/dev/null


printf 'All offline contracts passed.\n'
