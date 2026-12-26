# Changelog

All notable changes to this app are recorded here, following
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and [SemVer](https://semver.org/).

## [Unreleased]

### Added
- The app opens on the converter with the last category, units and value (F2).
- "Too large to show" instead of a broken number when a result overflows.
- Locale-aware input (F3): "1,000" in English is a thousand, "1.234,5" in Portuguese, fractions like "1 1/2", and a "Read as …" hint when a separator was read as grouping.
- Text after the number ("5 km") switches the unit converted from once typing pauses, announced to screen readers; text that names no unit is ignored with a hint.
- Pressure, energy and power categories (Pa to kgf/cm², J to eV, W to BTU/h), plus decimetre, carat, imperial pint and fluid ounce, metric cup and US legal cup: 91 units in 11 categories, each factor cited.
- Unit names and aliases in English, Portuguese and Spanish ("polegadas", "kph", "lbs") are recognised after a typed number.

### Fixed
- "1,000" in English was read as 1.

### Changed
- The category is picked from a row on the converter instead of a separate start screen.
