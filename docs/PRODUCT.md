# Units: product spec

## Problem
People need to convert units a few times a month (recipes, travel, DIY,
school). The most downloaded converters show ads, request the advertising ID
and sometimes network access, and are slow to use.

## Who it is for
Anyone with a phone who needs a quick, trustworthy conversion, offline.

## Scope for 1.0
- Categories: length, mass, temperature, volume, area, speed, time, digital storage.
- Type a value, pick "from" and "to" units, see the result instantly.
- Swap units with one tap; copy the result.
- Search units by name or symbol in the user's language.
- Favorites: pin conversions to the home screen of the app.
- Number formatting follows the device locale (decimal comma in pt-BR and es).
- Settings: theme, Support (one-time purchase), Rate, About, Licenses, Privacy.
- One-time support notice after 10 minutes of foreground use (see org plan).

## Out of scope for 1.0
- Currency (needs network), cooking ingredient densities, history sync, widgets.

## Acceptance criteria
- Every conversion round-trips within 1e-9 relative error.
- Cold start under 1 second on a mid-range Android phone.
- All screens pass Flutter a11y guideline tests and render at 200% text.
- Zero permissions in the Android manifest beyond what the store billing needs.
- Store descriptions contain the org's required statements.
