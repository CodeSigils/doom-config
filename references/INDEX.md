# Doom Emacs Reference Index

## Source finder

For config changes, follow the [load sequence](../.agents/skills/doom-emacs/domains/ARCHITECTURE.md#trace-the-load-sequence)
and [message checks](../.agents/skills/doom-emacs/domains/TROUBLESHOOTING.md#inspect-emacs-messages)
first. Use the smallest source that answers the question. Follow
[AGENTS.md](../AGENTS.md) for policy.

```sh
scripts/ai-context.sh --lookup 'add-hook!'
scripts/ai-context.sh --lookup '+format-with'
scripts/ai-context.sh --module editor/format
```

These read-only queries search the installed Doom checkout (`EMACSDIR` or
`~/.config/emacs`) without running Emacs, collecting Git history or accessing
the network. Symbol lookup lists direct definitions and a few usage lines.
Module lookup lists existing entry files. Generated, indented or package
definitions may need runtime help. A missing search result is inconclusive.

Paths in this table are relative to the installed Doom checkout.
For Emacs primitives, local vs default values and missing Info manuals,
go directly to [Emacs Lisp lookup](../.agents/skills/doom-emacs/domains/ELISP.md) and its [manual fallback](../.agents/skills/doom-emacs/domains/ELISP.md#manual-fallback).

| Question                                                        | Read first                                                                                                                      | Confirm with                                                                                       |
| --------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------- |
| Hook quoting, setters, deferred loading or package declarations | `lisp/doom-lib.el` and the matching heading in [DOOM-API.md](../DOOM-API.md)                                                    | `lisp/demos.org`, `C-h f` or `macroexpand-1` on a trusted form                                     |
| Key ownership or Evil state                                     | `lisp/doom-keybinds.el` and `modules/config/default/+evil-bindings.el`                                                          | `C-h k` in the relevant buffer and state, including the prefix                                     |
| Startup or module order                                         | `lisp/doom.el`, `lisp/lib/profiles.el`, generated `doom--startup-modules`                                                       | `doom-profile-init-file` for the running profile and actual `config.el` section order              |
| Deferred loading and mode hooks                                 | `modules/config/use-package/init.el`, feature module and `lisp/doom-start.el`                                                   | Compare `featurep` and effective buffer state before and after the trigger                         |
| Flags and external dependencies                                 | Module README, `init.el`, `config.el`, `packages.el` and `doctor.el` where present                                              | `M-x doom/help-modules` and the actual workflow                                                    |
| Company, format or popup helpers                                | `modules/completion/company/autoload.el`, `modules/editor/format/autoload/settings.el`, `modules/ui/popup/autoload/settings.el` | `M-x doom/help-autodefs`, then inspect buffer-local state                                          |
| Package version or private API                                  | `M-x doom/help-package-config`, `M-x locate-library`, then matching source under `.local/straight/repos/`                       | `C-h f`, `C-h v` and an interaction that exercises the code                                        |
| CLI or reload                                                   | `bin/doom help COMMAND`, `lisp/cli/` or `lisp/lib/config.el`                                                                    | [Package lifecycle](package-management.md) and a fresh session                                     |
| Unknown concept or error                                        | `docs/index.org`, `docs/faq.org`, `M-x doom/help-search`                                                                        | [Troubleshooting](../.agents/skills/doom-emacs/domains/TROUBLESHOOTING.md) and the affected buffer |

For [JavaScript and TypeScript file detection](environment-setup.md#javascript-and-typescript),
start with the selected language module. For `+tree-sitter`, see
[adoption criteria](tree-sitter.md#adoption-criteria),
[grammar readiness and mode remapping](tree-sitter.md#what-controls-activation)
and the [JavaScript and TypeScript findings](tree-sitter.md#javascript-and-typescript).

For an unexpected binding, overwritten value or repeated hook, use the
[collision checks](../.agents/skills/doom-emacs/domains/ELISP.md#collision-checks).

For a new language, changed flag or missing package, follow the
[activation checks](environment-setup.md#review-language-activations) before
[proposing a change](proposals.md).

For example, to decide whether Ruff needs an override, check `(format +onsave)`
in this repo and the `(modulep! +lsp)` guard in `modules/editor/format/config.el`.
The language module's `+lsp` enables language services independently. Keep the
Ruff mode mapping and verify a disposable Python save before suggesting more settings.

Checked 2026-12-29 against Doom `ac649cce`. Recheck definitions on upgrades.
Use the external catalogue below for a specific remaining gap or an explicit
request. Compare versions and report any runtime check you could not perform.

## 1. Official Resources

Use the installed checkout for the active version. The
[documentation at `ac649cce`](https://github.com/doomemacs/core/tree/ac649cce2abd1eb9d6d3f161928f9a7665b63310/docs)
is a fallback for the revision checked here. In Emacs, `M-x doom/help`
resolves Doom-specific Org links.

| Question                | Source                                                                                                                        |
| ----------------------- | ----------------------------------------------------------------------------------------------------------------------------- |
| What changed upstream?  | [Doom core](https://github.com/doomemacs/core) and `M-x doom/help-news`                                                       |
| Is the issue known?     | [Doom issues](https://github.com/doomemacs/core/issues) and [Doom discussions](https://github.com/orgs/doomemacs/discussions) |
| How do I use the CLI?   | `bin/doom help COMMAND` in the Doom checkout                                                                                  |
| How do I contribute?    | `docs/contributing.org` in the Doom checkout                                                                                  |
| Where are API examples? | `lisp/demos.org` in the Doom checkout                                                                                         |

### Inside a running Doom session

- `M-x doom/help` opens `docs/index.org`. Use `doom/help-search` for text and
  `doom/help-modules` for one module. With a prefix argument the latter visits
  the directory. Inspect `lisp/lib/help.el` if command behavior is unclear.
- `doom/help-autodefs` describes Doom helpers. Check the owning module with
  `modulep!` as a disabled module may supply a no-op definition.
- `doom/help-packages` inspects installed package declarations.
  `doom/help-package-config` searches the framework only. Search this checkout’s
  `config.el` and `sections/` separately for private overrides. Compare the loaded
  definition with the source checkout before diagnosing a version mismatch.
- Without a session, read the matching heading under `docs/` or the module
  README and inspect the implementation. Use `bin/doom help COMMAND` for
  CLI syntax. Record which runtime behavior remains untested.

These command entry points were present in graphical Doom `ac649cce` with
Emacs 30.2 on 2026-12-29. Interactive search results depend on the session.

## 2. Local Source Anatomy

This Doom install lives at `~/.config/emacs/`. Key directories:

| Path                                               | Contents                                                         |
| -------------------------------------------------- | ---------------------------------------------------------------- |
| `~/.config/emacs/lisp/`                            | Core Doom libraries (lib/\*.el)                                  |
| `~/.config/emacs/modules/`                         | All module categories + module code                              |
| `~/.config/emacs/modules/<cat>/<mod>/`             | Individual module (config.el, packages.el, etc)                  |
| `~/.config/emacs/static/`                          | Template example files                                           |
| `~/.config/emacs/profiles/`                        | Profile system for multi-config switching                        |
| `~/.config/emacs/docs/`                            | Official docs in org format                                      |
| `~/.config/emacs/.local/straight/repos/`           | Cloned package repos (read source here)                          |
| `~/.config/emacs/.local/straight/build-<version>/` | Version-specific package builds; inspect the installed directory |
| `~/.config/emacs/.local/cache/`                    | Cache files (eln-cache, etc)                                     |
| `~/.config/emacs/.local/state/`                    | Persistent state (savehist, recentf, etc)                        |

## 2.1 Repository Security Policy

This repository's security reporting scope and handling expectations live in
[`SECURITY.md`](../SECURITY.md). It covers config/script/CI/agent-guidance
risks in this repo, including trust in the checkout used by the [hook dispatcher](../README.md#local-validation); upstream Doom/Emacs/package vulnerabilities should be
reported upstream when appropriate.

## 3. Module Documentation

Use the [source finder](#source-finder) to locate a module. Search the module directory for a flag such as `+lsp` to find inline checks and supporting files.

See the [profile](../PROFILE.md#modules-enabled-by-category) for enabled categories.
Use the installed `static/init.example.el` for the template and `init.el` in
this repository for actual selections.

## 4. Community and Support

Search [Doom discussions](https://github.com/orgs/doomemacs/discussions) first.
Other leads include [Doom Discord](https://discord.gg/doom-emacs),
[r/doomemacs](https://www.reddit.com/r/doomemacs/) and
[Emacs Stack Exchange](https://emacs.stackexchange.com/questions/tagged/doom).
Verify the matching version locally before recommending a change.
Reading a discussion does not authorize posting.

## 5. Tutorials and Guides

These paths are relative to the installed Doom checkout.

| Need                        | Read                                                                                  |
| --------------------------- | ------------------------------------------------------------------------------------- |
| Setup and common problems   | `docs/getting_started.org` and `docs/faq.org`                                         |
| Module index                | `docs/modules.org` and the selected module README                                     |
| Terminology and examples    | `docs/appendix.org` and `docs/examples.org`                                           |
| Templates shipped with Doom | `static/init.example.el`, `static/config.example.el` and `static/packages.example.el` |

## 6. In-Repo Guidance

Use the [Quick Index](../.agents/skills/doom-emacs/SKILL.md#quick-index) for
task-specific guides and the [ownership map](drift-prevention.md) to reconcile conflicting advice.

## 7. Inspiring Community Configurations

For examples of split, single-file and literate configurations, see the
[architecture comparison](best-practices.md#7-package-and-architecture-decisions).
Check the installed API and this checkout's requirements before adopting a pattern.
