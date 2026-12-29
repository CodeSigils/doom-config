# Doom Emacs Configuration

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![CI](https://github.com/CodeSigils/doom-config/actions/workflows/ci.yml/badge.svg)](https://github.com/CodeSigils/doom-config/actions/workflows/ci.yml)
[![CodeQL](https://github.com/CodeSigils/doom-config/actions/workflows/github-code-scanning/codeql/badge.svg)](https://github.com/CodeSigils/doom-config/actions/workflows/github-code-scanning/codeql)

See [SECURITY.md](SECURITY.md) for private reporting, security scope and checkout trust.

My personal Doom Emacs configuration for Org, GTD and software development.
It uses Company for completion and organizes the Emacs Lisp by feature.

## Quick Start

Install [Doom Emacs](https://github.com/doomemacs/core) first. Use an empty
destination and back up any existing private configuration. Review the checkout
before running it, especially the notes paths in `sections/org.el`, fonts in
`sections/appearance.el` and [dictionary requirements](references/jinx.md).

```sh
git clone https://github.com/CodeSigils/doom-config.git ~/.config/doom
cd ~/.config/doom
```

After review, run `doom sync` and `doom doctor`, then start a fresh Emacs.
If `doom` is missing from `PATH`, use `~/.config/emacs/bin/doom`. An existing
Emacs server keeps its loaded configuration when a new client connects.

If you're an AI agent working in this repo, read [`AGENTS.md`](AGENTS.md) first for policy and its [Reference Map](AGENTS.md#reference-map), then consult the profile, skill, and API guidance relevant to the task.

For setup on a new machine, use the enabled-workflow dependency and recovery
guidance in [environment setup](references/environment-setup.md).

## Agent Skill

I use Codex and OpenCode to maintain this configuration. The [Doom skill](.agents/skills/doom-emacs/SKILL.md)
guides agents through the installed Doom source, local policies and validation
scripts. You can use the configuration without either tool.
For local discovery, link `~/.agents/skills/doom-emacs` to the repository's
`.agents/skills/doom-emacs` directory using an absolute target. The repository
is the canonical source. The link does not copy or synchronize files.
The skill routes this checkout's tasks to the relevant references.
For example, use it to investigate a missing Company backend here. A general
question about Lisp closures or a different Doom installation needs no local policy.

## File Layout

| Path                         | Purpose                                                                          |
| ---------------------------- | -------------------------------------------------------------------------------- |
| `init.el`                    | Module declarations (single `doom!` form)                                        |
| `packages.el`                | Package declarations (`package!` forms)                                          |
| `config.el`                  | Thin loader with universal defaults and section `load!` calls                    |
| `sections/appearance.el`     | Font, theme, line numbers                                                        |
| `sections/spellcheck.el`     | Jinx spell-checking                                                              |
| `sections/input.el`          | Greek input method                                                               |
| `sections/org.el`            | Org, Org-Roam, Org-Roam-UI                                                       |
| `sections/completion.el`     | Company backends, dabbrev                                                        |
| `sections/navigation.el`     | Browser, window management, popups, frame                                        |
| `sections/ui.el`             | Markdown wrapping and guide, Dirvish, which-key, smartparens, rainbow-delimiters |
| `sections/formatting.el`     | Ruff (Python), Prettier (Markdown)                                               |
| `sections/keys.el`           | All keybindings (loaded last)                                                    |
| `snippets/`                  | Yasnippet templates per major-mode                                               |
| `scripts/`                   | Repo tooling (validation and CI)                                                 |
| `tests/`                     | Portable and Doom-specific ERT checks                                            |
| `references/`                | Source finder, topic guides and documentation ownership                          |
| `.agents/skills/doom-emacs/` | Agent skill with domain files for depth                                          |

The section rows follow `config.el` load order. Deferred forms and mode hooks
can run later. See the [load sequence](.agents/skills/doom-emacs/domains/ARCHITECTURE.md#trace-the-load-sequence).

Add new settings and hooks to the matching section file. Add new keybindings to
`sections/keys.el`. Register a new section file with `(load! ...)` in `config.el`.

```mermaid
flowchart LR
  Inspect[Trace load order and check Emacs messages] --> Evidence[Confirm the affected behavior]
  Evidence --> Work[Make authorized changes or report findings]
  Work --> Verify[Repeat the trigger and compare messages and behavior]
  Verify --> Reconcile[Reconcile references and skill guidance when warranted]
```

See [Agent Workflow](AGENTS.md#agent-workflow) for the full procedure.

## Local validation

In a trusted clone with Bash, Git, Python 3, PyYAML and uv, run
`bash scripts/install-hooks.sh`. Review existing custom hooks first. The
installer backs up replaced hooks and refuses a custom `core.hooksPath`.
It downloads [ai-repo-sanitize v0.3.0](https://github.com/CodeSigils/ai-repo-sanitize/releases/tag/v0.3.0)
at a pinned commit into the clone's Git directory. Run it again after a
pin change or if the local tool is missing. Normal commits work offline.

- `pre-commit` follows `scripts/pre-commit-hook.sh` and validates a temporary
  copy of the staged tree, including partially staged files.
- `commit-msg` checks the proposed message for known AI co-author and branding
  patterns. Review any match and preserve legitimate human credit. CI checks
  the full history reachable from the event. Neither check rewrites history.

To check unstaged documentation, use `bash scripts/check-stale-patterns.sh`.

## Behavioral tests

Run these commands from the repository root. CI runs the portable input test.
Run the snippet tests separately with
installed Yasnippet and just this checkout's templates. For the integration
suite, start a separate Emacs after syncing Doom. Load the three test files
and run `M-x ert RET ^user-test/ RET`.

```sh
emacs -Q --batch -l sections/input.el -l tests/input-tests.el -f ert-run-tests-batch-and-exit
emacs -Q --batch -L "$HOME/.config/emacs/.local/straight/repos/yasnippet" \
  -l tests/snippet-tests.el --eval '(yas-load-directory (expand-file-name "snippets"))' \
  -f ert-run-tests-batch-and-exit
EMACS_SERVER_NAME="doom-tests-$$" emacs -l "$PWD/tests/input-tests.el" -l "$PWD/tests/doom-tests.el" -l "$PWD/tests/snippet-tests.el"
```

The Doom tests check Markdown file candidates and delimiters, geometry storage,
split priority, keybindings in active modes, Jinx scope, Org completion and
display settings, formatter mappings, a documented hook and
[file associations, snippet inheritance and expansion](references/snippet-validation.md#registration-findings).
The file association test uses `set-auto-mode` in temporary buffers. Also [exercise affected workflows](.agents/skills/doom-emacs/domains/TROUBLESHOOTING.md#workflow-smoke-checks)
for save behavior, live servers and graphical placement.

## Agent Script Awareness

Use the [source finder](references/INDEX.md#source-finder) for fast local queries.
For example, `bash scripts/ai-context.sh --lookup 'setq!'` locates the installed
definition, while `bash scripts/ai-context.sh --module lang/go` lists module files.

See the [script inventory](.agents/skills/doom-emacs/SKILL.md#scripts) for
entry points, [Agent Workflow](AGENTS.md#agent-workflow) for required checks
and [documentation ownership](references/drift-prevention.md) for what they cover.

Every pull request targeting `master` and every push to it runs the attribution
check on the full ancestry of the tested commit, independent of changed paths.
The protected branch requires a current pull request and passing checks.
CI validates documentation for Markdown, snippets, Elisp and script changes.
It runs offline contracts for scripts, ShellCheck for shell changes, and
`check-parens` plus the input test for Elisp. When a workflow changes or the
runner lacks the previous push tip, CI runs all jobs and checks every tracked
Elisp file.

## Notable Enabled Modules

See [`PROFILE.md`](PROFILE.md) for the full module table with flags by category, and [`DOOM-API.md`](DOOM-API.md) section 3 for how the module system
works. `init.el` is the source of truth.

Not currently enabled: Doom's `mu4e`, `irc`, `rss`, `rest`, `web`, `treemacs`, `nav-flash`, `multiple-cursors`,
`rotate-text`, and `editorconfig` modules are commented out in `init.el`.

## Key Features

- **Company completion** with file path expansion — `company-files` added to programming, configuration, text,
  Org, and Markdown mode backends; Markdown inline-code and link delimiters are preserved when completing paths
- **Split config layout** — `config.el` is a thin loader with universal defaults; per-feature config lives under
  `sections/*.el`, and all keybindings live in `sections/keys.el`
- **Dirvish** — `SPC d d` launches `dirvish-dwim`
- **Jinx spell checking** — fast Enchant-backed spell checking for prose and code comments/strings
- **Org mode** — org-roam, org-roam-ui, and org-tempo (`<s` Tab for src blocks)
- **Popup targets** — targeted rules for help, apropos, warnings, backtraces, messages, completions, compilation/shell
  command output, and `*doom:*` buffers
- **[TypeScript editing](references/environment-setup.md#javascript-and-typescript)** — `.ts` opens in `typescript-mode` and uses Prettier on save. JavaScript uses `js-mode`. See the [Tree-sitter decision](references/tree-sitter.md#javascript-and-typescript) for JSX/TSX. JavaScript language services are disabled.
- **Snippets** — see the [template inventory](references/yasnippets.md#snippet-inventory) and [JavaScript and TypeScript inheritance](references/yasnippets.md#inheritance)
- **Defensive setup** — `fboundp` guards on optional packages, `delete-by-moving-to-trash` globally

## Optional System Dependencies

`doom doctor` reports missing optional tools for some enabled modules and workflows. Install only what you use.

| Tool or package                        | Used by                       | Notes                                         |
| :------------------------------------- | :---------------------------- | :-------------------------------------------- |
| Symbola or equivalent Unicode font     | Doom font checks              | Optional fallback symbol font                 |
| `ansible`                              | `:tools ansible`              | Needed for Ansible editing helpers            |
| `dockfmt`                              | `:tools docker`               | Formats Dockerfiles                           |
| Markdown compiler                      | Markdown preview/export       | Use the compiler expected by your Doom setup  |
| `maim`, `scrot`, or `gnome-screenshot` | org-download clipboard images | Needed only for `org-download-clipboard`      |
| `pyflakes`                             | Python import helpers         | See the installed Python module doctor checks |
| `isort`                                | Python import sorting         | Ruff handles format-on-save here              |
| `pipenv`                               | Python environments           | Only needed for Pipenv projects               |
| `nosetests`                            | Python test runner            | Only needed for projects using nose           |

Go, Python, shell, and YAML LSP support also requires a suitable language server
visible to Emacs. See the [LSP troubleshooting guide](.agents/skills/doom-emacs/domains/TROUBLESHOOTING.md#lsp-not-working)
and the [workflow smoke checks](.agents/skills/doom-emacs/domains/TROUBLESHOOTING.md#workflow-smoke-checks).

## Maintenance

Before an explicitly requested upgrade, follow [framework update and recovery](references/package-management.md#framework-update).
See [environment setup](references/environment-setup.md#notes-and-recovery) for separate user data and notes.

## Useful keys

- `SPC s p` searches the project. `SPC S g` toggles Greek input.
- With Jinx active, use `SPC S c` or `M-$` to correct, `SPC S n` and `SPC S p` to navigate, and `C-M-$` to select languages.
- In Markdown and GFM, `SPC m i I` inserts an image, `SPC m i i` inserts italics and `SPC m i l` inserts a link. Use `M-SPC m` in insert state.
