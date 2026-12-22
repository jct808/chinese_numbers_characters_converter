# ChineseNumber

Convert integers to Traditional Chinese financial numerals, such as the
uppercase characters commonly used on Taiwan banking and accounting documents.

## Installation

Add this line to your application's Gemfile:

```ruby
gem 'chinese_numbers_characters_converter'
```

And then execute:

    $ bundle install

Or install it yourself as:

    $ gem install chinese_numbers_characters_converter

## Usage

```ruby
require 'chinese_number' # or require 'chinese_numbers_characters_converter'

ChineseNumber.convert(2_131_231)
# => "貳佰壹拾參萬壹仟貳佰參拾壹元整"

ChineseNumber.convert('0010001')
# => "壹萬零壹元整"
```

Decimals (up to two places) become 角 and 分; full-width digits are accepted:

```ruby
ChineseNumber.convert('12.34')   # => "壹拾貳元參角肆分"
ChineseNumber.convert('12.05')   # => "壹拾貳元零伍分"
ChineseNumber.convert('１２')     # => "壹拾貳元整"
ChineseNumber.convert(-100)      # => "負壹佰元整"
```

### Options

```ruby
ChineseNumber.convert(2_131_231, style: :lowercase)
# => "二百一十三萬一千二百三十一元整"

ChineseNumber.convert(100, unit: '圓')      # => "壹佰圓整"
ChineseNumber.convert(100, suffix: false)   # => "壹佰元"
```

| Option   | Default      | Meaning                                              |
|----------|--------------|------------------------------------------------------|
| `style`  | `:financial` | `:financial` (壹貳參…) or `:lowercase` (一二三…)       |
| `unit`   | `"元"`       | Currency unit, e.g. `"圓"`                           |
| `suffix` | `true`       | Append `整` when there is no 角/分 part              |

`nil` returns `nil`. Non-numeric input or more than two decimal places raises
`ChineseNumber::InvalidInputError`; a number of 10^20 or more raises
`ChineseNumber::OutOfRangeError`. Both inherit from `ChineseNumber::Error`,
which is an `ArgumentError`. Pass decimals as strings
(or `BigDecimal#to_s('F')`) to avoid floating-point artifacts such as
`0.1 + 0.2`.

## Ruby on Rails

Add the gem to your Rails application's `Gemfile`:

```ruby
gem 'chinese_numbers_characters_converter'
```

Then install it:

```bash
bundle install
```

Rails loads gems from the bundle automatically, so you can call it from models,
controllers, helpers, jobs, or views:

```ruby
ChineseNumber.convert(10_001)
# => "壹萬零壹元整"
```

Example controller usage:

```ruby
class InvoicesController < ApplicationController
  def show
    @invoice = Invoice.find(params[:id])
    @total_in_chinese = ChineseNumber.convert(@invoice.total_cents / 100)
  end
end
```

Example view usage:

```erb
<%= ChineseNumber.convert(@invoice.total_amount) %>
```

## Development

After checking out the repo, run `bin/setup` to install dependencies. Then, run `rake test` to run the tests; a coverage report is written to `coverage/index.html` and the run fails if line or branch coverage drops below 100%. You can also run `bin/console` for an interactive prompt that will allow you to experiment.

To install this gem onto your local machine, run `bundle exec rake install`. To release a new version, update the version number in `version.rb`, and then run `bundle exec rake release`, which will create a git tag for the version, push git commits and tags, and push the `.gem` file to [rubygems.org](https://rubygems.org).

## Contributing

Bug reports and pull requests are welcome on GitHub at https://github.com/jct808/chinese_numbers_characters_converter. This project is intended to be a safe, welcoming space for collaboration, and contributors are expected to adhere to the [Contributor Covenant](https://www.contributor-covenant.org/) code of conduct.


## License

The gem is available as open source under the terms of the [MIT License](http://opensource.org/licenses/MIT).
