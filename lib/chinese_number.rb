# frozen_string_literal: true

require "chinese_number/version"

module ChineseNumber
  # Base class for all errors raised by this gem. It inherits from
  # ArgumentError so existing `rescue ArgumentError` code keeps working.
  class Error < ArgumentError; end

  # Raised when the input is not a supported number, or an option is invalid.
  class InvalidInputError < Error; end

  # Raised when the number is larger than the supported range (below 10^20).
  class OutOfRangeError < Error; end

  # Converts a number to Chinese numerals.
  #
  # @param input_num [Integer, Float, String, nil] number with at most two
  #   decimal places; full-width digits are accepted
  # @param style [Symbol] :financial (壹貳參…) or :lowercase (一二三…)
  # @param unit [String] currency unit, default "元"
  # @param suffix [Boolean] append "整" when there is no jiao/fen part
  # @return [String, nil] nil when input is nil
  # @raise [ChineseNumber::InvalidInputError] malformed input or bad option
  # @raise [ChineseNumber::OutOfRangeError] number is 10^20 or larger
  def self.convert(input_num, style: :financial, unit: "元", suffix: true)
    Converter.run(input_num, style: style, unit: unit, suffix: suffix)
  end

  class Converter
    STYLES = {
      financial: { digits: %w[零 壹 貳 參 肆 伍 陸 柒 捌 玖].freeze, units: ["", "拾", "佰", "仟"].freeze },
      lowercase: { digits: %w[零 一 二 三 四 五 六 七 八 九].freeze, units: ["", "十", "百", "千"].freeze }
    }.freeze
    SECTION_UNITS = ["", "萬", "億", "兆", "京"].freeze
    NUMBER_PATTERN = /\A([+-]?)(\d+)(?:\.(\d+))?\z/.freeze

    def self.run(input_num, style: :financial, unit: "元", suffix: true)
      return unless input_num

      table = STYLES.fetch(style) { raise InvalidInputError, "unknown style: #{style.inspect}" }
      sign, integer, fraction = parse(input_num)

      integer_text = integer_to_chinese(integer, table)
      jiao_fen = fraction_to_chinese(fraction, table, integer_present: !integer_text.empty?)

      zero = table[:digits][0]
      body = +""
      body << integer_text << unit unless integer_text.empty?
      body << zero << unit if integer_text.empty? && jiao_fen.empty?
      body << jiao_fen
      body << "整" if suffix && jiao_fen.empty?

      negative = sign == "-" && !(integer_text.empty? && jiao_fen.empty?)
      "#{'負' if negative}#{body}"
    end

    def self.parse(input_num)
      text = input_num.to_s.unicode_normalize(:nfkc).strip
      match = NUMBER_PATTERN.match(text)
      raise InvalidInputError, "input must be a number" unless match

      fraction = match[3].to_s.sub(/0+\z/, "")
      raise InvalidInputError, "at most two decimal places are supported" if fraction.length > 2

      [match[1], match[2].sub(/\A0+/, ""), fraction.ljust(2, "0")]
    end
    private_class_method :parse

    def self.integer_to_chinese(integer, table)
      return "" if integer.empty?

      groups = integer.reverse.scan(/\d{1,4}/).map { |group| group.reverse.to_i }
      raise OutOfRangeError, "number is too large to convert" if groups.length > SECTION_UNITS.length

      converted = groups.each_with_index.map do |group, index|
        group.zero? ? nil : group_to_chinese(group, table) + SECTION_UNITS[index]
      end

      result = []
      pending_zero = false

      converted.reverse.each_with_index do |text, index|
        if text
          result << table[:digits][0] if pending_zero || (index.positive? && groups.reverse[index] < 1000)
          result << text
          pending_zero = false
        elsif result.any?
          pending_zero = true
        end
      end

      result.join
    end
    private_class_method :integer_to_chinese

    def self.fraction_to_chinese(fraction, table, integer_present:)
      jiao, fen = fraction.chars.map(&:to_i)
      text = +""
      text << table[:digits][jiao] << "角" if jiao.positive?
      if fen.positive?
        text << table[:digits][0] if jiao.zero? && integer_present
        text << table[:digits][fen] << "分"
      end
      text
    end
    private_class_method :fraction_to_chinese

    def self.group_to_chinese(group, table)
      result = []
      pending_zero = false

      group.digits.each_with_index.reverse_each do |digit, index|
        if digit.zero?
          pending_zero = true if result.any?
          next
        end

        result << table[:digits][0] if pending_zero
        result << table[:digits][digit] + table[:units][index]
        pending_zero = false
      end

      result.join
    end
    private_class_method :group_to_chinese
  end
end
