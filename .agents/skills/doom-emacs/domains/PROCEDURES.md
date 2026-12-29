# Doom Config Procedures

Follow [Agent Workflow](../../../../AGENTS.md#agent-workflow).
First [trace the load sequence](ARCHITECTURE.md#trace-the-load-sequence)
and [inspect Emacs messages](TROUBLESHOOTING.md#inspect-emacs-messages).
For language or dependency changes, also check
[workflow prerequisites](../../../../references/environment-setup.md#review-language-activations)
before applying A or B.

## A. Adding a Module to init.el

1. Find the category in `init.el`. Check the installed module README, flag branches and doctor checks before editing.
2. Uncomment the module and select only verified flags. Keep the disabled alternatives as comments. For `+tree-sitter`, isolate the trial and follow the [one-language adoption criteria](../../../../references/tree-sitter.md#adoption-criteria) before retaining the flag.
3. Reconcile `PROFILE.md`, the README and any affected workflow dependencies.
4. Follow the config checks in `AGENTS.md`, restart and exercise the feature.

## B. Installing a Package

1. Check built-ins and enabled module declarations first. Add only additional Emacs packages to `packages.el`.
   - **MELPA:** `(package! package-name)`
   - **Git repo:** `(package! name :recipe (:host github :repo "user/repo"))`
2. Configure the package in the matching `sections/*.el` with `use-package!` or `after!`. Put bindings in `sections/keys.el`.
3. Follow the config checks in `AGENTS.md`, restart and test the actual command.

See [package management](../../../../references/package-management.md) for pinning, recipes and recovery.

## C. Adding a Mode Hook

Use `add-hook!` in the matching feature section. Quote full hook names. Doom leaves quoted symbols unchanged.

```elisp
(add-hook! '(mode1-mode-hook mode2-mode-hook) #'some-minor-mode)
(add-hook! 'prog-mode-hook #'some-global-thing)

;; Run late in this hook
(add-hook! 'some-mode-hook :append #'enable-something)
;; Buffer-local hook (runs only in that buffer)
(add-hook! 'some-mode-hook :local #'enable-something)
;; This defines a named function when the form is evaluated
(add-hook! 'some-mode-hook (defun user/setup () (setq-local x 5)))
```

When order matters, check [hook depth and local scope](../../../../DOOM-API.md#add-hook--multi-mode-hook-attachment)
and inspect the final buffer after all relevant hooks run.

## D. Configuring a Built-in Module

Use `after!` in the relevant section. Preserve the existing backend list in `sections/completion.el` when adjusting Company.

```elisp
(after! company
  (setq! company-idle-delay 0.2))

;; Compound: wait for any package
(after! (:or magit diff-hl)
  (do-something))
;; Compound: wait for a specific combination
(after! (:and org (:or python sh))
  (do-something))
```

For a package already loaded by a Doom module, prefer `after!` for additional
post-load settings. Use `use-package!` when you need a package trigger or
pre-load setup. Check the existing module declaration to avoid duplicate work.

## E. Setting a Keybinding

Run the [collision checks](ELISP.md#collision-checks). Use
[`map!`](../../../../DOOM-API.md#map--keybinding) in `sections/keys.el`.
Keys inside `(:prefix ...)` are relative to the prefix. Give leader commands
a `:desc`. Bind an autoloaded launcher immediately, as with Dirvish.
Wait for the package when targeting its own map, as with Jinx or Markdown.
Verify both first use and the loaded state.

## F. Enabling a Minor Mode Globally

```elisp
(some-global-mode 1)
;; or via hooks when there's no global mode
(add-hook! '(prog-mode-hook text-mode-hook) #'some-mode)
```

## G. Upgrading the Doom Framework

Only on explicit request. Follow [framework update and recovery](../../../../references/package-management.md#framework-update).
Record framework and package revisions separately from the configuration backup.

## H. Running a Config Maintenance Audit

Compare active modules and flags with the profile and human-facing claims.
Inspect tracked runtime artifacts and cross-check agent examples against live
source. Use the [ownership map](../../../../references/drift-prevention.md)
to select dependents. For a runtime audit, [review language activations](../../../../references/environment-setup.md#review-language-activations)
and classify doctor warnings by the workflow they affect. Report discrepancies
with evidence and edit only when authorized.

## I. Evaluating a New Doom Package

Identify a concrete unmet need and check the existing modules first. Compare
the candidate's supported versions, dependencies, activation, permissions and
maintenance cost with the current workflow. Use the [proposal guide](../../../../references/proposals.md)
to present a decision. Separate research from installation.
For an authorized trial, define a disposable example and a way to undo it.
Record reusable results in the affected topic, including what was untested.
