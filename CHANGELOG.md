# Changelog

## 1.5.0 - 2026-12-22

### Added

- Support decimals (up to two places) as 角 and 分.
- Accept full-width digits and signs.
- Add `style: :lowercase`, `unit:` and `suffix:` options.
- Add `ChineseNumber::Error` (a subclass of `ArgumentError`), with
  `InvalidInputError` and `OutOfRangeError`, so callers can rescue gem errors
  specifically. Existing `rescue ArgumentError` code keeps working.

### Changed

- Require Ruby 3.2 or newer (previously 2.5).
- Decimal input such as `"12.5"` or `1.0` is no longer rejected. Malformed
  input still raises an `ArgumentError` (now `InvalidInputError`).
- Fix the gem name in the README and homepage metadata; add changelog and
  bug tracker links.

## 1.3.0

- Renamed the gem to `chinese_numbers_characters_converter`.
- Added `require "chinese_numbers_characters_converter"` as an alias entry point.
