# Doom Package Management Reference

Purpose: document Doom's package lifecycle — declaration, installation,
configuration, update, and troubleshooting — so agents can manage packages
correctly without guesswork.

## TL;DR — The Doom Package Workflow

```
packages.el:  (package! example-package)
    ↓
sections/<topic>.el: configure with use-package! or after!
    ↓
check-parens → doom sync → doom doctor → restart and exercise the feature
```

---

## 1. Package Declaration with `package!`

Inspect the enabled modules' `packages.el` files and the core
`lisp/packages.el` first. Declare extra packages or overrides in the
private `packages.el`. The installed `package!` macro records metadata.
Installation and builds occur during synchronization.

### Options

| Option      | Use                                                                                       |
| ----------- | ----------------------------------------------------------------------------------------- |
| `:recipe`   | Select or override the source. Put `:branch` and `:files` inside the recipe.              |
| `:pin`      | Request a specific revision. Check the effective pin before diagnosing an update.         |
| `:disable`  | Disable a managed package and its Doom configuration blocks. Core packages are protected. |
| `:built-in` | Account for a library provided by Emacs. See the installed macro for precedence.          |

### Recipe Format

The `:recipe` option uses straight.el's recipe format:

```elisp
;; From GitHub (most common)
(package! my-package
  :recipe (:host github :repo "user/my-package"))

;; With branch and files filter
(package! my-package
  :recipe (:host github :repo "user/my-package"
           :branch "main"
           :files ("*.el" "src/*.el")))

;; Override a built-in package's recipe (inherits other properties)
(package! builtin-package :recipe (:nonrecursive t))
```

The full recipe format is documented at:
https://github.com/radian-software/straight.el#the-recipe-format

### Lookup Reference

| Action                       | Key / Command                                                               |
| ---------------------------- | --------------------------------------------------------------------------- |
| Jump to `package!` docs      | `C-h f package!` (in Emacs)                                                 |
| Inspect Doom packages        | `M-x doom/help-packages`                                                    |
| Find framework configuration | `M-x doom/help-package-config`, then search the private sections separately |
| Check the resolved library   | `M-x locate-library` and the source link in function help                   |
| Browse local repos           | `~/.config/emacs/.local/straight/repos/`                                    |

---

## 2. Package configuration

Use the matching feature section for `use-package!` or `after!`. See the
[Doom API guide](../DOOM-API.md) for loading triggers and examples.

## 3. Synchronization

Follow [Agent Workflow](../AGENTS.md#agent-workflow) for required checks.
The repository also requests sync for config-only edits. Consult
`doom help sync` for the framework's own triggers and installed options.

A sync reconciles packages, autoloads and the selected profile. Package builds
depend on what changed. Native compilation of every package is not guaranteed.
The installed CLI distinguishes `--rebuild`, `--aot`, `-u`, `-U` and `--gc`.
Use ordinary sync for configuration changes. Do not add a blanket update or
cleanup to a routine validation.

## 4. Updating Packages

### Installed Packages

```sh
doom sync -u
```

Updates all installed packages after syncing. Inspect pins and local checkout
changes first; consult `doom help sync` for this installed version.

### Framework Update

Only upgrade on explicit request. First record the configuration and framework
revisions (`git rev-parse HEAD` in each checkout), working-tree status and
baseline `doom doctor` warnings. Preserve a uniquely named configuration backup
including local edits. Record installed package revisions and dirty checkouts
under `~/.config/emacs/.local/straight/repos/`, especially unpinned dependencies
such as compat. Preserve their local work separately.

If a workflow breaks, compare the affected layer to that baseline. A config
backup restores only the configuration. For framework or package regressions,
identify the exact previous revisions and obtain approval before restoring
checkouts. Reconcile package pins before syncing again. Follow [package recovery](#package-recovery)
and check the failed workflow in a fresh session. Notes and attachments have
[separate recovery requirements](environment-setup.md#notes-and-recovery).

For an approved upgrade, run

```sh
doom upgrade
```

Updates the Doom framework itself (core, modules, CLI) plus all packages.
**Must be followed by `doom sync && doom doctor`.**

### Cleanup

```sh
doom gc
```

Removes orphaned repos and builds and compacts package repositories. Inspect
the installed `doom help gc` and affected local work before running it.

---

## 5. Version Pinning and Conflicts

### How Pinning Works

A package can be built into Emacs, pinned by Doom, explicitly unpinned,
or managed through another recipe. Check the core, module and private
declarations plus the installed revision. A custom recipe alone does not
establish which revision is active.

### Unpinning

Use `unpin!` in the private `packages.el` for a specific compatibility need.
This configuration uses `(unpin! compat)` for [Jinx](jinx.md). The declaration
removes the pin constraint. It does not itself fetch or install a revision.
Check the actual source and exercise the dependent feature after changes.

Checked 2026-12-29 against Doom `ac649cce`, specifically `package!` and
`unpin!` in `lisp/doom-lib.el`, the compat declaration in `lisp/packages.el`
and synchronization options in `lisp/cli/sync.el`. Recheck after upgrades.

### When to Re-pin

If a package update breaks compatibility, pin to a known-good commit:

```elisp
(package! some-package :pin "1a2b3c4d5e6f7890")
```

### Diagnosing a version mismatch

A missing function can also indicate a disabled module, a load-order issue
or an outdated build. Compare the loaded file and expected source before
changing pins. Check the earliest sync or build error and the actual recipe.

## 6. Inspecting straight checkouts

For example, inspect the installed Jinx checkout without changing it.

```sh
git -C ~/.config/emacs/.local/straight/repos/jinx rev-parse HEAD
git -C ~/.config/emacs/.local/straight/repos/jinx status --short
```

Source repositories can have limited history. Built-in libraries may have
no straight checkout. Use the [source finder](INDEX.md#source-finder) to
distinguish the loaded build from its source.

## 7. Troubleshooting

### Package recovery

Inspect the exact error and run `doom doctor`. Before changing package checkouts,
inspect their status and preserve local changes. `doom sync` synchronizes the
configuration, including removal of unneeded packages and installation of
needed ones; `doom sync --rebuild` rebuilds installed packages, while
`doom sync -u` updates all installed packages after syncing. Consult `doom help
sync` for the installed version. These are different operations; a broad update
or rebuild should be chosen for the actual problem.

If recovery requires removing a checkout, build tree, or resetting history,
identify the exact target and any local changes first. Do not discard them
without explicit authorization. After an approved recovery, run `doom doctor`
and exercise the affected feature in a fresh session.

---

## 8. Quick Reference

### File Locations

| File / Dir                                         | Purpose                                |
| -------------------------------------------------- | -------------------------------------- |
| `~/.config/doom/packages.el`                       | Package declarations (`package!`)      |
| `~/.config/doom/sections/*.el`                     | Package configuration (`use-package!`) |
| `~/.config/emacs/.local/straight/repos/`           | Cloned source repos                    |
| `~/.config/emacs/.local/straight/build-<version>/` | Version-specific package builds        |

### Command Reference

| Command               | When to Use                                             |
| --------------------- | ------------------------------------------------------- |
| `doom sync`           | After config edits, per `AGENTS.md`                     |
| `doom sync -u`        | Update all installed packages after syncing             |
| `doom doctor`         | After every `doom sync` — validation                    |
| `doom sync --rebuild` | Rebuild installed packages                              |
| `doom upgrade`        | Explicitly requested framework and package upgrade only |
| `doom gc`             | Remove orphaned packages and stale builds               |
