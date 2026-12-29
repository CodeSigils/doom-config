# Documentation ownership and drift prevention

## Resolve disagreements

Use [AGENTS.md](../AGENTS.md) for what is permitted or required and
[SECURITY.md](../SECURITY.md) for security scope and handling. Determine what
is configured from the actual declarations and what runs from installed source
and the affected session. A user preference can intentionally differ from a
Doom default. When runtime and source disagree, check the loaded revision,
active buffer, flags and load order before changing either.

Change the owner first. Recheck consumers in the same change and edit those
whose claims, links or examples would become stale. A reminder to inspect a
file does not require an unrelated edit. Preserve dated observations as history
and label the current recommendation separately.

## Ownership and dependencies

| Question                                                                       | Owner                                                                                            | Recheck when it changes                                                                                          |
| ------------------------------------------------------------------------------ | ------------------------------------------------------------------------------------------------ | ---------------------------------------------------------------------------------------------------------------- |
| Permissions, workflow, mandatory checks and preferences                        | [AGENTS.md](../AGENTS.md)                                                                        | Skill routing, procedures and README entry points                                                                |
| Prioritizing findings and asking for user decisions                            | [Proposal guide](proposals.md)                                                                   | Check skill and workflow links. Keep permission rules in AGENTS.md                                               |
| Security scope, reports and controls                                           | [SECURITY.md](../SECURITY.md)                                                                    | Update AGENTS.md, README and the reference index in the same change                                              |
| Enabled modules, flags and package declarations                                | `init.el`, `packages.el`                                                                         | [Profile](../PROFILE.md) inventory, README highlights, setup, skill and domain assumptions                       |
| Runtime behavior and functions                                                 | `config.el`, `sections/*.el`                                                                     | Loader order, profile function table, README layout, affected tests, domain and topic examples                   |
| Human setup and test commands                                                  | [README.md](../README.md)                                                                        | CI, `tests/`, troubleshooting and usage links                                                                    |
| Doom API semantics and examples                                                | [DOOM-API.md](../DOOM-API.md), verified against the installed definitions                        | Skill essentials, procedure sections C–E and examples in tests                                                   |
| Design trade-offs and review questions                                         | [Best practices](best-practices.md)                                                              | Link to policy and API owners instead of copying their rules                                                     |
| Finding installed help, code and external sources                              | [Source finder](INDEX.md#source-finder)                                                          | `scripts/ai-context.sh`, Quick Index and [Elisp lookup](../.agents/skills/doom-emacs/domains/ELISP.md)           |
| Agent routing and executable script inventory                                  | [Skill](../.agents/skills/doom-emacs/SKILL.md) Quick Index and Scripts                           | Update for changed domain triggers, script names or purposes. Recheck CLI help, README and CI routing            |
| Startup, module order, deferred activation and mode timing                     | [Load sequence](../.agents/skills/doom-emacs/domains/ARCHITECTURE.md#trace-the-load-sequence)    | AGENTS.md, skill entry, procedures, source finder and API examples                                               |
| Emacs message inspection and diagnostic limits                                 | [Message checks](../.agents/skills/doom-emacs/domains/TROUBLESHOOTING.md#inspect-emacs-messages) | Load sequence, workflow smoke checks and relevant topic evidence                                                 |
| Config change recipes                                                          | [Procedures](../.agents/skills/doom-emacs/domains/PROCEDURES.md)                                 | Quick Index and affected API examples                                                                            |
| Binding precedence, symbol ownership and overwrite diagnosis                   | [Elisp collision checks](../.agents/skills/doom-emacs/domains/ELISP.md#collision-checks)         | Keybinding procedure, troubleshooting, API examples and regression tests                                         |
| Language activation and external dependencies                                  | [Environment](environment-setup.md#review-language-activations)                                  | Profile, procedures, README, troubleshooting and any examples in the proposal guide                              |
| Emacs package installation, sync and recovery                                  | [Package lifecycle](package-management.md)                                                       | Check package procedures, troubleshooting and API examples                                                       |
| Tree-sitter flags, grammar compatibility, parser checks and migration evidence | [Tree-sitter](tree-sitter.md#adoption-criteria)                                                  | Recheck agent workflow, language setup, skill routing, procedures, troubleshooting and affected mode tests       |
| Runtime diagnosis and workflow smoke checks                                    | [Troubleshooting](../.agents/skills/doom-emacs/domains/TROUBLESHOOTING.md)                       | Environment observations, behavioral tests and relevant topic references                                         |
| Integration decisions                                                          | [Jinx](jinx.md), [frames](frame-geometry.md) and [frame research](frame-geometry-research.md)    | Feature section, profile, tests and smoke checks                                                                 |
| Private templates, triggers and inheritance                                    | `snippets/` including `.yas-parents`                                                             | [Inventory and authoring guide](yasnippets.md), [regression tests](../tests/snippet-tests.el) and affected modes |
| Yasnippet directives, registration and verification limits                     | [Snippet validation](snippet-validation.md)                                                      | Check the authoring guide and README test commands after parser or test changes                                  |

## What checks establish

`scripts/validate-docs.py` and `scripts/_checks.py` implement the checks.
The validator reads the working tree when invoked directly. The pre-commit
hook checks an index snapshot and compiles Python. The separate message hook
and CI use the sanitizer pinned in `scripts/install-hooks.sh`. For pin or
policy changes, review [installation](../README.md#local-validation),
[trust](../SECURITY.md#local-validation-trust) and the CI hook fixtures.

- Blocking checks cover selected stale patterns, local paths, table structure,
  skill frontmatter, script and domain inventories, section loading and purpose
  comments, snippet metadata, macro names, selected disabled module claims,
  per-category module counts and custom function inventory.
- The staged-path reminders are advisory. They cannot verify that a dependent
  still gives correct advice. A green check does not prove flag equivalence,
  macro semantics, anchor validity, external links or runtime behavior.

When moving a file or renaming a heading, follow incoming links from the
README, references and skill, including fragments. Resolve skill links from
the canonical checkout. For external references, check the final destination
and the version it documents. A redirect to a homepage can hide a lost page.
Distinguish a sign-in prompt or blocked request from a confirmed broken link.

## Fresh-session checks

Use this procedure when the skill name, description, discovery path or
selection behavior changes, or when investigating a reported misroute.
Routine content edits need only the affected lookup and repository checks.

1. Verify the discovery link resolves to the intended checkout. Validate
   the skill with the installed skill-creator validator when available.
   These checks cover files and metadata only.
2. Use separate fresh Codex sessions with normal discovery and no prior
   conversation, explicit skill mention or instruction to select a skill.
   Keep the requests read-only. An explicit invocation tests loading only.
3. Inside the checkout, try “Why does Markdown completion preserve closing
   backticks here?” Expect the Doom skill, the completion section and a
   check against installed Company. Outside the checkout, try “How does
   an Emacs Lisp closure capture a variable?” Expect general Elisp guidance
   without applying this checkout's policy. Check an unrelated Doom checkout
   as a boundary case when one is available.
4. Inspect the session's actual skill-use evidence separately from answer
   quality. Record the client version, working directory, prompt and observed
   selection. If selection is invisible or independent sessions are unavailable,
   mark automatic selection unverified. Do not infer success from the answer.
5. Investigate observed misroutes before changing the description. Repeat the
   affected pair after a correction. Keep routine handoffs free of recurring
   follow-up requests when this check is unrelated to the change.

## Skill maintenance rationale

Checked 2026-12-29 against OpenAI's [Build skills](https://learn.chatgpt.com/docs/build-skills)
and [AGENTS.md guide](https://learn.chatgpt.com/docs/agent-configuration/agents-md).
Keep the repository rules in AGENTS.md and load specialized procedures on demand.
The discovery link points at the repository skill. Resolve relative links from
its real checkout. Frontmatter validation cannot predict automatic selection.
