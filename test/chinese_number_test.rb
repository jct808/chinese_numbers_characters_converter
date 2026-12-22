require 'test_helper'

class ChineseNumberTest < Minitest::Test
  def test_that_it_has_a_version_number
    refute_nil ::ChineseNumber::VERSION
  end

  def test_convert_integer_to_financial_chinese
    assert_equal '貳佰壹拾參萬壹仟貳佰參拾壹元整',
                 ChineseNumber.convert(2_131_231)
  end

  def test_converts_zero
    assert_equal '零元整', ChineseNumber.convert(0)
  end

  def test_omits_redundant_zeroes_and_units
    assert_equal '壹仟元整', ChineseNumber.convert(1000)
    assert_equal '壹仟零壹元整', ChineseNumber.convert(1001)
    assert_equal '壹萬零壹元整', ChineseNumber.convert(10_001)
    assert_equal '壹億零壹元整', ChineseNumber.convert(100_000_001)
  end

  def test_accepts_integer_strings
    assert_equal '壹拾貳萬參仟肆佰伍拾陸元整',
                 ChineseNumber.convert('00123456')
  end

  def test_returns_nil_for_nil
    assert_nil ChineseNumber.convert(nil)
  end

  def test_rejects_non_numeric_input
    assert_raises(ArgumentError) do
      ChineseNumber.convert('abc')
    end
  end

  def test_converts_negative_numbers
    assert_equal '負壹佰元整', ChineseNumber.convert(-100)
    assert_equal '壹元整', ChineseNumber.convert('+1')
  end

  def test_accepts_full_width_digits
    assert_equal '壹拾貳元整', ChineseNumber.convert('１２')
    assert_equal '壹拾貳元伍角', ChineseNumber.convert('１２．５')
  end

  def test_converts_decimals_to_jiao_and_fen
    assert_equal '壹拾貳元伍角', ChineseNumber.convert('12.5')
    assert_equal '壹拾貳元伍角', ChineseNumber.convert('12.50')
    assert_equal '壹拾貳元參角肆分', ChineseNumber.convert(12.34)
    assert_equal '壹拾貳元零伍分', ChineseNumber.convert('12.05')
    assert_equal '伍角', ChineseNumber.convert('0.5')
    assert_equal '伍分', ChineseNumber.convert('0.05')
    assert_equal '負壹元伍角', ChineseNumber.convert('-1.5')
  end

  def test_negative_zero_has_no_sign
    assert_equal '零元整', ChineseNumber.convert('-0')
  end

  def test_zero_fraction_keeps_whole_suffix
    assert_equal '壹元整', ChineseNumber.convert(1.0)
    assert_equal '零元整', ChineseNumber.convert('0.00')
  end

  def test_rejects_more_than_two_decimal_places
    assert_raises(ArgumentError) { ChineseNumber.convert('1.005') }
  end

  def test_rejects_malformed_input
    ['', '.5', '1.', 'abc', '1e5', '1,000'].each do |bad|
      assert_raises(ArgumentError, bad.inspect) { ChineseNumber.convert(bad) }
    end
  end

  def test_lowercase_style
    assert_equal '二百一十三萬一千二百三十一元整',
                 ChineseNumber.convert(2_131_231, style: :lowercase)
    assert_equal '一萬零一元二角', ChineseNumber.convert('10001.2', style: :lowercase)
  end

  def test_unknown_style_raises
    assert_raises(ArgumentError) { ChineseNumber.convert(1, style: :nope) }
  end

  def test_custom_unit
    assert_equal '壹佰圓整', ChineseNumber.convert(100, unit: '圓')
    assert_equal '壹佰圓伍角', ChineseNumber.convert('100.5', unit: '圓')
  end

  def test_suffix_false_drops_whole_marker
    assert_equal '壹佰元', ChineseNumber.convert(100, suffix: false)
    assert_equal '壹佰元伍角', ChineseNumber.convert('100.5', suffix: false)
  end

  def test_zero_variants
    ['0', '000', '+0', '-0', '0.0', ' 0 '].each do |zero|
      assert_equal '零元整', ChineseNumber.convert(zero), zero.inspect
    end
  end

  def test_leading_zeros_and_surrounding_whitespace
    assert_equal '肆拾貳元整', ChineseNumber.convert('  0042  ')
    assert_equal '負肆拾貳元整', ChineseNumber.convert('-0042')
  end

  def test_zero_handling_inside_a_section
    assert_equal '壹仟零壹拾元整', ChineseNumber.convert(1010)
    assert_equal '壹萬零壹佰元整', ChineseNumber.convert(10_100)
    assert_equal '貳拾萬元整', ChineseNumber.convert(200_000)
  end

  def test_zero_handling_between_sections
    assert_equal '壹億元整', ChineseNumber.convert(100_000_000)
    assert_equal '壹億零壹萬元整', ChineseNumber.convert(100_010_000)
    assert_equal '壹億零壹仟元整', ChineseNumber.convert(100_001_000)
    assert_equal '壹億零壹拾萬元整', ChineseNumber.convert(100_100_000)
    assert_equal '壹仟萬壹仟元整', ChineseNumber.convert(10_001_000)
    assert_equal '壹兆零壹元整', ChineseNumber.convert(1_000_000_000_001)
  end

  def test_section_units
    assert_equal '壹萬元整', ChineseNumber.convert(10**4)
    assert_equal '壹億元整', ChineseNumber.convert(10**8)
    assert_equal '壹兆元整', ChineseNumber.convert(10**12)
    assert_equal '壹京元整', ChineseNumber.convert(10**16)
  end

  def test_largest_supported_number
    expected = '玖仟玖佰玖拾玖京玖仟玖佰玖拾玖兆玖仟玖佰玖拾玖億' \
               '玖仟玖佰玖拾玖萬玖仟玖佰玖拾玖元整'
    assert_equal expected, ChineseNumber.convert(10**20 - 1)
  end

  def test_rejects_numbers_beyond_the_supported_range
    error = assert_raises(ArgumentError) { ChineseNumber.convert(10**20) }
    assert_match(/too large/, error.message)
  end

  def test_accepts_floats_with_whole_or_two_place_values
    assert_equal '參元整', ChineseNumber.convert(3.0)
    assert_equal '參元伍角', ChineseNumber.convert(3.5)
  end

  def test_rejects_unsupported_numeric_notation
    assert_raises(ArgumentError) { ChineseNumber.convert(1e20) }
    assert_raises(ArgumentError) { ChineseNumber.convert('--1') }
    assert_raises(ArgumentError) { ChineseNumber.convert('1 2') }
  end

  def test_lowercase_style_with_sign_and_fraction
    assert_equal '負一百零五元零三分',
                 ChineseNumber.convert('-105.03', style: :lowercase)
    assert_equal '零元整', ChineseNumber.convert(0, style: :lowercase)
  end

  def test_options_combine
    assert_equal '壹仟圓', ChineseNumber.convert(1000, unit: '圓', suffix: false)
    assert_equal '零元', ChineseNumber.convert(0, suffix: false)
    assert_equal '壹拾', ChineseNumber.convert(10, unit: '', suffix: false)
  end

  def test_converter_helpers_stay_private
    refute_respond_to ChineseNumber::Converter, :parse
    refute_respond_to ChineseNumber::Converter, :group_to_chinese
  end

  def test_error_hierarchy_stays_compatible_with_argument_error
    assert_operator ChineseNumber::Error, :<, ArgumentError
    assert_operator ChineseNumber::InvalidInputError, :<, ChineseNumber::Error
    assert_operator ChineseNumber::OutOfRangeError, :<, ChineseNumber::Error
  end

  def test_invalid_input_raises_invalid_input_error
    ['abc', '1.005', ''].each do |bad|
      assert_raises(ChineseNumber::InvalidInputError, bad.inspect) { ChineseNumber.convert(bad) }
    end
    assert_raises(ChineseNumber::InvalidInputError) { ChineseNumber.convert(1, style: :nope) }
  end

  def test_too_large_raises_out_of_range_error
    assert_raises(ChineseNumber::OutOfRangeError) { ChineseNumber.convert(10**20) }
  end
end
