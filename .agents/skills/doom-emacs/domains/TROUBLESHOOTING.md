# Troubleshooting Doom Emacs

For configuration changes, start with the [load sequence](ARCHITECTURE.md#trace-the-load-sequence).
Use [Emacs inspection](ELISP.md) for variable scope and the
[source finder](../../../../references/INDEX.md#source-finder) for installed definitions.

## Inspect Emacs messages

1. **Baseline.** Confirm the session uses the target checkout and profile.
   Check recent startup and feature-specific entries in `*Messages*`
   (`M-x view-echo-area-messages`) and `*Warnings*` if present. Note the
   end of each log before reproducing the action. Never clear the user's logs.
2. **Reproduce.** Check new entries immediately after the relevant file
   visit, command or mode change and again after any asynchronous work
   finishes. Inspect the earliest relevant error or warning and its context.
   For a signaled error use `*Backtrace*` when available. Follow compiler
   diagnostics to `*Compile-Log*` or `*Async-native-compile-log*`, and
   process failures to the affected server's stderr. Repeat after the fix.
3. **Interpret.** Separate pre-existing notices from new ones. Correlate
   messages with the observed hook, feature and buffer state. Missing,
   truncated or silent logs cannot prove success. CLI output from sync or
   doctor covers a different execution path.
4. **Report selectively.** Summarize the relevant diagnostic, phase and
   outcome. Redact sensitive details before displaying or saving evidence.
   Filter inside Emacs when using a client. Avoid dumping user logs, buffer
   contents or environment values. If the target session is unavailable,
   use a fresh Doom session when possible and state what remains unverified.

### Connecting to a running session

An open Emacs window does not guarantee a reachable server. Check
`emacsclient --eval '(list emacs-version (bound-and-true-p doom-version) (bound-and-true-p doom-user-dir))'`
locally. For a known named server use `--socket-name=NAME` and confirm
the target before inspecting messages. Avoid deleting sockets, restarting
the user's server or silently launching a replacement. For isolated GUI
tests set a unique `EMACS_SERVER_NAME` before starting Doom so the test
process does not take the default socket. See `lisp/doom-editor.el`.

## Emacs fails to start

Run `emacs --debug-init` in a separate process. Read the signaled error and
the nearest relevant application frames. Use `M-x check-parens` on a suspect
file, or run the following syntax check with the actual path.

```sh
emacs -Q --batch path/to/file.el --eval '(check-parens)'
```

Loading `config.el` directly under vanilla batch Emacs bypasses Doom startup
and can produce misleading missing-macro errors. Compare a working session
or an isolated copy before attributing the problem to a particular edit.
For a graphical failure, compare terminal startup with `emacs -nw`.

## Config changes not taking effect

Locate the first point where the observed state differs from the
[expected load sequence](ARCHITECTURE.md#trace-the-load-sequence).
Check [message evidence](#inspect-emacs-messages) there. Compare with
a fresh session under the same profile to rule out
[stale reload state](../../../../DOOM-API.md#6-reload-without-restarting).

## Keybinding doesn't work

Follow the [collision checks](ELISP.md#collision-checks) for translated
input, prefix ownership, active maps and remapping. If the correct command
wins, check `commandp`, its autoload and any mode prerequisites.

## Package install failures and sync errors

Inspect the exact sync output and checkout status. Preserve local changes.
Use the [package recovery guide](../../../../references/package-management.md#package-recovery)
to distinguish sync, rebuild and update. If a command hangs, look for a
credential prompt without collecting its contents.

## LSP not working

1. [Check language activation](../../../../references/environment-setup.md#review-language-activations)
   and the selected client. Here `:tools (lsp +eglot)` selects Eglot.
   Without `+eglot`, the LSP module uses lsp-mode. Check the installed `modules/tools/lsp/README.org`.
2. Inspect `eglot-server-programs` and `(executable-find "server-name")`
   in the affected buffer. Compare with the shell, then check the server
   process, stderr and `*Messages*` before changing packages. See [environment setup](../../../../references/environment-setup.md)
   for the YAML dependency example.
3. For an existing connection, use `M-x eglot-reconnect` in the affected
   project when appropriate. For protocol diagnostics inspect
   `modules/tools/lsp/+eglot.el` and `eglot-events-buffer-config`. Doom sets
   the event log size to zero here. If needed, enable logging temporarily,
   reconnect, inspect `M-x eglot-events-buffer` and restore the prior setting.
   Logs may contain buffer text.

## Workflow smoke checks

Run checks for the workflows affected by a change in a running Doom session. Use disposable files and record the
date, relevant versions, test surface and observed result, including missing dependencies or any check that could not
be performed. Executable lookup, a server connection, and an actual workflow are separate observations.

- **Completion and LSP:** open a Go, Python, shell or YAML project file; verify Eglot connects when a server is installed,
  then invoke completion and check for a relevant candidate. Use the LSP steps above for connection failures.
- **Tree-sitter:** follow the [parser checks](../../../../references/tree-sitter.md#what-controls-activation) in the affected buffer. Compare the observed parser languages with the expected language for that extension. Apply the [adoption criteria](../../../../references/tree-sitter.md#adoption-criteria) when testing a flag change.
- **TypeScript activation:** visit a new `.ts` file without calling a mode manually. Compare `major-mode`, snippet expansion and a disposable save with [the selected workflow](../../../../references/environment-setup.md#javascript-and-typescript). Check `.js` separately.
- **Markdown path completion:** in a disposable Markdown file, check `major-mode` and buffer-local `company-backends`,
  then try an existing path in prose, inline code, a fenced block, and a link destination. Confirm the file backend
  offers the expected candidate; a configured backend alone does not prove runtime completion works.
- **Formatting:** save disposable Python and Markdown files with visibly unformatted content; verify Ruff and Prettier
  respectively format them. Check `executable-find` and formatter errors if the content does not change.
- **Spelling:** in a text buffer, check that Jinx marks a misspelling and offers a correction. Check both configured
  dictionaries when relevant; see `references/jinx.md` for dictionary verification.
- **Org-roam:** open or create a disposable node and confirm it can be found after the database sync. Do not alter
  existing notes solely for a smoke check.
- **Markdown preview:** open a disposable Markdown file with `markdown-open` and confirm rendered content opens in the
  desktop HTML handler. Check the [compiler](../../../../references/environment-setup.md#workflow-examples) and `xdg-open` separately.
- **Frame geometry:** resize a graphical frame, exit normally, and restart; confirm its restored dimensions are close
  to the previous size. Window-manager constraints can affect the exact result.

In an isolated Doom session checked 2026-11-26, `company-files` offered paths in
fenced Markdown blocks but did not recognize paths immediately after an inline
backtick or `](`. Its prefix also treated the closing delimiter as a suffix to
replace. `sections/completion.el` adds Markdown-specific matching and preserves
those delimiters; recheck against the installed Company source after upgrades.
Automatic completion and candidate insertion were exercised in Markdown and GFM
buffers, but this does not establish behavior in every Markdown context.

## Org-roam note not found

First check the note's path against the running session's `org-roam-directory`, and inspect
`org-roam-db-autosync-mode` and `*Messages*`. A file existing on disk does not prove it is indexed, and a search can
miss a node for reasons other than database failure. If needed, reproduce with a disposable note and an isolated
directory and database; do not sync, rebuild, or delete the user's database as an initial diagnostic. Consult the
installed Org-roam documentation before choosing any recovery action.

## `void-function` errors

Check `fboundp`, the feature's actual loading trigger, the provider library
and any autoload before attributing an error to stale bytecode. Verify the
caller and provider revisions. For the Jinx compatibility case see the
[Jinx reference](../../../../references/jinx.md) and `sections/spellcheck.el`.

## Slow startup or a hang

Distinguish startup time from first use. Compare like-for-like starts and
check whether work moved to the first file or input. For a reproducible slow
operation use `M-x profiler-start`, repeat it, then `profiler-stop` and
`profiler-report`. For a hang use `M-x toggle-debug-on-quit` and `C-g` to
inspect the stack, then restore the previous debug setting. Check
`M-x list-processes` before proposing a targeted intervention.

## Missing tools and doctor warnings

Map each warning to the installed module's `doctor.el` and the requested
workflow. Identify missing prerequisites separately from optional commands.
Check [environment setup](../../../../references/environment-setup.md)
before suggesting installation or disabling a module. For a recipe, pin or
dirty checkout, follow [package recovery](../../../../references/package-management.md#package-recovery).

## Font or icon display issues

In a graphical frame inspect the affected glyph with `M-x describe-char`.
Check the selected font and fallback coverage against `sections/appearance.el`.
Inspect the active icon provider before proposing font installation. For
sizing and persistence see [frame geometry](../../../../references/frame-geometry.md).
