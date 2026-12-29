# Doom Emacs Best Practices

Use this guide to assess a proposed change. [AGENTS.md](../AGENTS.md) owns
requirements, [DOOM-API.md](../DOOM-API.md) owns API examples and the
[source finder](INDEX.md#source-finder) locates the installed implementation.

## 1. Macro decisions

Check whether the replacement preserves the original scope, timing and
activation. These are the decisions behind the pre-commit diagnostics.

| Intent           | Review question                                                                                                                             |
| ---------------- | ------------------------------------------------------------------------------------------------------------------------------------------- |
| Deferred setup   | Can `after!` wait for an existing trigger, or should `use-package!` provide one? Keep `require` where code immediately needs the library.   |
| Module condition | Does `modulep!` check the flag on the module that consumes it?                                                                              |
| Global option    | Does `setq!` invoke a custom setter? Check whether the option should instead be local to a buffer.                                          |
| Binding          | Does `map!` target the intended map and state without shadowing a prefix?                                                                   |
| Advice           | Can a hook or option solve the problem? If advice is necessary, name it with `defadvice!`, inspect the original signature and test removal. |

## 2. Scope and optional integrations

Use the `user/` namespace for private functions and variables. Keep optional
entry points guarded where appropriate. A guard evaluated before the package
loads can silently skip configuration. Test the actual command in a fresh
session and check the disabled case when it matters.

## 3. File organization

Keep the lexical-binding cookie on line one of runtime files. Section purpose
comments describe the feature. Check the installed provider before adding
a compatibility shim. The [Jinx dependency](jinx.md#compatibility-and-dependencies)
illustrates why a global alias can mask a package definition. Keep the loader
focused on universal defaults and section ordering.

## 4. Startup and first use

Use the [load sequence](../.agents/skills/doom-emacs/domains/ARCHITECTURE.md#trace-the-load-sequence)
to distinguish startup costs from first use. Check that deferred work
remains reachable. Binding a launcher only after its package loads can
remove the very trigger needed to load it.

For external tools, check `executable-find` in the running Emacs. Leave the
working default intact if no proposed alternative exists. Verify a real
operation in the affected buffer before recommending a PATH change.

## 5. Verification

Choose the smallest [behavioral test](../README.md#behavioral-tests) that
can expose the regression. Use the [workflow checks](../.agents/skills/doom-emacs/domains/TROUBLESHOOTING.md#workflow-smoke-checks)
for interactions the tests cannot establish. See [Agent Workflow](../AGENTS.md#agent-workflow)
for required checks.

## 6. Keybinding Conventions

Keep bindings searchable in `sections/keys.el` and behavior in the feature
section. Prefer a free sibling key, a mode map or a state-specific binding.
Reserve global overrides for a deliberate need across modes. Replacing a
prefix can hide an entire command family. A binding on an enabled minor
mode's map can preserve existing keys when the feature is inactive.

Use the [binding procedure](../.agents/skills/doom-emacs/domains/PROCEDURES.md#e-setting-a-keybinding)
and [collision checks](../.agents/skills/doom-emacs/domains/ELISP.md#collision-checks)
before choosing or changing a chord.

## 7. Package and architecture decisions

Check whether an enabled module already supplies a package. Follow the
[package lifecycle](package-management.md) before proposing a pin change.
For private interfaces such as `company-files--regexps`, identify the installed
implementation, isolate the dependency and retain a regression case for the
user-visible behavior.

The current split borrows centralized bindings and explicit module loading
from [ztlevi](https://github.com/ztlevi/doom-config). It keeps code navigable
without a tangling step. A flat configuration such as
[hlissner's](https://github.com/hlissner/.doom.d) or a literate one such as
[Tecosaur's](https://tecosaur.github.io/emacs-config/config.html) illustrates
other trade-offs. Reconsider the structure only when a specific maintenance
problem justifies the migration and verification cost.
