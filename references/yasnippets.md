# Yasnippet Reference

This checkout stores templates under `snippets/<major-mode>/`. The
[inventory](#snippet-inventory) records files and header values. To check
availability, inspect the active major mode, enablement of `yas-minor-mode`
and `M-x yas-describe-tables`. Try `M-x yas-expand` immediately after the
trigger. Tab can also be handled by indentation or Company.

## File Format

Each snippet file is plain text. A `# -*- mode: snippet -*-` line at the top tells Emacs which major mode to use when editing the file (optional, but recommended for proper syntax highlighting). Lines above a `# --` separator are metadata directives; the remainder is the template body.

```text
# -*- mode: snippet -*-
# name: <human-readable description>
# key: <trigger key>
# --
<template body>
```

Use explicit `# key:` and `# name:` headers here. Give each template in a mode
a distinct display name. Use an explicit `# uuid:` when identity must survive
a rename. See [recognized directives](snippet-validation.md#recognized-directives)
for parser defaults and support.

## Template Syntax

| Construct             | Example                                 | Meaning                               |
| --------------------- | --------------------------------------- | ------------------------------------- |
| `$0`                  | `$0`                                    | Final exit position (cursor end)      |
| `$1`, `$2`            | `$1`                                    | Tab-stop field (numeric order)        |
| `${1:default}`        | `${1:func_name}`                        | Field with default text               |
| `${2:${3:nested}}`    | -                                       | Nested field (field 3 inside field 2) |
| `$1`                  | `$1` (in body below field 1)            | Mirror — repeats field 1's text       |
| Mirror transformation | `${1:$(upcase yas-text)}`               | Recompute from the first field        |
| Embedded Lisp         | `` `(format-time-string "%Y-%m-%d")` `` | Evaluate at expansion time            |
| `\${`                 | `\${1:\$1}`                             | Escaped literal `${` (no expansion)   |

### Tab-stop order

- `$0` is always the final cursor position.
- Positive field numbers determine navigation order. Multi-digit numbers such as `$10` are valid.
- If a field has a default (`${1:default}`), the default text is inserted and selected so you can type over it.

### Mirrors

A bare `$1` after `${1:...}` has been defined mirrors the typed text into all occurrences. For example:

```text
# key: begin
# --
\begin{${1:environment}}
$0
\end{$1}
```

When you type `table` into the `environment` field, both `${1:environment}` and `$1` in `\end{$1}` get the value
`table`.

## Inheritance

Store JavaScript templates in `snippets/js-mode/`, matching the major mode
that Emacs activates. `snippets/typescript-mode/.yas-parents` names `js-mode`,
so TypeScript inherits those triggers alongside its own `int` and `type`.
`clg` leaves point inside empty parentheses. `log` selects a value field
and exits after the closing parenthesis. See [registration findings](snippet-validation.md#registration-findings)
for test coverage and limits.

## Snippet Inventory

### emacs-lisp-mode (14)

| Key      | Name                |
| -------- | ------------------- |
| add-hook | add-hook            |
| cond     | cond                |
| defmacro | defmacro            |
| defun    | defun               |
| dolist   | dolist              |
| dotimes  | dotimes             |
| header   | package header      |
| let      | let                 |
| let\*    | let\*               |
| push     | push                |
| se       | save-excursion      |
| unless   | unless              |
| wcb      | with-current-buffer |
| when     | when                |

### js-mode (12)

| Key   | Name                   |
| ----- | ---------------------- |
| =>    | curried arrow function |
| afn   | async function         |
| cl    | class with constructor |
| clg   | console.log()          |
| const | const                  |
| dob   | destructuring object   |
| filt  | `.filter(...)`         |
| for   | for loop               |
| if    | if statement           |
| log   | console.log with value |
| map   | `.map(...)`            |
| try   | try/catch              |

### json-mode (1)

| Key | Name       |
| --- | ---------- |
| :   | key: value |

### latex-mode (9)

| Key   | Name                |
| ----- | ------------------- |
| begin | `\begin{} / \end{}` |
| bm    | `\begin{bmatrix}`   |
| cs    | `\begin{cases}`     |
| enum  | `\enumerate`        |
| fig   | figure              |
| fr    | `\frac{}{}`         |
| it    | `\itemize`          |
| sec   | section             |
| ssec  | subsection          |

### markdown-mode (5)

| Key   | Name                             |
| ----- | -------------------------------- |
| ##    | `## heading`                     |
| ---   | `---`                            |
| [     | <code>[link]&#40;url&#41;</code> |
| ```   | code block                       |
| table | table                            |

### org-mode (8)

| Key   | Name                |
| ----- | ------------------- |
| <e    | #+begin_example     |
| <h    | #+begin_export html |
| <q    | #+begin_quote       |
| <v    | #+begin_verse       |
| [[    | link                |
| img   | image               |
| src   | #+begin_src         |
| table | table               |

### python-mode (13)

| Key    | Name                         |
| ------ | ---------------------------- |
| !py    | shebang python               |
| adef   | async def                    |
| cl     | class                        |
| def    | def function                 |
| for    | for ... in ... :             |
| ifmain | `if __name__ == "__main__":` |
| imp    | import                       |
| init   | `__init__`                   |
| log    | logging setup                |
| prop   | @property                    |
| test   | pytest test                  |
| try    | try/except                   |
| with   | with open                    |

### sh-mode (7)

| Key    | Name           |
| ------ | -------------- |
| !bash  | shebang bash   |
| case   | case statement |
| export | export         |
| fn     | function       |
| for    | for loop       |
| if     | if then        |
| while  | while loop     |

### text-mode (2)

| Key  | Name |
| ---- | ---- |
| date | date |
| todo | todo |

### typescript-mode (2)

| Key  | Name      |
| ---- | --------- |
| int  | interface |
| type | type      |

### yaml-mode (2)

| Key | Name       |
| --- | ---------- |
| :   | key: value |
| li  | list item  |

## Editing and verification

1. Inspect neighboring snippets and the installed Yasnippet documentation
   under `~/.config/emacs/.local/straight/repos/yasnippet/doc/`.
2. Use mirrors for repeated content and place `$0` where editing should
   resume, even if closing text follows.
3. Match the inventory to the actual `# key:` and `# name:` values, including
   punctuation. Check the directory count and any parent relationships.
4. Follow [snippet validation](snippet-validation.md) and test expansion,
   navigation and exit in the intended mode. Confirm the selected template
   comes from this checkout when another collection supplies the same trigger.

## External Resources

- **Official yasnippet documentation:** [joaotavora.github.io/yasnippet/](https://joaotavora.github.io/yasnippet/) — snippet syntax, field/mirror/transformation reference, and advanced usage.
- **Yasnippet GitHub repo:** [github.com/joaotavora/yasnippet](https://github.com/joaotavora/yasnippet) — issue tracker, examples, and source.
