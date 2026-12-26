# 0002. A sealed `UnitConverter` with `Affine` and `Reciprocal`

Date: 2026-12-26 · Status: accepted

## Context

Until 1.0 every unit was `value × factor + offset` against its category's base unit (temperatures need the
offset). Fuel economy breaks that: L/100 km is inversely proportional to km/L (`L/100 km = 100 / (km/L)`), so
no factor or offset maps one to the other. Brazil uses km/L, the US mpg and Europe L/100 km, so the category
needs both kinds in one list. Inverse units also have a value with no answer: 0 L/100 km has no km/L (and
0 km/L has no L/100 km).

## Decision

`UnitConverter` (`lib/domain/models/unit_converter.dart`) is a sealed class with two kinds:

- `Affine(factor, offset)`: `base = value × factor + offset`.
- `Reciprocal(k)`: `base = k / value`, the same both ways. Fuel economy's base is km/L; L/100 km is
  `Reciprocal(100)`, mpg (US and imperial) are `Affine`.

`ConversionEngine.convert` returns `Result<double>`. Converting 0 out of a reciprocal unit, or into one when the
base value is 0, is `Error(ZeroInReciprocal())`, shown as "0 L/100 km can't be converted"; overflow stays
`Error(NonFiniteResult())`. Neither throws.

## Consequences

- A new kind of unit (a table lookup for shoe sizes, say) is a new subclass; the compiler then points at every
  `switch` that must handle it.
- Round-trip tests skip 0 for reciprocal pairs; the zero cases have their own tests.
- Units are still one hop through the base, so precision is the same as before for affine pairs.
