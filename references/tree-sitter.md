# Tree-sitter in Doom Emacs

Keep plain `javascript` for current JavaScript and TypeScript editing.
Revisit `(javascript +tree-sitter)` for JSX/TSX work or a specific need
for syntax-aware navigation, highlighting or editing. A repeated doctor
warning alone does not change this decision. For completion or definition
lookup, evaluate [language services](environment-setup.md#javascript-and-typescript)
separately.

## Adoption criteria

Apply the [one-language rule](../AGENTS.md#agent-workflow) to each proposed
`+tree-sitter` change. If a single Doom flag affects several languages,
test them separately in the same isolated trial. For example, the JavaScript
flag also changes TypeScript file handling. Verify every affected file type
before keeping the shared flag.

- **Verify.** In a fresh Doom session, open a representative file normally.
  Use the [buffer check](#what-controls-activation) to confirm that the expected
  language appears in the active parser list. Exercise the requested feature
  and check for regressions using the [migration steps](#before-switching).
- **Record.** Report the extension, selected mode, expected and observed parser
  languages, and workflow result. A loadable grammar, a `-ts-mode` name or a
  successful doctor check alone cannot establish activation.
- **Decide.** Adopt only when every required check passes. If a parser is missing,
  unexpected or unverified, or the workflow regresses, keep the working setup.
  Report the gap and resolve it before starting another language trial.

## What controls activation

Start with the [language activation checks](environment-setup.md#review-language-activations).
Trace one extension at a time through the installed modules.

| Layer     | What to check                                                                                                                                                                                                            |
| --------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| Emacs     | `(treesit-available-p)` checks native support. The library's supported grammar ABI range runs from `(treesit-library-abi-version t)` to `(treesit-library-abi-version)`.                                                 |
| Doom      | Compare `init.el` with `(modulep! :tools tree-sitter)` and the target flag, e.g. `(modulep! :lang javascript +tree-sitter)`. Inspect the language module's `config.el`, `packages.el` and `doctor.el`.                   |
| Selection | Follow `auto-mode-alist`, `major-mode-remap-alist`, `major-mode-remap-defaults` and the module's `set-tree-sitter!` calls. A direct file association can bypass a fallback.                                              |
| Grammar   | Check each relevant language with e.g. `(treesit-language-available-p 'typescript t)`. Inspect failure details locally for a missing library or an incompatible build.                                                   |
| Buffer    | Visit a real file without invoking a mode manually. Check `major-mode`, then `(mapcar #'treesit-parser-language (treesit-parser-list))` in that buffer. Verify the expected language and exercise the requested feature. |

`M-x +tree-sitter/doctor` checks for native support and a parser in the
current buffer. It does not identify which language is being parsed.
For other languages, derive the grammar list from the installed module.
For example, Go registers separate recipes for Go source and `go.mod`.
Preserve existing flags such as `+lsp` when evaluating a change.

## JavaScript and TypeScript

Checked 2026-12-29 with Doom `ac649cce` and Emacs 30.2. The tools module
was active. No language in `init.el` requested `+tree-sitter`. Native
support was present (ABI 13–15), but none of the four grammars below
was loadable. Two isolated graphical sessions visited disposable files
in opposite orders. No default parsers or new grammar messages appeared.

| File           | Observed plain mode                       | Target with the flag, from source | Doom grammar recipes  |
| -------------- | ----------------------------------------- | --------------------------------- | --------------------- |
| `.js`          | `js-mode`                                 | `js-ts-mode`                      | `javascript`, `jsdoc` |
| `.ts`          | `typescript-mode`                         | `typescript-ts-mode`              | `typescript`          |
| `.jsx`, `.tsx` | `js-mode`, `typescript-mode` respectively | `tsx-ts-mode`                     | `tsx`                 |

Opening JSX or TSX in a plain mode establishes file association only.
The [language module](https://github.com/doomemacs/core/blob/ac649cce2abd1eb9d6d3f161928f9a7665b63310/modules/lang/javascript/config.el)
registers both extensions directly with `tsx-ts-mode` when flagged.
Its [package declarations](https://github.com/doomemacs/core/blob/ac649cce2abd1eb9d6d3f161928f9a7665b63310/modules/lang/javascript/packages.el)
then omit `typescript-mode`. The [remapping code](https://github.com/doomemacs/core/blob/ac649cce2abd1eb9d6d3f161928f9a7665b63310/modules/tools/tree-sitter/config.el)
can skip the install prompt when a fallback is absent or unavailable.
Do not rely on first-open installation or automatic recovery of plain TypeScript.
The flagged modes were not enabled or tested in this audit.

## Before switching

1. Establish the working baseline and [inspect messages](../.agents/skills/doom-emacs/domains/TROUBLESHOOTING.md#inspect-emacs-messages).
   Identify which file types sharing the flag must keep working. Check
   for existing compatible grammars before [proposing](proposals.md) any build.
2. Compare the language module's recipes with the effective
   `treesit-language-source-alist` after loading `treesit` in the relevant
   profile. Recipes guarded by a disabled flag may be absent. Inspect
   `treesit-extra-load-path` and the active profile's data directory under
   `tree-sitter/`. A recipe describes a build source, not the provenance
   of a library already on disk.
3. Verify the trusted source, revision, source directory and ABI before
   compiling. The [Doom helper](https://github.com/doomemacs/core/blob/ac649cce2abd1eb9d6d3f161928f9a7665b63310/modules/tools/tree-sitter/autoload/tree-sitter.el)
   omitted `:commit` in an isolated Emacs 30.2 recipe test while retaining
   the source directory. The TypeScript and TSX recipes use that field,
   with separate `typescript/src` and `tsx/src` paths. Check the actual
   revision independently. Recheck this behavior after an upgrade.
4. For an authorized trial, follow the [configuration workflow](../AGENTS.md#agent-workflow)
   and apply the [adoption criteria](#adoption-criteria).
   In fresh buffers, verify each affected extension, parser, indentation,
   [snippet expansion](snippet-validation.md#registration-findings), formatting
   on save and affected keybindings. Check Eglot only where enabled.
   The [Doom tests](../tests/doom-tests.el) assert today's plain modes.
   Update those expectations and add parser assertions if adopting the flag.
5. If the trial fails or remains unverified, restore any flags changed for the trial,
   sync, run doctor and retest in a fresh session. Leave shared grammars
   in place while investigating.

For version-specific details, consult the installed
`modules/tools/tree-sitter/README.org`, the [Emacs 30.2 parsing manual](https://github.com/emacs-mirror/emacs/blob/emacs-30.2/doc/lispref/parsing.texi)
and [TypeScript mode source](https://github.com/emacs-mirror/emacs/blob/emacs-30.2/lisp/progmodes/typescript-ts-mode.el).
