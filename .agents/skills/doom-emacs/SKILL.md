---
name: doom-emacs
description: Configure, review or troubleshoot this CodeSigils/doom-config checkout, including its Doom modules, keybindings and Emacs Lisp. Skip general Emacs questions and unrelated Doom installations.
---

# Doom Emacs

Identify the target checkout from the request, working directory and `DOOMDIR`.
Resolve links from the target’s repository copy of this skill, even when discovered through a symlink. Use its [AGENTS.md](../../../AGENTS.md)
for scope, approval and checks. Run commands at its root. If the checkout is
unavailable, say which configuration evidence is missing.

## Quick Index

For config additions, changes and regressions, start with the
[load sequence](domains/ARCHITECTURE.md#trace-the-load-sequence) and
[Emacs messages](domains/TROUBLESHOOTING.md#inspect-emacs-messages).
Then open only the relevant row. Domain paths are relative to this skill.

| Task                                                       | Start here                                                                                                                                                              |
| ---------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Identify a setting, module or flag                         | `init.el`, [`domains/ARCHITECTURE.md`](domains/ARCHITECTURE.md) and [profile summary](../../../PROFILE.md)                                                              |
| Review language flags or missing packages                  | [Activation checks](../../../references/environment-setup.md#review-language-activations) and [user proposals](../../../references/proposals.md)                        |
| Diagnose JavaScript or TypeScript file detection           | [File associations](../../../references/environment-setup.md#javascript-and-typescript) and [snippet inheritance](../../../references/yasnippets.md#inheritance)        |
| Evaluate `+tree-sitter` or diagnose a missing parser       | [One-language adoption criteria](../../../references/tree-sitter.md#adoption-criteria) and [parser checks](../../../references/tree-sitter.md#what-controls-activation) |
| Inspect an existing Emacs client or server                 | [Running session checks](domains/TROUBLESHOOTING.md#connecting-to-a-running-session)                                                                                    |
| Verify a Doom API or find installed documentation          | [Source finder](../../../references/INDEX.md#source-finder) and the named [API heading](../../../DOOM-API.md)                                                           |
| Write Lisp or find a manual                                | [`domains/ELISP.md`](domains/ELISP.md)                                                                                                                                  |
| Check key conflicts, overwritten values or duplicate hooks | [Collision checks](domains/ELISP.md#collision-checks)                                                                                                                   |
| Add a module, package, hook or key                         | [`domains/PROCEDURES.md`](domains/PROCEDURES.md) sections A–E                                                                                                           |
| Diagnose startup, completion, Eglot or a workflow          | [`domains/TROUBLESHOOTING.md`](domains/TROUBLESHOOTING.md) and [behavioral tests](../../../README.md#behavioral-tests)                                                  |
| Set up dependencies or recover packages                    | [Environment](../../../references/environment-setup.md) or [package lifecycle](../../../references/package-management.md)                                               |
| Review design or documentation                             | [Review criteria](../../../references/best-practices.md) or [ownership map](../../../references/drift-prevention.md)                                                    |
| Change skill scope or discovery                            | [Fresh-session checks](../../../references/drift-prevention.md#fresh-session-checks)                                                                                    |
| Edit or diagnose snippets                                  | [Authoring and inventory](../../../references/yasnippets.md) and [registration checks](../../../references/snippet-validation.md#validation-procedure)                  |
| Inspect spelling or frame behavior                         | [Jinx](../../../references/jinx.md) or [frames](../../../references/frame-geometry.md)                                                                                  |

## From question to recommendation

For a known symbol or module, use a narrow query to locate its owner.

```sh
bash scripts/ai-context.sh --lookup 'add-hook!'
bash scripts/ai-context.sh --module editor/format
```

Read the installed definition or flag branch and a matching use. Check the
affected buffer after the real trigger. A defined helper may be a no-op
for a disabled module.

Cite the decisive path and symbol or help topic. Separate local preferences
from framework requirements. Use the [proposal guide](../../../references/proposals.md)
when a finding calls for a recommendation or user decision. For authorized
edits follow [the workflow](../../../AGENTS.md#agent-workflow).

## Doom API Essentials (Compact)

`DOOM-API.md` owns syntax and examples. Choose by intent.

- **`after!`** — run configuration when the feature loads. Ensure something loads it.
- **`use-package!`** — configure a package, including autoload triggers and pre-load settings. Declare additional Emacs packages in `packages.el`.
- **`map!`** — bind in `sections/keys.el`. Check the prefix and command in the active state first.
- **`set-company-backend!`** — set the complete mode entry. Preserve file completion.
- **`add-hook!`** — quote full hook names, e.g. `(add-hook! 'prog-mode-hook #'rainbow-delimiters-mode)`. Quoted mode names are literal variables.
- **`setq-hook!`** — set buffer-local values. Check for [duplicate assignments](../../../DOOM-API.md#setq-hook--hook-local-variable).
- **`load!`** — resolve relative to the executing file by default, e.g. `(load! "sections/org")` from `config.el`.
- **`modulep!`** — test enabled modules and flags.
- **`set-popup-rule!`** — target transient buffers narrowly.
- **`setq!`** — set global options through custom setters or default top-level values.

## Scripts

The table lists entry points under `scripts/`. The shared shell support library
is `scripts/config.sh`. Python files beginning with `_` are internal libraries.

| Script                     | Purpose                                                             | When to run                                                     |
| :------------------------- | :------------------------------------------------------------------ | :-------------------------------------------------------------- |
| `check-stale-patterns.sh`  | Run documentation, script, domain, and section inventory validation | Before committing documentation or scripts                      |
| `validate-docs.py`         | Run documentation checks and staged-change advisories               | Called by `check-stale-patterns.sh`                             |
| `run-offline-contracts.sh` | Test source lookups, hooks and documentation contracts              | Before committing script changes                                |
| `ai-context.sh`            | Find definitions and modules or report diagnostics                  | `--lookup SYMBOL`, `--module CATEGORY/NAME` or optional context |
| `install-hooks.sh`         | Install both hooks and the pinned attribution checker               | `bash scripts/install-hooks.sh` in a trusted clone              |
| `pre-commit-hook.sh`       | Validate a temporary snapshot of staged content                     | Automatically on every commit (via git hook)                    |
