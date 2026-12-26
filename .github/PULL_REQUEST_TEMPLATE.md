<!-- Managed by serenity_tool sync (kit templates/app/github/PULL_REQUEST_TEMPLATE.md). ENGINEERING §18. -->
Backlog item:

- [ ] One backlog item, id in the body, plan box ticked.
- [ ] Conventional title; CHANGELOG updated for feat/fix.
- [ ] Layers respected; async or fallible actions are Commands.
- [ ] Every fallible call returns or handles a `Result`; no untyped or empty catch; no dropped futures.
- [ ] Strings in every `serenity.yaml` locale (en, pt, es) with `@` descriptions.
- [ ] Tests for success and failure; coverage gates green and not lower; the item's integration test for its ACs.
- [ ] A11y suite and 2× text on every touched screen; changed goldens listed with reasons.
- [ ] No new dependency or permission without ENGINEERING §13.1 and an ADR.
- [ ] No network, user-content logging or clipboard read added.
- [ ] No `hashCode`/`Object.hash` in anything persisted; no `Timer`/`DateTime.now()` outside `SystemClock`.
- [ ] Size budget green.
- [ ] `STATUS.md` updated; ADR for non-obvious choices.
- [ ] Passes the DELIGHT items it touches and breaks no ANTI-FEATURES rule.
- [ ] No check weakened.
- [ ] Merge conflicts with `main` resolved and CI green after the rebase.
