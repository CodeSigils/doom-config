# DOOM-API — The Doom Way

Use this guide to choose a Doom API and understand its behavior.
[AGENTS.md](AGENTS.md) owns project policy. [PROFILE.md](PROFILE.md) summarizes
the enabled configuration. For binding and scope questions see the
[Elisp guide](.agents/skills/doom-emacs/domains/ELISP.md).

---

## 1. Doom's Design Philosophy (Why It Works)

Doom wraps Emacs with conventions that make config maintainable, composable, and
lazy. Understanding these axioms explains almost every macro decision below:

| Axiom                       | Meaning                                                                                                                                                     |
| --------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Defer where useful          | Load packages when needed, with a real trigger for deferred configuration                                                                                   |
| Declarative over imperative | Say _what_ a package does, not _how_ to set it up                                                                                                           |
| Check precedence            | Trace [load order](.agents/skills/doom-emacs/domains/ARCHITECTURE.md#trace-the-load-sequence) and inspect the effective hook, map or value after activation |
| Stable pinned base          | Check actual package pins and justify exceptions with compatibility evidence                                                                                |
| Doom API > Emacs API        | Prefer Doom helpers when they preserve scope and timing                                                                                                     |

Use the [source finder](references/INDEX.md#source-finder) or `bash scripts/ai-context.sh --lookup 'map!'` to jump to the installed definition, local examples and config usage. The checked source is Doom `ac649cce` (2026-12-29). Recheck version-sensitive behavior on upgrades.

---

## 2. The Core Macros (Learn These First)

The examples illustrate API usage. Check `init.el` and `sections/` for the
active settings before applying an example.

### `use-package!` — Configure a Package

Doom's wrapper respects disabled packages. For a hook that loads a package,
use the existing pattern from `sections/ui.el`.

```elisp
(use-package! rainbow-delimiters
  :hook ((org-mode prog-mode) . rainbow-delimiters-mode))
```

Use `:init` for pre-load settings and `:config` for post-load work.
Doom also provides `:after-call` for the first invocation of a hook or
function and `:defer-incrementally` for loading libraries during idle time.
Check `modules/config/use-package/init.el` before combining triggers.

### `after!` — Defer Config After Something Loads

Register work after a feature loads. If it is already present, the body
can run immediately. Check the [load sequence](.agents/skills/doom-emacs/domains/ARCHITECTURE.md#trace-the-load-sequence)
before assuming which callback runs last.

```elisp
(after! org
  (setq! org-adapt-indentation nil))

(after! (org company)   ; wait for BOTH to load
  (do-something))

;; Compound conditions with :or/:and/:any/:all
(after! (:or magit diff-hl)  ; wait for ANY of these
  (do-something))
(after! (:and package-a (:or package-b package-c))  ; nested compound
  (do-something))
```

Use `after!` when another trigger loads the feature. Set pre-load options in `use-package! :init`. If code must use a library immediately, an explicit `require` at the point of use is appropriate.

### `map!` — Keybinding

Doom's keybinding system. Supports evil states, which-key descriptions, and
mode-specific maps.

```elisp
(map! :leader :desc "Dirvish dwim" "d d" #'dirvish-dwim)
(map! :n "C-c C-f" #'foo-command)             ; normal mode only
(map! :after org :map org-mode-map :n "RET" #'org-open-at-point)

;; Conditional — only bind when a module is enabled
(map! (:when (modulep! :completion company)
        :i "C-@" #'+company/complete))

;; Prefix group within map!
(map! (:prefix "C-x"
        :i "C-l" #'+company/whole-lines))

;; Unbind a key set elsewhere
(map! :after lua-mode :map lua-mode-map :localleader "b" nil)

;; Global state binding
(map! :g "C-x y" #'do-something)
```

| Prefix         | Scope                                           |
| -------------- | ----------------------------------------------- |
| `:leader`      | `SPC` or `M-SPC` in insert and Emacs states     |
| `:localleader` | `SPC m` or `M-SPC m` in insert and Emacs states |
| `:n`           | Normal mode only                                |
| `:i`           | Insert mode only                                |
| `:v`           | Visual mode only                                |
| `:m`           | Motion mode only                                |
| `:g`           | Global (same as no prefix)                      |
| `:map KEYMAP`  | Specific keymap (e.g. `org-mode-map`)           |

Supports `:when` for conditional bindings, `(:prefix ...)` for nested key groups, and passing `nil` as the command to unbind.

Check `doom-leader-key` and `doom-leader-alt-key` in the active session.
For a command that depends on a minor mode, bind its map with `:after`
or use a conditional target like the spelling keys in `sections/keys.el`.

```elisp
(map! :after jinx :map jinx-mode-map "M-$" #'jinx-correct)
(map! :leader :desc "Next misspelling" "S n"
      (cmds! (bound-and-true-p jinx-mode) #'jinx-next))
```

`cmds!` evaluates the guard at lookup time. Without a matching branch or
fallback, lookup continues in lower-priority maps. See the
[collision checks](.agents/skills/doom-emacs/domains/ELISP.md#collision-checks).

### `add-hook!` — Multi-Mode Hook Attachment

Quote full hook variables. Doom's `doom--resolve-hook-forms` appends `-hook` to unquoted modes and preserves quoted names literally. Verified by expanding both forms in Emacs 30.2. A quoted mode name silently targets the wrong variable.

```elisp
;; Single hook
(add-hook! 'prog-mode-hook #'rainbow-delimiters-mode)
;; Multiple hooks at once
(add-hook! '(org-mode-hook markdown-mode-hook) #'some-minor-mode)
;; Set local variable inside the hook
(add-hook! 'org-mode-hook (setq-local truncate-lines nil))

;; Run late in this hook
(add-hook! 'some-mode-hook :append #'enable-something)
;; Make it buffer-local
(add-hook! 'some-mode-hook :local #'enable-something)
;; Append and local together
(add-hook! 'some-mode-hook :append :local (setq-local v 5))

;; Inline named hook functions — no separate defun needed
(add-hook! '(one-mode-hook second-mode-hook)
  (defun do-something ()
    (message "Hello")))
```

On Doom `ac649cce`, `add-hook!` passes `:append` as `t` to Emacs's
`add-hook`. Emacs 30.2 treats this as depth 90. An explicit `:depth`
takes precedence. A disposable hook ran the default function first, then
`:append`, then depth 95. Check the actual hook order and any subsequent
mode hooks before relying on the final value. A local hook can still
include global functions through the `t` marker.

### `setq!` — Safe Variable Setting

Doom's setter calls a variable's custom setter when present; otherwise it uses
`set-default-toplevel-value`. The installed source describes it as avoiding
unnecessary dependencies.

```elisp
(setq! delete-by-moving-to-trash t
       scroll-margin 0)
```

Use `setq!` for global options. Use `setq-local` or `setq-hook!` for buffer-local settings and `setq` to reassign lexical variables.

### `set-company-backend!` — Per-Mode Completion

```elisp
(after! (org company)
  (set-company-backend! 'org-mode
    'company-files
    '(company-capf :with company-yasnippet)))
```

A later call for the same mode replaces that entry. Doom registers its
own Org entry at load time, so wait for both features. Inspect the buffer's
`company-backends` after Company activates to see inherited groups too.
Within a group, backends after `:with` cannot establish the prefix.
`:separate` sorts each backend's candidates separately in the merged list.

### `set-popup-rule!` — Transient Buffer Display

```elisp
(set-popup-rule! "^\\*Help\\*" :size 0.35 :ttl 0 :quit t :select nil)
```

Parameters: `:size` (fraction or rows), `:ttl` (0 kills the buffer on close;
nil leaves it alive), `:quit` (quit behavior), `:select` (auto-select),
`:side` (bottom/left/right/top), `:slot`.

**Important:** Match buffer names with a regex. `"^\\*"` captures every star
buffer — too broad. Prefer specific names like `"^\\*Help\\*"`.

### `modulep!` — Module Check (replaces deprecated `featurep!`)

```elisp
(when (modulep! :ui popup)
  (set-popup-rule! ...))
```

Use this to test whether a module and its flags are enabled. Do not assume that
the body is removed at compile time; behavior depends on the expansion context.

### `setq-hook!` — Hook-Local Variable

```elisp
;; Single variable on a single hook
(setq-hook! 'org-mode-hook truncate-lines nil)

;; Multiple variables at once in a hypothetical text mode setup
(setq-hook! 'text-mode-hook
  line-spacing 2
  fill-column 80)

;; Apply to multiple hooks
(setq-hook! '(eshell-mode-hook term-mode-hook)
  hscroll-margin 0)
```

Doom's `doom--setq-hook-fns` in `lisp/doom-lib.el` generates one function
name per variable and hook. `setq-hook!` registers it at depth -90. Repeating
the pair redefines that function. In a disposable session, assigning 1 then 2
left one hook entry and the value 2. Search for both declarations before
adding another. Use a named hook for conditional behavior or ordering needs.

---

## 3. The Module System

### How `doom!` Works

`init.el` contains a single `(doom! ...)` form with modules grouped by category.
Some modules support flags (`+keyword`).

```elisp
(doom!
  :completion
  (company +childframe +tng)
  ;;corfu

  :ui
  doom
  doom-dashboard)
```

**Rules:**

- One module per line under its category header
- Follow the existing category order in `init.el`.
- Comment disabled modules — never delete them (the comment IS documentation)
- Flags are `+keyword` suffixes; not all modules support flags

### How Flags Work

Flags parameterize module behavior. Inspect the installed module's `README.org`
and source for their definitions and effects; a flag need not have its own file.

Use `M-x doom/help-modules` for the module README. With a prefix argument visit the module directory and search for the actual flag.

Common flags used in this config:

| Module               | Flag          | Effect                                                        |
| -------------------- | ------------- | ------------------------------------------------------------- |
| `company`            | `+childframe` | Display completions in a graphical child frame                |
| `company`            | `+tng`        | Tab starts completion and navigates candidates with Shift-Tab |
| `org`                | `+roam`       | Enable org-roam (knowledge base)                              |
| `org`                | `+dragndrop`  | Drag-and-drop images into org buffers                         |
| `lsp`                | `+eglot`      | Use eglot backend (not lsp-mode)                              |
| `format`             | `+onsave`     | Auto-format on save                                           |
| `dired`              | `+icons`      | Icons in dired                                                |
| `dired`              | `+dirvish`    | Enable full Dirvish integration with Dired                    |
| `popup`              | `+all`        | Add fallback rules for temporary and special buffers          |
| `popup`              | `+defaults`   | Enable default popup rules                                    |
| `vc-gutter`          | `+pretty`     | Show changes as thin fringe bars                              |
| `(evil +everywhere)` | `+everywhere` | Extend Evil bindings through evil-collection                  |

### Module categories in the installed template

The installed `static/init.example.el` lists these categories. Check the
[active profile](PROFILE.md#modules-enabled-by-category) for this checkout.

| Category      | What Goes There                                                  |
| ------------- | ---------------------------------------------------------------- |
| `:input`      | Input methods (bidi, CJK)                                        |
| `:completion` | Company, corfu, vertico, helm, ivy                               |
| `:ui`         | Visual layer — modeline, tabs, popups, doom look                 |
| `:editor`     | Evil, snippets, format, fold, word-wrap                          |
| `:emacs`      | Built-in Emacs app improvements — dired, ibuffer, tramp          |
| `:term`       | Terminal emulators — vterm, eshell, shell                        |
| `:checkers`   | Syntax, spell, grammar checkers                                  |
| `:tools`      | LSP, magit, lookup, direnv, docker, debugger                     |
| `:os`         | OS-specific (macos, tty)                                         |
| `:lang`       | Language support — `javascript` covers JavaScript and TypeScript |
| `:email`      | Email clients — mu4e, notmuch                                    |
| `:app`        | Extra apps — calendar, emms, irc, rss                            |
| `:config`     | default (+bindings +smartparens), literate                       |

---

## 4. Package Management

Check installed module declarations first. Declare extra packages or overrides
in `packages.el` using `package!`. Keep configuration in the owning feature
section. Follow the [package lifecycle](references/package-management.md) for
recipes, pins and updates. This checkout uses straight.el. Avoid interactive
`package-install` for Doom-managed dependencies.

## 5. File Organization

| File               | What Goes Here                                        | `doom sync`?       |
| ------------------ | ----------------------------------------------------- | ------------------ |
| `init.el`          | Module declarations only                              | Yes                |
| `config.el`        | Thin loader with universal defaults and `load!` calls | Yes, per AGENTS.md |
| `sections/*.el`    | Per-feature settings, hooks, advice, custom functions | Yes, per AGENTS.md |
| `sections/keys.el` | Centralized `map!` keybinding inventory, loaded last  | Yes, per AGENTS.md |
| `packages.el`      | Package declarations                                  | Yes                |

`load!` resolves paths relative to the executing file by default (`lisp/doom-lib.el`). A nested section loading a sibling can use its basename.

This config uses topic files under `sections/`, loaded from the thin
`config.el` loader. Add new per-feature settings/hooks/advice to the matching
section file and register new sections with `(load! ...)`:

```elisp
(load! "sections/org")
(load! "sections/completion")
(load! "sections/keys")
```

---

## 6. Reload Without Restarting

Prefer a fresh session after sync, especially for module and package changes.
The installed `lisp/lib/config.el` describes `M-x doom/reload` as experimental.
Use it only for repeatable runtime changes. A reload can repeat side effects
and leave removed settings in memory. Confirm behavior in a fresh buffer.

---

## 7. Performance and Best Practices

For design trade-offs and review questions see [best practices](references/best-practices.md).

### 7.1 Lexical Binding in Runtime Files

Runtime config files should start with a lexical-binding cookie:

```elisp
;;; config.el -*- lexical-binding: t; -*-
```

This tells Emacs to use lexical scoping instead of the default dynamic scoping.
Without it:

- **Closures cannot capture lexical bindings** without lexical binding; free
  variables instead use dynamic lookup.
- **Optimization is more limited** because variable lookup uses dynamic scope.
- **Bindings have dynamic extent**, so a called function can see an active
  dynamic binding of the same variable.

The `-*- ... -*-` cookie sets file-local variables. `init.el` and `packages.el`
are Doom declaration files with their own header conventions; do not change
their headers merely to apply this runtime-config convention.

### 7.2 Startup and load triggers

Doom's design philosophy is "lazy by default." Stay consistent:

| Principle                            | Practice                                                                                                        |
| ------------------------------------ | --------------------------------------------------------------------------------------------------------------- |
| Defer where appropriate              | Use a hook, command, or other real load trigger; verify the intended behavior                                   |
| Choose when to load                  | `after!` waits for the feature. Use `require` at the point where a library is needed immediately.               |
| Use `:commands` for autoloads        | Instead of loading a package, declare entry-point commands that autoload it on first use                        |
| Use `:hook` in `use-package!`        | `(use-package! foo :hook (mode . func))` keeps package-specific hook setup together                             |
| Keep `:init` blocks lean             | `:init` runs when the declaration is evaluated, even with `:defer t`. Reserve `:config` for work after loading. |
| Use `modulep!` for module conditions | Check enabled modules without loading a package just to test for it                                             |
| Prefer named hook functions          | Named functions are easier to inspect and remove; use a lambda when appropriate                                 |

### 7.3 Config Style and Runtime Performance

| Context or existing form                         | Suggested form                                         | Why                                                                                                                                  |
| ------------------------------------------------ | ------------------------------------------------------ | ------------------------------------------------------------------------------------------------------------------------------------ |
| `(use-package foo ...)`                          | `(use-package! foo ...)`                               | Adds disabled-package awareness and extra keywords; the regular `use-package` misses these                                           |
| Deferred package configuration                   | `(after! foo ...)`                                     | Runs after the feature loads; use `require` where a dependency must load immediately                                                 |
| Global customizable setting                      | `setq!`                                                | Triggers custom setters on customizable variables                                                                                    |
| `(define-key map k f)` or `(global-set-key ...)` | `(map! ...)` with `:leader`, `:map`, or `:localleader` | Integrates with which-key for discoverability and evil-state awareness                                                               |
| `(add-hook 'foo-hook ...)` with a lambda         | `(add-hook! ...)` or `use-package!` `:hook`            | Supports multiple hooks, local variables natively (`setq-local` inside the form), and mode-specific behavior without lambda wrappers |
| `(loop for ... collect ...)`                     | `(cl-loop for ... collect ...)`                        | `cl-lib` is the modern, namespaced version. Bare `loop` pollutes the namespace                                                       |
| `(defun* ...)` or `(destructuring-bind ...)`     | `(cl-defun ...)` or `(cl-destructuring-bind ...)`      | All `cl` functions have `cl-` prefixed equivalents                                                                                   |
| Complex matching                                 | `pcase` where appropriate                              | Pattern matching can make the cases clearer                                                                                          |
| Deleting unused `init.el` lines                  | Commenting them out                                    | The comment IS documentation — it tells the next agent a module was considered and turned off                                        |
| `package-install` (interactive)                  | `(package! ...)` in `packages.el` + `doom sync`        | Straight vs package.el conflict; explicit declarations keep the config reproducible                                                  |

### 7.4 Optional entry points

```elisp
(after! example-package
  (when (and (fboundp 'example-mode) (not (bound-and-true-p example-mode)))
    (example-mode 1)))
```

Check whether Doom already enables the mode. Calling it with a positive
argument can still rerun setup. The installed `:lang org +roam` module
already enables database autosync and defers the initial scan.
See [best practices](references/best-practices.md) for review criteria.

### 7.5 Verification

Follow [Agent Workflow](AGENTS.md#agent-workflow) and [behavioral tests](README.md#behavioral-tests).
A successful macro expansion confirms syntax and target selection. Exercise the
trigger in a fresh buffer to check whether the intended behavior occurs.
For example, a hook can expand correctly but run before a later hook resets
the option. Check the effective value after mode initialization.

When an example changes, follow the [ownership map](references/drift-prevention.md).
