# Proposing changes to the user

Use this guide to decide which findings deserve a message and what decision
to put to the user. [Decision thresholds](../AGENTS.md#decision-thresholds)
govern authority. For language dependencies, first collect the
[activation evidence](environment-setup.md#review-language-activations).

## Decide what to surface

- **Blocked workflow.** Lead with the affected action and the smallest
  verified remedy. Identify whether the change belongs in Doom, the project
  or the host. Group symptoms with one cause into one proposal.
- **Uncertain cause.** State what was observed and what remains unknown.
  Run the next available read-only check. Ask for missing context only if
  it changes the choice, such as whether the target runs locally or remotely.
- **Optional improvement.** Include it when it serves a stated goal or the
  user asks for options. Describe the gain and upkeep. Omit unused helpers,
  working alternatives and unrelated warnings from routine handoffs.

Check prior decisions in the conversation and relevant project guidance.
Respect a declined or deferred option. Reopen it only on request or when the
goal, evidence or impact materially changes, and say what changed. A repeated
diagnostic alone adds no new evidence.

## Make the decision easy

Give the effect, the decisive evidence, one recommended action and a way to
verify it. Mention a trade-off or fallback when useful. If a choice remains,
ask one concrete question covering the proposed scope and the option to
leave things unchanged. For reviews, give the recommendation without demanding
an immediate decision. When the request already covers the remedy, follow
the [agent workflow](../AGENTS.md#agent-workflow) and report the outcome.

For example, the following question applies when the user wants Go language
services, the [Go findings](environment-setup.md#workflow-examples) still
hold and installing a host tool needs a decision.

> Doom found `go-mode`, but Eglot needs `gopls` for Go definition lookup.
> This checkout enables `(go +lsp)`. Neither the shell nor Doom found the
> server. I recommend adding `gopls` to your Go toolchain and checking
> definition lookup in a Go project. Should I install it for your user
> account or leave the setup unchanged?

After an approved change, report the observed result and any untested part.
Keep durable technical findings in the [owning topic](drift-prevention.md#ownership-and-dependencies).
