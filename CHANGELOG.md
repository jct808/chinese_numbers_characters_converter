# Changelog

## 1.4.0

- Support decimals (up to two places) as 角 and 分.
- Accept full-width digits and signs.
- Add `style: :lowercase`, `unit:` and `suffix:` options.
- Non-integer input is no longer rejected; malformed input still raises `ArgumentError`.

## 1.3.0

- Renamed the gem to `chinese_numbers_characters_converter`.
- Added `require "chinese_numbers_characters_converter"` as an alias entry point.
