# Environment setup

This configuration enables Doom modules in `init.el`; that file is the source
of truth. A fresh machine needs Doom Emacs and its prerequisites first. After
installing this configuration, run `doom sync` and `doom doctor`, then read the
installed README for each enabled module whose workflow you plan to use.

## Select dependencies from enabled workflows

### Review language activations

1. Read the current `doom!` form in the target user's `init.el`. Include
   unsaved buffer changes if available and relevant, distinguishing them
   from the file on disk. Check active `:lang` entries, flags, conditions
   and related `:tools`, `:editor`, `:completion` or `:checkers` settings.
   Comments, snippet folders and the profile alone cannot establish activation.
2. For a change, compare before and after, including staged and unstaged
   changes (`git diff HEAD -- init.el` for the combined view). Recheck affected
   languages when a shared backend changes. With no diff, use current declarations.
   Limit troubleshooting to the requested workflow. Cover all active languages
   for a full setup audit. Disabling a feature does not imply its packages
   are safe to remove.
3. Trace the desired operation through the [installed module](INDEX.md#source-finder).
   For example, run `bash scripts/ai-context.sh --module lang/go`. Check the
   README, flag guards, package declarations, config and doctor checks against
   private overrides in `packages.el` and `sections/`. Distinguish prerequisites
   for the operation from optional commands and alternative providers.
4. Verify the target session and project. Check `modulep!`, the actual major
   mode and backend. For Lisp libraries, check built-ins and Doom declarations,
   then `locate-library` and the real load trigger. Follow [package recovery](package-management.md#package-recovery)
   for a declared but unavailable library. For external tools, use the
   [runtime checks](#check-the-runtime) below. Consider project environments
   and remote execution. If only the shell finds the tool,
   investigate the environment before suggesting another installation.
5. [Propose](proposals.md) a missing package only after checking existing
   providers. Prefer the existing provider when it works. Identify the missing
   package or executable, its purpose and the correct
   installation scope. Verify package names against the target package source
   before giving install commands. Keep uncertain results explicit if the
   relevant session or project is unavailable.

For `+tree-sitter`, check [grammar availability](tree-sitter.md#what-controls-activation)
before proposing a build. Apply the [adoption criteria](tree-sitter.md#adoption-criteria)
one language at a time, even during a full setup review.

### Workflow examples

For the current setup, useful checks include:

| Enabled workflow                | Check before setup                                                             | Expected behavior                                                  |
| ------------------------------- | ------------------------------------------------------------------------------ | ------------------------------------------------------------------ |
| Go, Python, shell, YAML LSP     | An Eglot-compatible server for each language (Go uses `gopls`)                 | Server connects and offers relevant features in a project buffer   |
| JavaScript and TypeScript       | [Mode selection](#javascript-and-typescript), Node and Prettier for formatting | `.js` opens in `js-mode`, `.ts` in `typescript-mode`               |
| Python formatting               | `ruff` visible to Emacs                                                        | Saving a Python file formats it with Ruff                          |
| Markdown formatting and preview | `prettier` for formatting, a supported compiler and browser for preview        | Formatting and preview work in their respective workflows          |
| Jinx                            | Enchant and the requested dictionaries                                         | Corrections work for the configured languages; see [Jinx](jinx.md) |
| Org and Org-roam                | Configured notes directories and a usable Org-roam database                    | A disposable node can be indexed and found                         |
| vterm, PDF                      | Installed module prerequisites and build support                               | The particular terminal or PDF workflow works                      |
| Ansible, Docker, direnv         | Relevant executables for the features actually used                            | Their enabled integrations work when invoked                       |

For Markdown preview, inspect `+markdown-compile-functions` in the installed
`modules/lang/markdown/config.el`. Doom tries marked, Pandoc, markdown and
MultiMarkdown in order on this checkout. `sections/formatting.el` sends
`markdown-open` output through `xdg-open`. On Linux, compare
`xdg-mime query default text/html` with the application that opens. Check compilation and
browser launch separately.

For `(go +lsp)`, `gopls` is the server to check first. In a Go module, confirm
Eglot connects and try completion or jumping to a definition. Tools such as
`gomodifytags`, `gotests` and `gore` serve separate optional commands.
On 2026-12-29, Doom `ac649cce` reported missing `gopls` via
`modules/lang/go/doctor.el`. A fresh Doom session also confirmed
`(modulep! :lang go +lsp)` and `(modulep! :tools lsp +eglot)`. It located
`go-mode` and Go, and Eglot listed `gopls` for Go buffers. Neither that
session nor the shell found the server. A project connection was untested.
`scripts/ai-context.sh` checks both shell and accessible Emacs paths.
Recheck before recommending installation.

Doom does not install external language servers just because `+lsp` is enabled.
Inspect the installed Eglot server list and the relevant module README before
choosing one. In this environment `pylsp`, `bash-language-server`, and
`yaml-language-server` are used for Python, shell, and YAML respectively;
other machines can choose compatible alternatives. The installed Eglot also
lists Ruff as a Python server alternative. The Python server can provide
completion without changing the project's policy of running mypy separately.

### JavaScript and TypeScript

For ordinary `.ts` editing, this checkout enables plain `javascript` under
`:lang`. Doom supplies a pinned `typescript-mode` and `nodejs-repl`.
Keep the module in charge of file association. A private `auto-mode-alist`
rule or a second package declaration can conceal a stale profile.

- **Basic editing.** The [Doom module at the installed revision](https://github.com/doomemacs/core/blob/ac649cce2abd1eb9d6d3f161928f9a7665b63310/modules/lang/javascript/README.org)
  provides a plain mode without native grammar installation. Check
  `modules/lang/javascript/config.el` and `packages.el` after upgrades.
  The [typescript-mode maintainers](https://github.com/emacs-typescript/typescript.el)
  describe its limited ongoing development. Expect basic highlighting and indentation.
- **Syntax-aware editing or JSX/TSX.** Review the [Tree-sitter decision](tree-sitter.md#javascript-and-typescript)
  and [migration checks](tree-sitter.md#before-switching) before changing this module.
- **Language services.** Add `+lsp` only for requested language services
  after checking an Eglot-compatible server in the target project. The
  existing `:tools (lsp +eglot)` does not activate this language by itself.

Checked on 2026-12-29 with Doom `ac649cce` and Emacs 30.2. After sync,
a fresh session opened disposable `.ts` and `.js` files in the expected
modes. Prettier formatted a TypeScript file on save. See the
[snippet checks](snippet-validation.md#registration-findings) for expansion.
The module's `doctor.el` warns about reduced TypeScript support and missing
JSX/TSX support without `+tree-sitter`. Those warnings describe the chosen
feature set. Reassess if the workflow changes.

### Check the runtime

Check executable availability in both the shell and the actual Emacs session:
`command -v NAME` and `M-: (executable-find "NAME")`. A graphical session can
have a different `exec-path`; restart or reload as appropriate after installation
and follow [workflow smoke checks](../.agents/skills/doom-emacs/domains/TROUBLESHOOTING.md#workflow-smoke-checks).
For Eglot, use the [connection diagnostics](../.agents/skills/doom-emacs/domains/TROUBLESHOOTING.md#lsp-not-working)
before changing packages. A server can be on the path and still fail at startup.

On 2026-11-26 an isolated Doom session connected `pylsp`,
`bash-language-server`, and `yaml-language-server`, and Python completion
returned a relevant candidate. YAML server versions 2.0.0 and 1.25.0 installed
with the local pnpm setup exited because `vscode-languageserver-protocol` was
not found; 1.17.0 connected. The same 2.0.0 release installed with npm into an
isolated prefix connected from Doom. The temporary pnpm YAML server was removed
and the npm installation is exposed through the user's local executable path.
These are observations about this installation, not a general version or package
manager recommendation. Recheck package dependency resolution, the selected
executable, and an actual Eglot connection before upgrading or migrating tools.
The npm installation still requires a working Node executable in Emacs's
environment. Python and Markdown format-on-save were also
verified on disposable files; Jinx dictionary availability was checked, but
interactive spelling correction was not tested in that pass.

Use the [workflow smoke checks](../.agents/skills/doom-emacs/domains/TROUBLESHOOTING.md#workflow-smoke-checks)
to verify and report results. Keep host observations here dated so later
setup decisions use fresh evidence.

## Offline Emacs manuals

These manuals are optional for ordinary configuration work. Use the
[manual fallback](../.agents/skills/doom-emacs/domains/ELISP.md#manual-fallback)
unless offline access is requested or the missing documentation affects the task.

1. Check the target Emacs version and which manual fails. Inspect the local
   package catalogue for matching documentation. On this host on 2026-12-29,
   `apt-cache show emacs-common-non-dfsg` described the core documentation and
   `apt-cache policy emacs-common-non-dfsg` showed a 30.2 candidate, not installed.
   Package names and availability vary by distribution.
2. Install only when explicitly authorized, using the applicable host provisioning
   policy. For a chezmoi-managed task, follow that repository's entry rules and
   managed bootstrap dry run. A package candidate alone does not confirm support.
3. In a fresh Emacs session open both `(emacs)Top` and `(elisp)Top` with
   `M-x Info-goto-node`. Confirm that an index lookup for a known function
   such as `add-hook` reaches its entry. Record any remaining lookup failure.

## Notes and recovery

The configuration directory and the Org notes directory are separate. Backing
up the configuration alone does not back up notes, attachments, or other
user data. Identify the user's existing backup system, data locations, and
restore procedure before suggesting changes; do not infer that a backup exists
or copy private notes into a diagnostics report. Confirm recovery with a safe
test of a disposable copy when the user wants a restore exercise. Treat the
Org-roam database as separate from the source notes and inspect the installed
Org-roam documentation before proposing any rebuild or deletion.
Ask where notes and attachments are kept, whether they are covered by an
existing backup, and whether a restore has been tested; unknown answers are
gaps to report, not evidence of a missing backup.

For package and Doom recovery, see [package management](package-management.md)
and the troubleshooting guide. Preserve existing work and identify the backup
and target before restoring anything.
