# Changelog

All notable changes to Pick-ups database are documented here.

## [1.2.0] - 2026-07-23

### Added

- Added sorting of pick-up points by name, district, or marketplace.
- Added district selection and multi-select marketplace filters with select-all and reset actions.
- Added local Excel `.xlsx` export with all PVZ business fields, a frozen header row, filters, and readable column widths.

### Changed

- Removed city and “Все ПВЗ” icons from the sidebar for a cleaner hierarchy.
- Combined JSON and Excel export options into one native toolbar menu.
- Separated toolbar actions into explicit circular Liquid Glass controls.
- Replaced nested filter menus with a persistent popover so multi-select changes stay open and update immediately.
- Updated the application bundle version to 1.2.0.

### Removed

- Removed the PVZ duplication action from the toolbar.

## [1.1.0] - 2026-07-23

### Changed

- Raised the minimum supported system version to macOS 26.
- Adopted native Liquid Glass toolbar grouping, search placement, and prominent action buttons.
- Kept the existing three-column `NavigationSplitView` layout and native lists and forms.
- Removed the legacy PVZ number from the list, editor, confirmation messages, validation, and new exports.
- Updated the application bundle version to 1.1.0.

### Compatibility

- Added JSON schema version 3 without legacy PVZ numbers.
- Preserved imports from JSON schema versions 1 and 2.
- Kept legacy identifiers internally so databases created by version 1.0 continue to open without data loss.

## [1.0.0] - 2026-07-23

### Added

- Local city and pick-up point catalog for macOS.
- Creation, editing, duplication, deletion, search, and city filtering.
- JSON import and export.
- Empty first launch with no bundled business data.
- Local SwiftData persistence and adaptive application icon.

[1.2.0]: https://github.com/pavelrakcheev/pick-ups-database/releases/tag/v1.2.0
[1.1.0]: https://github.com/pavelrakcheev/pick-ups-database/releases/tag/v1.1.0
[1.0.0]: https://github.com/pavelrakcheev/pick-ups-database/releases/tag/v1.0.0
