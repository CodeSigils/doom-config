# Snippet Validation Reference

Start with the installed Yasnippet checkout in
`~/.config/emacs/.local/straight/repos/yasnippet/`. Read the relevant section
of `doc/snippet-development.org` or `doc/snippet-organization.org`, then
check `yasnippet.el` and exercise a trusted template in the affected mode.
Use the [upstream manual](https://joaotavora.github.io/yasnippet/) for a
specific remaining question and compare revisions.

## Header / Directive Parsing (from `yas--parse-template`)

The parser in `yasnippet.el` works like this:

1. Searches for `^# --\\s-*\n` (a line containing `# --` with optional trailing whitespace).
2. If found: everything above is the directive header, everything below is the template body.
3. If NOT found: the entire file is treated as the template body (no directives).
4. The parser reads directive names and trims surrounding whitespace from values. See `yas--parse-template` for the precise pattern.

### Recognized Directives

The parser recognizes exactly 9 directive names:

| Directive     | Action                                                                                            |
| ------------- | ------------------------------------------------------------------------------------------------- |
| `key`         | Sets trigger key (defaults to filename if absent)                                                 |
| `name`        | Sets display name (defaults to filename if absent)                                                |
| `condition`   | Emacs-Lisp condition (evaluated with `yas--read-lisp`)                                            |
| `group`       | Menu grouping (split on `.` for nesting)                                                          |
| `expand-env`  | Override variables during expansion (`let` varlist form)                                          |
| `binding`     | Direct keybinding                                                                                 |
| `type`        | `snippet` (default) or `command`                                                                  |
| `uuid`        | Template identity within a mode, defaults to the name. A duplicate replaces the earlier template. |
| `contributor` | Acknowledged (parser no-ops this)                                                                 |

Unrecognized directives produce a warning message but do not prevent loading.

### What is NOT a directive

- `# -*- mode: snippet -*-` — an Emacs file-local variable, completely ignored by the parser. It tells Emacs to use snippet-mode when editing the file.

### `# key:` vs filename

From the parser source:

```elisp
(unless (or key binding)
  (setq key (and file (file-name-nondirectory file))))
```

If neither `key` nor `binding` is set, the key defaults to the filename. An explicit `# key:` always overrides.

### `# name:` defaults

From the parser source:

```elisp
(name (and file (file-name-nondirectory file)))
```

`# name:` defaults to the filename. It is optional but recommended for human readability.

## Field navigation

Numbered fields support bare and placeholder forms, including multi-digit
numbers. Repeated references can mirror earlier fields. Navigation follows
field numbers. `$0` marks the exit position and may precede closing text.
See the installed parser's `yas--field-regexp` and the manual sections on
embedded Lisp, mirrors and transformations.

## Validation procedure

Run `bash scripts/check-stale-patterns.sh` at the repository root.
`snippet_syntax_findings` in `scripts/_checks.py` looks for a separator
prefix, a key or name line, and nondecreasing positive bare numeric references.
It skips `.yas-parents`, ignores zero and does not parse braced fields.
A repeated mirror can trip this ordering heuristic. Investigate the actual
expansion before changing a template. Directory counts do not verify names,
uniqueness, inheritance or expansion.

Run the [snippet tests](../README.md#behavioral-tests) against the private
collection alone first. Doom also supplies a TypeScript parent file and
templates that can mask a regression. Repeat with the bundled collections
in a fresh Doom session. Check the template's origin for shared keys.

In a disposable buffer, use `M-x yas-describe-tables` and expand the actual
trigger. Type into a field, check its mirrors, navigate and verify the exit
position. When editing a snippet, `M-x yas-tryout-snippet` helps isolate its
body. Verify registration separately after reloading the relevant templates.
Only expand trusted snippets because they can execute Lisp.

## Registration findings

On 2026-12-29, Emacs 30.2 and Yasnippet `c1e6ff2` exposed two gaps in
the private collection. The old directory used the alias `javascript-mode`
while TypeScript inherited `js-mode`. The two logging templates used the
same default identity, so only eleven of twelve JavaScript keys registered.

After the [directory and name changes](yasnippets.md#inheritance), isolated
TypeScript lookup returned all twelve private JavaScript triggers plus
`int` and `type`. The tests use `js-mode` and activate the `typescript-mode`
table via `yas-activate-extra-mode` in a separate buffer.

Before enabling the JavaScript module, manually invoking the built-in
`typescript-ts-mode` exposed all fourteen private templates even though
`sample.ts` opened in `fundamental-mode`. This was a file association gap.

After [enabling plain JavaScript](environment-setup.md#javascript-and-typescript),
a fresh Doom session opened actual `.ts` files in `typescript-mode` and
`.js` files in `js-mode`. The TypeScript buffer exposed all fourteen private
templates and the JavaScript buffer exposed twelve. Both `clg` and `log`
expanded in both modes. Keep the file association check in
[the Doom tests](../tests/doom-tests.el) separate from the isolated
[inheritance checks](../tests/snippet-tests.el).
