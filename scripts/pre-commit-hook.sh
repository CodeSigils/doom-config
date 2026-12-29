#!/usr/bin/env bash
# The installed dispatcher runs this implementation from the checkout.
# Usage: git calls this automatically on commit; run it directly for a dry check.
set -euo pipefail

# Where to report violations -- use stderr so regular commit messages remain
# visible and git plumbing is unaffected.
exec 1>&2

# Read the exact commit snapshot, including partially staged files. Preserve
# Git's index for the validator's staged-path advisory checks.
GIT_DIR=$(git rev-parse --absolute-git-dir)
GIT_INDEX_FILE=$(git rev-parse --path-format=absolute --git-path index)
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
snapshot="$scratch/tree"
git checkout-index --all --prefix="$snapshot/"
export GIT_DIR GIT_INDEX_FILE GIT_WORK_TREE="$snapshot"
cd "$snapshot"

if ! bash scripts/check-stale-patterns.sh; then
    printf '\nBLOCKING: documentation or script validation failed. Fix before committing.\n'
    exit 1
fi

# -------- Python compile-all (always run) --------

if ! python3 -m compileall -q scripts/ 2>/dev/null; then
    printf '\nBLOCKING: Python syntax error in scripts/. Fix before committing.\n'
    exit 1
fi

# -------- Elisp checks --------

# check <pattern> <message> <files>
# Grep each file for <pattern>.  Print <message> for every match.
# Returns 1 if any file matched, 0 if none did.
check() {
    local pattern="$1" msg="$2"
    shift 2
    local rc=0 file
    for file in "$@"; do
        # grep -n with no match exits 1 (valid) or >1 (error)
        if grep -nF -- "$pattern" "$file" 2>/dev/null; then
            printf '  >> %s: %s\n\n' "$file" "$msg"
            rc=1
        fi
    done
    return "$rc"
}

git diff --cached --name-only -z --diff-filter=ACMR -- '*.el' >"$scratch/el-staged"
mapfile -d '' -t FILES <"$scratch/el-staged"
if [ ${#FILES[@]} -eq 0 ]; then
    exit 0
fi

BLOCKED=0

printf '== Doom config best-practices check (%d .el file(s)) ==\n' "${#FILES[@]}"

# --- Blocking violations (must-fix) ---
# check returns 1 when a violation is found; || BLOCKED=1 handles it.

check 'with-eval-after-load' \
    'Use (after! ...) instead of with-eval-after-load (best-practices.md §1)' \
    "${FILES[@]}" || BLOCKED=1

check "featurep!" \
    'featurep! is deprecated; use (modulep! ...) instead (best-practices.md §1)' \
    "${FILES[@]}" || BLOCKED=1

check '(setq-default ' \
    'Use setq! instead of setq-default (best-practices.md §1)' \
    "${FILES[@]}" || BLOCKED=1

check '(define-key ' \
    'Use (map! ...) instead of define-key (best-practices.md §1, §6)' \
    "${FILES[@]}" || BLOCKED=1

check '(advice-add ' \
    'Use (defadvice! ...) instead of defun + advice-add (best-practices.md §1)' \
    "${FILES[@]}" || BLOCKED=1

# Doom's package declaration file has its own no-byte-compile header.
for file in "${FILES[@]}"; do
    [[ "$file" == packages.el ]] && continue
    if ! head -n 1 -- "$file" | grep -Eq -- '-\*-.*lexical-binding:[[:space:]]*t([;[:space:]]|$).*-\*-'; then
        printf '  >> %s: Missing lexical-binding cookie on line 1\n' "$file"
        BLOCKED=1
    fi
done

if [ "$BLOCKED" -ne 0 ]; then
    printf '\nBLOCKING violations found. Fix the staged files and retry.\n'
    exit 1
fi

printf 'OK\n'
exit 0
