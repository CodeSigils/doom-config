# Doom Framework Architecture

## Trace the load sequence

For a config addition, change or regression, trace just the affected path
before choosing a fix. Identify the action that should work, what must be
ready first and what can still change it. Start with the existing behavior
or the nearest equivalent for a new feature. Take a
[message baseline](TROUBLESHOOTING.md#inspect-emacs-messages) before
triggering the feature. Leave unrelated packages unloaded.

### Follow the installed path

1. **Declaration and profile.** Check the target `doom-user-dir`, active
   `doom!` entries, conditions and flags in `init.el`, then package
   declarations and overrides. Compare with `modulep!` in the session.
   A declaration can be newer than the running profile. For disputed
   module order, inspect `doom--startup-modules` in the generated file
   located by `(doom-profile-init-file doom-profile)`. Treat it as read-only.
2. **Module and private setup.** The generated profile registers autoloads
   and runs module initialization and configuration in separate phases.
   Module depth can affect their order. Here, `doom-after-modules-config-hook`
   runs **before** the private `config.el`. Follow its `load!` calls in
   order, including `sections/keys.el` last. Check `custom-file` for later
   setters if applicable. Being last in the loader does not make a section
   the final writer.
3. **Startup and first use.** Distinguish registration from execution.
   Identify the command, file, input, buffer, idle task or dependency that
   actually loads the library. Compare `featurep` and `autoloadp` before and
   after that event. A forced `require` can hide a missing trigger.
   `doom-after-init-hook` installs the leader keys here. Command-line
   `--eval` can run earlier. First-file, first-buffer and first-input hooks
   depend on what the session does, including files passed at startup.
4. **Mode and buffer.** Visit a disposable file of the right type in the
   relevant environment. Check `major-mode`, remapping, parent and child
   hooks, minor modes, local settings and the final binding or value.
   File and directory locals normally follow mode hooks. Doom runs
   `MODE-local-vars-hook` from local-variable processing and skips hidden
   internal buffers. A package can trigger that processing early, as in
   [the Jinx example](../../../../references/jinx.md#file-local-settings).

For example, evaluate this in a fresh Doom session, then in a newly visited
`.md` file. Substitute the feature and command under review. An autoload
can make the command callable before the library has loaded.

```elisp
(list (modulep! :lang markdown) (featurep 'markdown-mode)
      (autoloadp (symbol-function 'markdown-mode)) major-mode
      (local-variable-p 'fill-column) fill-column)
```

For an unexpected order, trace just the relevant hooks in a disposable
session. Record the event, mode and value at each boundary. Remove temporary
observers afterward. Avoid manually running whole hooks to simulate startup.

### Choose the smallest timing change

Use the [API guide](../../../../DOOM-API.md#2-the-core-macros-learn-these-first)
for syntax. Set an option before its first read, install an autoloaded launcher
before first use, and defer map edits until the map exists. `after!` waits
for a feature and runs immediately if it is already loaded. For a setting
shared by two providers, check who writes it last. For example, the Org
backend in `sections/completion.el` waits for both Org and Company.

Reproduce the original action after the edit, compare new messages and verify
the final state. Use [collision checks](ELISP.md#collision-checks) when a later
writer or overlapping hook is suspected. Test both plausible load orders in
fresh sessions when they can change the outcome. Avoid timers, forced eager
loads and global section reordering as substitutes for a known dependency.

Checked against Doom `ac649cce` on 2026-12-29. Start with the load-order
comment in `lisp/doom.el`. Verify disputed details in `doom-initialize`,
`doom-finalize`, `lisp/lib/profiles.el` (`doom-profile--generate-load-modules`)
and `lisp/doom-start.el` (`doom-run-local-var-hooks-h`).
Use [the source finder](../../../../references/INDEX.md#source-finder) for module files.

## Module Flags

Flags (`+keyword`) parametrize a module — switching backends (`+eglot` vs the default lsp-mode), enabling features (`+roam`),
changing UI (`+childframe`, `+icons`), or pulling in packages (`+dirvish`).

Use `M-x doom/help-modules`, then search the module directory for the flag. Flags can be handled inline.

See `DOOM-API.md` for a table of common flags used in this repo and the canonical Doom API guide.

## Doom Variables

| Variable           | Value                           |
| :----------------- | :------------------------------ |
| `doom-user-dir`    | `~/.config/doom/`               |
| `doom-cache-dir`   | `~/.config/emacs/.local/cache/` |
| `doom-modules-dir` | `~/.config/emacs/modules/`      |

These are safe to reference in config.el, e.g. `(expand-file-name "foo.el" doom-user-dir)`.

## Reload Without Restarting

See [restart and reload limits](../../../../DOOM-API.md#6-reload-without-restarting).

## `:tools lsp` — Two Backends

| Flag        | Backend  | When                          |
| :---------- | :------- | :---------------------------- |
| `+eglot`    | eglot    | Simpler, built-in integration |
| No `+eglot` | lsp-mode | More features, more config    |

Language modules like `(python +lsp)` inherit whichever backend is active — they don't select their own. Configure only
the backend you've enabled, not both.

## Official templates

Doom ships canonical example files at `~/.config/emacs/static/`:

- `config.example.el`
- `init.example.el`
- `packages.example.el`

Compare templates when investigating defaults. Preserve local settings and conventions. Restore template comments only on request.
