#!/usr/bin/env bash
# install-hooks.sh: Install pre-commit hook into .git/hooks/.
# Usage: bash scripts/install-hooks.sh
# Run from repo root or any subdirectory.
set -euo pipefail

# shellcheck source=scripts/config.sh
. "$(dirname "$0")/config.sh"
cd "$REPO_ROOT"
if [[ ! -e .git || ! -f scripts/pre-commit-hook.sh ]]; then
    printf 'Missing repository or hook implementation.\n' >&2
    exit 1
fi
if git config --get core.hooksPath >/dev/null; then
    printf 'Custom core.hooksPath configured. Review it before installing.\n' >&2
    exit 1
fi

hook=$(git rev-parse --git-path hooks/pre-commit)
mkdir -p "$(dirname "$hook")"
dispatcher=$(mktemp "$hook.new.XXXXXXXX")
trap 'rm -f "$dispatcher"' EXIT
printf '%s\n' '#!/usr/bin/env bash' 'exec bash scripts/pre-commit-hook.sh' >"$dispatcher"
chmod 755 "$dispatcher"
if [[ -f "$hook" && -x "$hook" ]] && cmp -s "$dispatcher" "$hook"; then
    printf 'Hook dispatcher is current.\n'
    exit 0
fi
if [[ -e "$hook" || -L "$hook" ]]; then
    backup=$(mktemp -d "$hook.backup.XXXXXXXX")
    cp -Pp "$hook" "$backup/pre-commit"
    printf 'Previous hook saved to %s/pre-commit\n' "$backup"
fi
mv -f "$dispatcher" "$hook"
printf 'Installed dispatcher at %s\n' "$hook"
