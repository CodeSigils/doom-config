#!/usr/bin/env bash
# ai-context.sh — Gather context for asking AI about Doom Emacs config
# Usage: ./scripts/ai-context.sh [--include-file PATH | --lookup SYMBOL | --module CATEGORY/NAME]
set -euo pipefail
# shellcheck source=scripts/config.sh
. "$(dirname "$0")/config.sh"

# Narrow lookups stay in the target checkout and never collect personal context.
if [[ ${1:-} == --lookup || ${1:-} == --module ]]; then
  cd "$REPO_ROOT"
  doom_root=${EMACSDIR:-"$HOME/.config/emacs"}
  [[ $# == 2 && -d "$doom_root/lisp" && -d "$doom_root/modules" ]] || {
    printf 'Supply one query and set EMACSDIR to the installed Doom checkout.\n' >&2
    exit 2
  }
  if [[ $1 == --module ]]; then
    [[ $2 =~ ^[a-z0-9_-]+/[a-z0-9_-]+$ && -d "$doom_root/modules/$2" ]] || {
      printf 'Expected an installed module such as editor/format.\n' >&2
      exit 2
    }
    module="$doom_root/modules/$2"
    printf 'Check enabled flags in init.el, then inspect %s/\n' "$module"
    for file in "$module"/{README.org,init.el,config.el,packages.el,doctor.el,autoload.el,autoload,+*.el}; do
      if [[ -e "$file" ]]; then printf '%s\n' "$file"; fi
    done
    exit 0
  fi
  [[ $2 =~ ^[[:alnum:]_+!:/-]+$ ]] || {
    printf 'Expected a Doom symbol such as add-hook!\n' >&2
    exit 2
  }
  symbol=${2//+/\\+}
  printf 'Installed definitions in %s\n' "$doom_root"
  grep -rEn --include='*.el' "^\\((cl-)?def(macro|un|subst|var|custom|const|alias|varalias|ine-minor-mode)[[:space:]]+'?$symbol([[:space:]]|$)" "$doom_root/lisp" "$doom_root/modules" || {
    [[ $? == 1 ]] || exit 2
    printf 'No direct match. Check C-h f, C-h v, locate-library and the package source.\n'
  }
  printf 'Guide, demos and usage (up to two matches per file)\n'
  sources=(DOOM-API.md config.el sections/*.el)
  if [[ -f "$doom_root/lisp/demos.org" ]]; then sources+=("$doom_root/lisp/demos.org"); fi
  grep -nHF -m 2 -- "$2" "${sources[@]}" || [[ $? == 1 ]]
  exit 0
fi

cd "$DOOMDIR"
FILE=""
while [[ "$#" -gt 0 ]]; do
  case "$1" in
    --include-file)
      [[ "$#" -ge 2 ]] || {
        printf 'Error: --include-file requires a path\n' >&2
        exit 2
      }
      FILE="$2"
      shift 2
      ;;
    --help)
      printf 'Usage: %s [--include-file PATH | --lookup SYMBOL | --module CATEGORY/NAME]\n' "$0"
      exit 0
      ;;
    *)
      printf 'Error: unknown argument: %s\n' "$1" >&2
      printf 'See --help for lookup and context options.\n' >&2
      exit 2
      ;;
  esac
done

printf '=== Doom Emacs Config Context ===\n\n'
printf '**Doom Version:**\n'
doom_command=""
if command -v doom >/dev/null 2>&1; then
  doom_command=$(command -v doom)
elif [[ -x "$HOME/.config/emacs/bin/doom" ]]; then
  doom_command="$HOME/.config/emacs/bin/doom"
fi
if [[ -n "$doom_command" ]]; then
  "$doom_command" version 2>/dev/null || printf '  (doom version failed)\n'
else
  printf '  (doom command not found)\n'
fi
printf '\n'
printf '**Source Git State:**\n'
printf '  HEAD: %s\n' "$(git log -1 --oneline --decorate)"
git status --short
printf '\n'


if [[ -n "$FILE" ]]; then
    printf '**File Being Edited:** %s\n' "$FILE"
    if [[ -f "$FILE" ]]; then
        printf '\n**File Content (first 80 lines):**\n'
        head -80 "$FILE"
    else
        printf '  (file does not exist yet)\n'
    fi
    printf '\n'
fi
printf '**Relevant Config Files:**\n'
for f in init.el config.el packages.el; do
    if [[ -f "$f" ]]; then
        printf '  %s (%s lines)\n' "$f" "$(wc -l < "$f")"
    fi
done
printf '\n'
printf '**Active init.el Declarations:**\n'
if [[ -f init.el ]]; then
    awk '
      /^[[:space:]]*;/ { next }
      /^[[:space:]]+[(]?[[:alnum:]+-]+/ {
        line = $0
        sub(/^[[:space:]]+/, "", line)
        print "  " line
      }
    ' init.el
else
    printf '  (init.el not found)\n'
fi
printf '\n'
printf '**Tool Availability:**\n'
for tool in git emacs python3 shellcheck prettier ruff marked gopls pylsp pyright-langserver basedpyright-langserver bash-language-server yaml-language-server; do
    if command -v "$tool" >/dev/null 2>&1; then
        printf '  %-12s %s\n' "$tool" "$(command -v "$tool")"
    else
        printf '  %-12s (not found)\n' "$tool"
    fi
done
printf '\n'
printf '**Emacs Version:**\n'
if command -v emacs >/dev/null 2>&1; then
    emacs --version | head -n 1
else
    printf '  (emacs not found)\n'
fi
printf '\n'
printf '**Running Emacs Tool Availability:**\n'
if command -v emacsclient >/dev/null 2>&1 &&
    emacsclient -e '(mapcar (lambda (tool) (cons tool (executable-find tool))) (quote ("ruff" "prettier" "marked" "gopls" "pylsp" "pyright-langserver" "basedpyright-langserver" "bash-language-server" "yaml-language-server")))' 2>/dev/null; then
    :
else
    printf '  (no accessible Emacs server; shell availability may differ from Emacs exec-path)\n'
fi
printf '\n'
printf '**Recent Commits:**\n'
git log --oneline -5
printf '\n'
printf '=== End Context ===\n\n'
printf 'Copy the above and paste into your AI prompt, then add:\n'
printf '  - What you are trying to achieve\n'
printf '  - What you have already tried\n'
printf '  - Any error messages\n'
if [[ -z "$FILE" ]]; then
    printf '  - Add --include-file PATH only when sharing file content is appropriate\n'
fi
