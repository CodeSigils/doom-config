# Doom Emacs Agent Instructions

## Reference Map

Read this file first. Consult [PROFILE.md](PROFILE.md) when setup context matters.
For this checkout's Doom tasks use [doom-emacs](.agents/skills/doom-emacs/SKILL.md).
Its Quick Index routes to the relevant domain or topic. For Elisp changes,
read the matching [Doom API](DOOM-API.md) section. Use the
[source finder](references/INDEX.md#source-finder) for unfamiliar behavior.
Read only what the task needs.

Use the [manual fallback](.agents/skills/doom-emacs/domains/ELISP.md#manual-fallback)
when local Info is missing. For skill selection changes, follow the
[fresh-session checks](references/drift-prevention.md#fresh-session-checks).
Treat these as standing procedures. Mention them in a handoff only if
requested, newly relevant to a decision or blocking verification.

This file owns local policy and approval thresholds. The repository owns the
skill under `.agents/skills/doom-emacs/`. A discovery symlink can point there.
[README.md](README.md) covers setup and test commands. The
[ownership map](references/drift-prevention.md) resolves overlapping guidance.

## Source-First Reference Policy

Before editing `config.el`, `sections/*.el`, `init.el` or `packages.el`, check
the corresponding installed module under `~/.config/emacs/modules/<cat>/<mod>/`.
Verify flags, API semantics and load order against the installed definitions
and a matching use. For Emacs primitives use the installed Emacs help and
[Elisp guide](.agents/skills/doom-emacs/domains/ELISP.md). Check the affected
buffer when diagnosing effective behavior.

Consult local documentation, module README, source and available runtime help
before web research. Use external primary sources for explicit requests,
unresolved questions and upstream changes. Compare versions and report missing
evidence. Distinguish observed failures, possible causes and untested behavior.
An undocumented topic alone does not justify an audit or config change.

## Agent Workflow

- Inspect the target and `git status --short` before editing. Work sequentially, one concern per edit and commit. Learn from examples and implement only requested changes.
- For every config addition, change or regression, first [trace the affected load sequence](.agents/skills/doom-emacs/domains/ARCHITECTURE.md#trace-the-load-sequence) and [inspect relevant Emacs messages](.agents/skills/doom-emacs/domains/TROUBLESHOOTING.md#inspect-emacs-messages) before proposing a fix or editing. Afterward, repeat the real trigger and compare the final state and new diagnostics. State any unavailable evidence.
- On language, tooling or setup tasks and when reviewing or changing `init.el`, [review language activations](references/environment-setup.md#review-language-activations) from the current file. Check affected workflows and [propose missing dependencies](references/proposals.md) that matter to the user. Keep unrelated work focused.
- Evaluate `+tree-sitter` one language at a time. Before adopting it or moving to the next language, [verify the expected parser](references/tree-sitter.md#adoption-criteria) in real files for each affected file type and confirm the requested workflow works.
- Before changing a binding, function, option, hook or advice, run the relevant [collision checks](.agents/skills/doom-emacs/domains/ELISP.md#collision-checks). Preserve deliberate overrides. Verify the intended behavior and a neighboring or unaffected case after loading.
- Keep universal defaults and `load!` calls in `config.el`. Put feature settings, hooks and advice in the matching `sections/*.el`. Register new sections in the loader. Keep all bindings in `sections/keys.el`, loaded last.
- Use lexical-binding headers for runtime files and a purpose comment on line two of each section. Preserve the `packages.el` declaration header. Register added, renamed or removed `user/` functions in the profile.
- Include the skill and domains in reviews and audits. Recheck affected guidance after config edits. When API patterns change, inspect skill essentials and procedure sections C–E. Report discrepancies with installed source and fix them within authorized scope.
- For reusable findings, record date, checked version, evidence, limits and decision in the owning topic. Distinguish historical observations from current advice. Add a focused record only for a recurring gap. Update affected consumers in the same change, including skill routing when discovery changes.
- Run `check-parens` on changed Elisp before `doom sync`. After config edits run `doom sync` unless told otherwise, then `doom doctor` after every sync. Run relevant [behavioral tests](README.md#behavioral-tests) and exercise the changed behavior. Test-only edits need parentheses checks and affected tests. Docs and tooling alone need no sync.
- For snippet changes, check [registration and expansion](references/snippet-validation.md#validation-procedure) with the private collection alone and in Doom. Reload templates with `M-x yas-reload-all` or start a fresh session. Snippet-only changes need no sync.
- Run `bash scripts/check-stale-patterns.sh` for documentation, snippet or tooling changes and `bash scripts/run-offline-contracts.sh` before committing script changes. Run `git diff --check` before committing. See [local validation](README.md#local-validation) for hook installation and [Scripts](.agents/skills/doom-emacs/SKILL.md#scripts) for the inventory.
- On failure, stop and present output. Do not proceed past a failed step without confirmation.

## Decision Thresholds

| Authority level                | What the agent does                       | Examples                                                                                                                        |
| :----------------------------- | :---------------------------------------- | :------------------------------------------------------------------------------------------------------------------------------ |
| Do automatically               | Requested work within documented patterns | Comment/uncomment modules in `init.el`, add `package!` to `packages.el`, add `user/` functions, run `doom sync` + `doom doctor` |
| Propose (ask first)            | Structural changes beyond the edit target | New top-level files, custom modules, change completion backend, override Doom's core macros, modify popup rules broadly         |
| Never without explicit request | Destructive or irreversible operations    | `doom upgrade`, removing lines from `init.el` instead of commenting                                                             |

Discovery alone does not authorize an install or config change. Follow the
[proposal guide](references/proposals.md) for user decisions. Reuse existing
authorization within scope. When approval is needed, pause only the affected action.

**Automation threshold:** Every automated check must earn its keep on damage prevented, not
abstract consistency. A gate that blocks commits only for cosmetic violations or hypothetical
mistakes that have never occurred is not worth the friction it introduces. When proposing a new
check, state what actual harm it prevents and whether that harm has occurred in this project.
This principle was established by removing an emoji detection check after it was written and
committed — it didn't survive the cost-of-omission test.

## Completion Policy

- Preferred backend: `:completion company +childframe +tng` for the fuller Company experience. Company path completion in `sections/completion.el` uses `company-files` via `set-company-backend!` — preserve that.
- Keep Corfu as a commented `init.el` module line. Do not switch to Corfu/Cape (the `company-capf` backends in `sections/completion.el` are Company backends, not Corfu config).
- Do not remove lines from `init.el`; comment disabled modules instead.

## Defensive Config Policy

- Prefix private functions and variables with `user/`. Use `executable-find` when selecting external tools and preserve a working fallback.
- Check whether Doom already activates an integration. Guard optional entry points at use time when practical.
- Keep global defaults global — do not duplicate `delete-by-moving-to-trash` inside package blocks unless a package needs a different value.

## Security Policy

- Preserve user provenance. Omit agent credits and branding, respect human co-authors and review any `commit-msg` rejection. Never bypass hooks. The [local validation guide](README.md#local-validation) covers installation and the [security policy](SECURITY.md#local-validation-trust) covers trust and branch rules.
- Deliver authorized changes through a current pull request to `master`. Check the tested head and required checks before merging. Treat any published history repair as a separate owner decision.

- Follow [`SECURITY.md`](SECURITY.md) for vulnerability reporting and security scope. Do not open public issues for suspected vulnerabilities or include secrets/exploit details in public reports.
- When repository security scope, reporting channels, supported branch policy, or security-relevant controls/processes change, update `SECURITY.md` and keep `README.md`, `AGENTS.md`, and `references/INDEX.md` links/descriptions in sync in the same change.
- Never commit or paste raw secrets, tokens, credentials, private keys, or secret-bearing URLs into config, docs, scripts, snippets, commit messages, or logs. Redact evidence to filenames, paths, counts, or status.
- Treat suspected credential exposure as an incident: stop, rotate/revoke, and assess impact before cleanup. Git history rewrites do not replace rotation and require explicit, coordinated action.
- For GitHub Actions and tooling changes, prefer least-privilege permissions, pinned actions/images, and reviewed supply-chain updates; run the repo validation checks before committing.

## Markdown Policy

- No emoji in any Markdown file in this repo, including generated memory summaries, tables, and agent notes.
- Prettier auto-formats on save (`--parser markdown`). Installed globally via pnpm at `~/.local/share/pnpm/bin/prettier`.
- Pipe-display pitfall is caught automatically: the pre-commit hook and CI run `pipe_artifact_findings()` which blocks commits with `||` at line start in markdown table rows.

## Python Policy

- Ruff is the Python formatter and linter (not prettier). Installed globally at `~/.local/bin/ruff`.
- Format on save via `(format +onsave)` with explicit `set-formatter! 'ruff` for Python buffers.
- Type checking via `mypy` (run in CI/terminal), not via LSP in the editor.
- **Sibling-script consistency** — when editing one script in `scripts/`, grep its constants,
  paths, and patterns across sibling `.py` and `.sh` files before concluding. Shared values
  (`ROOT`, `SKILL_ROOT`, etc.) belong in a `_*.py` library module imported by all.
- **`_`-prefix convention** — files starting with `_` (e.g. `_repo.py`, `_checks.py`) are
  library modules, not standalone entry points. They are excluded from the script inventory
  check and do not appear in the SKILL.md Scripts table.
- **Compile-all gate** — run `python3 -m compileall -q scripts/` after editing Python;
  catches syntax errors the linter misses. (Also runs automatically in the
  pre-commit hook.)

## Drift Prevention

Use the [ownership map and check limits](references/drift-prevention.md) to
identify affected dependents. For portable shell searches prefer `grep -F`
for literals and `grep -E` for patterns. A historical example of stale guidance
may carry `<!-- stale-check: allow -->` on its line. Never suppress active guidance.

## Doom API Compliance

Follow [DOOM-API.md](DOOM-API.md) when editing or reviewing Elisp. Prefer Doom helpers when their semantics fit. Preserve scope, load order and hook timing. Use `setq!` for global options, `setq-local` for buffer settings and `setq` for lexical reassignment. Keep immediate dependencies explicit when needed.

## AI Context for Config Questions

Include the goal, affected file, Doom version (`doom version`), attempts and relevant error text. Use `scripts/ai-context.sh` for broader diagnostics only when needed. Review and redact errors and diagnostic output before sharing.

The `doom` binary lives at `~/.config/emacs/bin/doom`. If commands fail with "command not found," use the full path or add the bin directory to `$PATH`.
