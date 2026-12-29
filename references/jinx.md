# Jinx Spell-Checking Reference

## Language Configuration

`jinx-languages` is a space-separated string of dictionary language codes passed to Enchant. This checkout requests

```elisp
(setq! jinx-languages "en_US el_GR")
```

## Dictionary availability

Check the dictionaries exposed to Enchant before changing providers.

```sh
enchant-lsmod-2 -list-dicts
```

On 2026-12-29 this host reported `el_GR` via Hunspell and `en_US` via
Aspell. `hunspell -D` lists Hunspell dictionaries only. It cannot establish
the full language inventory available to Jinx. Provider selection may vary
across systems. Verify correction in Emacs before concluding that it works.

To add a language, check its reported code and provider. If missing, identify
the matching distribution package and follow host provisioning policy. Add
the code to the setting in `sections/spellcheck.el` for a persistent change.

## Source

The authoritative Jinx source lives in the installed straight repo:

```
~/.config/emacs/.local/straight/repos/jinx/jinx.el
```

Key documentation found inline in the source:

| Variable              | Type   | Description                                                                     |
| --------------------- | ------ | ------------------------------------------------------------------------------- |
| `jinx-languages`      | string | "Dictionary language codes, as a string separated by whitespace."               |
| `jinx-save-languages` | symbol | Whether to save `jinx-languages` as a file-local variable (`'ask`, `t`, `nil`). |
| `jinx-delay`          | float  | Idle timer delay before checking.                                               |
| `jinx-include-faces`  | list   | Faces to check per mode (comments, strings, etc.)                               |

## Verification

To confirm Jinx sees the dictionary:

1. Open a buffer in a mode that enables Jinx (text-mode, prog-mode, etc.)
2. Use `C-h v jinx-languages` to inspect the active value. `M-x jinx-languages` changes it and can offer to save file-local settings.
3. Misspell a word — Jinx should underline it in the active languages.
4. Correct with `M-$` (`jinx-correct`) and check `C-M-$` (`jinx-languages`).
   Disable Jinx in the test buffer. The original bindings should return,
   including `ispell-word` in ordinary text and `dired-hide-all` in Dired.
   The spelling actions under `SPC S` depend on Jinx. Greek input remains available.

## File-local settings

On 2026-12-29 with Doom `ac649cce`, Emacs 30.2 and Jinx `b08ec1c`, a
disposable Markdown file set `fill-column` to 89. Jinx called
`hack-local-variables` during the parent text hook. Doom's
`markdown-mode-local-vars-hook` observed 89 before the Markdown hook
set 90. Normal file processing then restored 89 without rerunning Doom's
guarded hook. With the Jinx text hook removed in a separate test session,
the Markdown hook ran before the local-vars hook. Neither run logged a
relevant warning.

Check the final buffer value after visiting a file. If timing matters,
inspect the caller of `hack-local-variables` and the buffer's
`doom-inhibit-local-var-hooks` before changing hook order. This observation
alone does not justify disabling spelling or rerunning local variables.

## Compatibility and dependencies

Jinx 2.7 requires `compat` 31. The private `packages.el` unpins `compat` so
the dependency can supply `completion-table-with-metadata`, `incf` and
`decf`. On 2026-12-29, after removing private aliases, Emacs 30.2 reported
`compat-31.elc` for both macros via `symbol-file`. Jinx detected and navigated
to a misspelling in a disposable text buffer. Check the loaded provider in
a fresh session before introducing a workaround.

YAML uses the inherited text-mode hook. An additional YAML hook ran
`jinx-mode` twice on this checkout. Verify one activation after changes
to the mode hierarchy.

Jinx needs Enchant and dictionaries at runtime, plus Enchant development files
and `pkg-config` to build. Check `pkg-config --exists enchant-2` and `enchant-lsmod-2 -list-dicts`
when diagnosing dependencies. After configuration changes, run `doom sync`,
restart Emacs, and exercise correction in a Jinx-enabled buffer. Check the Jinx
checkout for local changes before updating it.

## Related

- `sections/spellcheck.el` — configuration in this repo
- `hunspell -D` — list dictionaries visible to Hunspell
