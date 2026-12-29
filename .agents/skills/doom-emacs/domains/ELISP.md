# Emacs Lisp in this configuration

Use this guide for Emacs behavior. For Doom wrappers, start at the
[installed definition](../../../../references/INDEX.md#source-finder) and
[API guide](../../../../DOOM-API.md). For a package, identify the loaded
library before consulting its upstream documentation.

## Find the answer inside Emacs

Use the affected buffer and Evil state. Command names work even when Doom
remaps the usual help keys.

| Question                          | Inspect                                                                                                                                          |
| --------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------ |
| What did this key run?            | `C-h k`, then `M-x describe-bindings` and `M-x describe-mode`. Use `C-h w` for the reverse lookup.                                               |
| Which function or option is this? | `C-h f` or `C-h v`. If the name is unknown, try `M-x apropos-command`, `apropos-variable` or `apropos-documentation`.                            |
| Which implementation is in use?   | Follow the help buffer's source link or run `M-x find-function` or `find-variable`. Compare with `M-x locate-library` and `find-library`.        |
| What does the manual say?         | In Emacs Lisp mode try `M-x info-lookup-symbol`. In Info (`C-h i`), use `g` to visit `(elisp)Top` or `(emacs)Top`, then `i` to search the index. |

A library on the load path may differ from a definition already loaded.
Use `M-: (symbol-file 'add-hook! 'defun)` for the loaded definition and
`M-: (locate-library "company-files")` for a library candidate. A nil
source location can mean a built-in primitive or a definition evaluated
interactively. An autoload can point to a stub until first use.

## Collision checks

Use the [load sequence](ARCHITECTURE.md#trace-the-load-sequence) to narrow
the check to the exact key or symbol and one affected buffer. Search the private
sections and [installed owner](../../../../references/INDEX.md#source-finder).
Compare the effective behavior before and after the triggering command or
package load. Repeated text alone cannot establish a conflict.

- **Keys.** Check the whole sequence and each prefix in the target Evil state.
  Compare `(lookup-key doom-leader-map (kbd "s p"))` with
  `(key-binding (kbd "SPC s p"))` after Doom finishes startup. An integer
  from `lookup-key` means an earlier key ended the sequence. Compare
  `(key-binding (kbd "M-$") nil t)` to normal lookup to expose remapping.
  For shadowing, inspect `(current-active-maps t)` in precedence order.
  Check the alternate leader, active minor modes and the disabled case.
  Test actual input on the relevant terminal or GUI for translated chords.
- **Functions and variables.** Emacs separates function and value cells.
  A command and an option can share a name, as `jinx-languages` does.
  Check `fboundp` and `boundp` independently, then `symbol-file` with
  `'defun` or `'defvar` after loading the provider. Check `autoloadp`,
  `indirect-function` and `advice-mapc` if a call routes elsewhere.
  Use `M-x list-load-path-shadows` for competing library copies.
- **Values.** Compare [local and default values](#diagnose-an-option-that-will-not-stick).
  A definition site does not identify the last writer. For a late overwrite,
  temporarily use `M-x debug-on-variable-change` in a disposable session,
  reproduce once and use `M-x cancel-debug-on-variable-change` afterward.
  For shared alists, inspect the winning entry and preserve unrelated keys.
- **Hooks and advice.** Inspect parent, child and local hooks plus the
  global default. Check [hook depth](../../../../DOOM-API.md#add-hook--multi-mode-hook-attachment)
  and [repeated assignments](../../../../DOOM-API.md#setq-hook--hook-local-variable)
  even if only one function appears. Count calls on a fresh activation. Check
  `advice-member-p` for a named wrapper. Repeat only safe setup in a
  disposable buffer and check for toggles, extra entries or leaked defaults.

Prefer the existing owner or a narrower scope. Keep intentional overrides
beside their rationale. If two user workflows genuinely need the same key
in the same context, [offer a choice](../../../../references/proposals.md)
before displacing either. For confirmed regressions add a focused test of
the winning behavior and what should remain usable.

## Diagnose an option that will not stick

Evaluate this in the affected buffer, then compare with a fresh buffer in
the same mode. Substitute the actual option.

```elisp
(list major-mode (local-variable-p 'fill-column)
      fill-column (default-value 'fill-column))
```

If only the local value differs, inspect mode hooks, directory and file
locals, and later setters. In this checkout `sections/ui.el` sets Markdown's
local fill column. A fresh Markdown buffer on 2026-12-29 returned
`(markdown-mode t 90 80)` on this installation. Changing a global default
would affect other modes.

For hook quoting, use `M-:` with a trusted form such as
`(macroexpand-1 '(add-hook! 'text-mode-hook #'ignore))`. Inspect the resulting
hook name, then check its value with `C-h v` after the feature loads.
Expansion alone does not run the hook. Macro expansion can execute macro code.

## Lexical scope and callbacks

Lexical closures retain bindings after the surrounding `let` returns.
Dynamically bound variables are looked up when the callback runs. Variables
declared special with `defvar` remain dynamic even in lexical files.
Changing a file header does not recreate previously loaded callbacks.
Test the callback in a fresh session.

## Manual fallback

When the answer depends on the manual, try `M-x Info-goto-node` with
`(elisp)Top` for language semantics or `(emacs)Top` for editor commands.
Check in the target session. If a node is missing, distinguish a missing
manual from an unavailable topic. Inspect `Info-directory-list` and
`Info-additional-directory-list` after opening Info if files exist elsewhere.

Use installed docstrings and matching Lisp source first. For a remaining gap
consult the [GNU Emacs Lisp Reference Manual](https://www.gnu.org/software/emacs/manual/pdf/elisp.pdf)
under Variable Scoping, Closures, Hooks or Macro Expansion. For user-facing
commands see the Help chapter of the [GNU Emacs Manual](https://www.gnu.org/software/emacs/manual/pdf/emacs.pdf).
Compare the edition with `M-x emacs-version`. If GNU's site is unreachable,
the Emacs 30.2 source mirror includes the [Lisp reference](https://github.com/emacs-mirror/emacs/tree/emacs-30.2/doc/lispref)
and [editor manual](https://github.com/emacs-mirror/emacs/tree/emacs-30.2/doc/emacs)
in Texinfo. Select the corresponding release tag for a different version.

If these sources answer the question, continue without repeatedly suggesting
installation. For a requested offline setup or a blocked workflow, follow the
[manual setup procedure](../../../../references/environment-setup.md#offline-emacs-manuals).

On 2026-12-29 in Emacs 30.2 with Doom `ac649cce`, `C-h f` and `C-h v`
used Helpful. `C-h b` was a prefix and `C-h b b` resolved to `embark-bindings`.
Both Info manuals were missing in that session. Recheck after environment changes.
