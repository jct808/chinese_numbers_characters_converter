require 'simplecov'

SimpleCov.start do
  enable_coverage :branch
  add_filter '/test/'
  minimum_coverage line: 100, branch: 100
end

$LOAD_PATH.unshift File.expand_path('../lib', __dir__)
require 'chinese_number'

require 'minitest/autorun'
