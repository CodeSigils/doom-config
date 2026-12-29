# PROFILE.md — Doom Emacs Config Profile

Use this summary for setup context. Verify active modules and packages in
`init.el` and `packages.el`, defaults in `config.el`, and feature behavior in
`sections/`. [AGENTS.md](AGENTS.md) owns project policy.

---

## Quick Reference

| Property            | Value                                                                                                                                 |
| ------------------- | ------------------------------------------------------------------------------------------------------------------------------------- |
| Config dir          | `~/.config/doom/`                                                                                                                     |
| Doom install        | `~/.config/emacs/`                                                                                                                    |
| Init file           | `init.el` (not `config.org` — not literate)                                                                                           |
| Completion          | `:completion company +childframe +tng` + `vertico`                                                                                    |
| LSP backend         | Eglot for Go, Python, shell and YAML via `+lsp`                                                                                       |
| File manager        | Dirvish via `:emacs dired +dirvish`                                                                                                   |
| Spelling            | Jinx with Enchant (`en_US el_GR`)                                                                                                     |
| Git client          | magit                                                                                                                                 |
| Terminal            | vterm                                                                                                                                 |
| Tab/workspace       | workspaces module (`persp-mode`)                                                                                                      |
| Formatting          | `format +onsave` — Ruff for Python, Prettier for Markdown and [TypeScript](references/environment-setup.md#javascript-and-typescript) |
| Custom prefix       | `user/`                                                                                                                               |
| Module style        | Comment out unused modules, never delete lines                                                                                        |
| Search and spelling | `SPC s p` searches the project. `SPC S` groups spelling and Greek input.                                                              |
| Keybinding style    | `map!` with `:leader`; `:localleader` for major-mode maps                                                                             |
| Package installs    | via `(package! ...)` in `packages.el` + `doom sync`                                                                                   |

## Modules Enabled (by Category)

From `init.el`:

| Category      | Enabled Modules (with flags)                                                  |
| ------------- | ----------------------------------------------------------------------------- |
| `:completion` | `(company +childframe +tng)`, `vertico`                                       |
| `:ui`         | `doom`, `doom-dashboard`, `hl-todo`, `indent-guides`, `modeline`,             |
|               | `ophints`, `(popup +all +defaults)`, `smooth-scroll`,                         |
|               | `(vc-gutter +pretty)`, `vi-tilde-fringe`, `window-select`,                    |
|               | `workspaces`, `zen`                                                           |
| `:editor`     | `(evil +everywhere)`, `file-templates`, `fold`, `(format +onsave)`,           |
|               | `snippets`, `(whitespace +guess +trim)`, `word-wrap`                          |
| `:emacs`      | `(dired +icons +dirvish)`, `electric`, `eww`, `(ibuffer +icons)`,             |
|               | `tramp`, `undo`, `vc`                                                         |
| `:term`       | `vterm`                                                                       |
| `:checkers`   | `syntax`                                                                      |
| `:tools`      | `ansible`, `direnv`, `docker`, `(eval +overlay)`, `lookup`,                   |
|               | `(lsp +eglot)`, `magit`, `pdf`, `tree-sitter`                                 |
| `:os`         | `(:if (featurep :system 'macos) macos)` — conditional                         |
| `:lang`       | `data`, `emacs-lisp`, `(go +lsp)`, `javascript`, `json`, `latex`, `markdown`, |
|               | `(org +roam +dragndrop)`, `(python +lsp)`, `(sh +zsh +lsp)`,                  |
|               | `(yaml +lsp)`                                                                 |
| `:app`        | `everywhere`                                                                  |
| `:config`     | `(default +bindings +smartparens)`                                            |

## Private package declarations

`packages.el` declares these four packages. It also uses `(unpin! compat)`
for [Jinx compatibility](references/jinx.md). Inspect the installed versions
in Doom with `M-x doom/help-packages`.

| Package              | Purpose                 | Notes                        |
| -------------------- | ----------------------- | ---------------------------- |
| `jinx`               | Async spell checking    | GitHub recipe for minad/jinx |
| `websocket`          | WebSocket client        | For org-roam-ui              |
| `org-roam-ui`        | Org-roam graph browser  |                              |
| `rainbow-delimiters` | Color-coded parentheses |                              |

## Custom Functions (user/ prefix)

| Function                      | Purpose                                              | Location                 |
| ----------------------------- | ---------------------------------------------------- | ------------------------ |
| `user/git-config`             | Read a git config key from global gitconfig          | `config.el`              |
| `user/greek-input-method`     | Toggle the Greek input method                        | `sections/input.el`      |
| `user/split-window-sensibly`  | Prefer side-by-side splits, fall back to below       | `sections/navigation.el` |
| `user/initial-frame-size`     | Return saved or pixel-width-based frame size         | `sections/navigation.el` |
| `user/load-frame-geometry`    | Read saved frame geometry from disk                  | `sections/navigation.el` |
| `user/save-frame-geometry`    | Save frame geometry to disk on Emacs exit            | `sections/navigation.el` |
| `user/company-markdown-files` | Complete paths without consuming Markdown delimiters | `sections/completion.el` |

## Local policy

See [AGENTS.md](AGENTS.md) for completion preferences, defensive configuration,
skill ownership and approval boundaries.

## Environment

- **OS:** PikaOS Linux (with conditional macos module via `:if` form)
- **Shell editing:** zsh support is enabled in `:lang sh +zsh +lsp`
- **Display:** [Frame sizing](references/frame-geometry.md) uses saved geometry or display width.
- **Browser:** `sections/navigation.el` uses `BROWSER` when set. `markdown-open` uses the desktop's HTML handler through `xdg-open` on Linux.
- **Node tooling:** Prettier is exposed via pnpm. Verify both the executable and Node in the running Emacs.
- **Python CLI tooling:** `uv tool install`
- **Global formatters:** pnpm for prettier, pip/uv for ruff

## Config Details

### Spell Checking with Jinx

Jinx requests `en_US` and `el_GR` through Enchant. Its configuration is in `packages.el`,
`sections/spellcheck.el`, and `sections/keys.el`. See [the Jinx reference](references/jinx.md)
for dictionary checks, mode-specific bindings and compatibility dependencies.

### Dirvish File Manager

The `+dirvish` flag enables Dirvish. Its launcher is in `sections/keys.el` and
appearance in `sections/ui.el`. Bind launchers outside `after!` for immediate availability.

### Org-Tempo (`<s` Tab Expansion)

`sections/org.el` loads `org-tempo` for source-block expansion. Yasnippet is
separate; see [the snippet reference](references/yasnippets.md).

## Related Files

Use the [README](README.md) for setup, the [Quick Index](.agents/skills/doom-emacs/SKILL.md#quick-index)
for task guides and the [ownership map](references/drift-prevention.md#ownership-and-dependencies)
when changing guidance.
