# Working on this repo (humans and AI agents)

Part of the serenityapps org: free, open source (Apache 2.0), ad-free,
tracking-free, account-free utility apps.

## Non-negotiable rules
- No analytics, ads, crash reporting, or any SDK that collects data. No network calls.
- Request no permission the feature does not strictly need. This app needs none.
- UI uses only components from `serenity_ui` (serenityapps/kit, pinned by one SHA in `pubspec.yaml`). No Material widgets in app code.
- `dart run serenity_tool check` and `dart run serenity_tool policy` pass before a PR.
- Every user-facing string lives in `l10n/*.arb`. Never hard-code text.
- Every interactive widget has a semantic label; a11y guideline tests must pass.
- Every change ships with tests. Logic coverage stays at 90% or more.
- `flutter analyze` with zero warnings and `dart format` clean before a PR.
- Conventional Commits. Small PRs. One plan item per PR.

## How work is organized
- `docs/PRODUCT.md`: what the app is and is not.
- `docs/plans/`: one file per phase with a checklist. Pick the next unchecked item.
- `docs/STATUS.md`: where the last session stopped and what is next. Update it at the end of every session.
- `docs/decisions/`: ADRs for any non-obvious choice.

## When you need the maintainer
Open an issue labeled `needs-vitor` and move on to an item that does not depend on it.
