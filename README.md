# ChineseNumber

[![Gem Version](https://img.shields.io/gem/v/chinese_numbers_characters_converter)](https://rubygems.org/gems/chinese_numbers_characters_converter)
[![CI](https://github.com/jct808/chinese_numbers_characters_converter/actions/workflows/ci.yml/badge.svg)](https://github.com/jct808/chinese_numbers_characters_converter/actions/workflows/ci.yml)

Convert numbers to Traditional Chinese numerals, including the uppercase
financial characters (壹貳參…) used on Taiwan banking and accounting documents.
Supports negative numbers, decimals (角/分) and a lowercase style.

## Installation

Add this line to your application's Gemfile:

```ruby
gem 'chinese_numbers_characters_converter'
```

Then run `bundle install`, or install it yourself with:

    $ gem install chinese_numbers_characters_converter

Requires Ruby 3.2 or newer.

## Usage

```ruby
require 'chinese_number' # or require 'chinese_numbers_characters_converter'

ChineseNumber.convert(2_131_231)
# => "貳佰壹拾參萬壹仟貳佰參拾壹元整"

ChineseNumber.convert('0010001')   # => "壹萬零壹元整"
ChineseNumber.convert(0)           # => "零元整"
ChineseNumber.convert(-100)        # => "負壹佰元整"
```

Decimals (up to two places) become 角 and 分. Full-width digits are accepted:

```ruby
ChineseNumber.convert('12.34')   # => "壹拾貳元參角肆分"
ChineseNumber.convert('12.5')    # => "壹拾貳元伍角"
ChineseNumber.convert('12.05')   # => "壹拾貳元零伍分"
ChineseNumber.convert('0.5')     # => "伍角"
ChineseNumber.convert('１２')     # => "壹拾貳元整"
```

### Options

```ruby
ChineseNumber.convert(2_131_231, style: :lowercase)
# => "二百一十三萬一千二百三十一元整"

ChineseNumber.convert(100, unit: '圓')      # => "壹佰圓整"
ChineseNumber.convert(100, suffix: false)   # => "壹佰元"
```

| Option   | Default      | Meaning                                         |
|----------|--------------|-------------------------------------------------|
| `style`  | `:financial` | `:financial` (壹貳參…) or `:lowercase` (一二三…)  |
| `unit`   | `"元"`       | Currency unit, e.g. `"圓"`                      |
| `suffix` | `true`       | Append `整` when there is no 角/分 part         |

### Input and limits

- `nil` returns `nil`.
- Accepts Integers, Floats and numeric Strings, with an optional `+` or `-`
  sign. Leading zeros and surrounding spaces are ignored.
- At most two decimal places. Pass decimals as strings (or
  `BigDecimal#to_s('F')`) to avoid floating-point artifacts: `0.1 + 0.2` has
  more than two decimal places and is rejected.
- Numbers up to 10^20 - 1 (京) are supported.

### Errors

| Error                              | Raised when                                      |
|------------------------------------|--------------------------------------------------|
| `ChineseNumber::InvalidInputError` | Input is not a number, has more than two decimals, or `style` is unknown |
| `ChineseNumber::OutOfRangeError`   | The number is 10^20 or larger                    |

Both inherit from `ChineseNumber::Error`, which is an `ArgumentError`, so
`rescue ArgumentError` also works.

## Ruby on Rails

Add the gem to your `Gemfile` and run `bundle install`. `ChineseNumber.convert`
is a plain module method, so you can call it from anywhere. A small helper is
usually all you need:

```ruby
module InvoicesHelper
  def amount_in_chinese(amount)
    ChineseNumber.convert(amount.to_d.to_s('F'))
  end
end
```

```erb
<%= amount_in_chinese(@invoice.total_amount) %>
```

## Development

Run `bin/setup` to install dependencies, then `rake test` to run the tests. A
coverage report is written to `coverage/index.html`, and the run fails if line
or branch coverage drops below 100%. `bin/console` opens an interactive prompt.

To release a new version, update `lib/chinese_number/version.rb` and
`CHANGELOG.md`, then run `bundle exec rake release`. It tags the version,
pushes the commits and tag, and pushes the `.gem` file to
[rubygems.org](https://rubygems.org).

## Contributing

Bug reports and pull requests are welcome on
[GitHub](https://github.com/jct808/chinese_numbers_characters_converter).
Contributors are expected to follow the
[Code of Conduct](CODE_OF_CONDUCT.md), based on the
[Contributor Covenant](https://www.contributor-covenant.org/).

## License

Available as open source under the terms of the
[MIT License](https://opensource.org/licenses/MIT).
