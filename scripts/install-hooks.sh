#!/usr/bin/env bash
# install-hooks.sh: Install the staged-tree and commit-message hooks.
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

# ai-repo-sanitize v0.3.0. Keep the executable private to this clone.
source_url=git+https://github.com/CodeSigils/ai-repo-sanitize@1e86828d2015484726ca92f07a723338d65ed5ec
guard="$(git rev-parse --path-format=absolute --git-common-dir)/attribution"
export UV_TOOL_DIR="$guard/tools" UV_TOOL_BIN_DIR="$guard/bin"
uv tool install --quiet "$source_url"
"$guard/bin/ai-repo-sanitize" --version

install_dispatcher() (
    local name=$1 hook dispatcher backup
    hook=$(git rev-parse --git-path "hooks/$name")
    mkdir -p "$(dirname "$hook")"
    dispatcher=$(mktemp "$hook.new.XXXXXXXX")
    trap 'rm -f "$dispatcher"' EXIT
    cat >"$dispatcher"
    chmod 755 "$dispatcher"
    if [[ -f "$hook" && ! -L "$hook" && -x "$hook" ]] && cmp -s "$dispatcher" "$hook"; then
        printf '%s dispatcher is current.\n' "$name"
        return
    fi
    if [[ -e "$hook" || -L "$hook" ]]; then
        backup=$(mktemp -d "$hook.backup.XXXXXXXX")
        cp -Pp "$hook" "$backup/$name"
        printf 'Previous hook saved to %s/%s\n' "$backup" "$name"
    fi
    mv -f "$dispatcher" "$hook"
    printf 'Installed dispatcher at %s\n' "$hook"
)

install_dispatcher pre-commit <<'HOOK'
#!/usr/bin/env bash
exec bash scripts/pre-commit-hook.sh
HOOK

install_dispatcher commit-msg <<'HOOK'
#!/usr/bin/env bash
set -euo pipefail
common=$(git rev-parse --git-common-dir)
exec "$common/attribution/bin/ai-repo-sanitize" check --message-file "$1"
HOOK
