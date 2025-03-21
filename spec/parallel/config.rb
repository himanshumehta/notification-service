# Load DSL and set up parallel_tests
require "parallel_tests/test/runner"

Rails.application.configure do |config|
  config.parallel_tests = true
  config.parallel_tests.runners = [:rspec] # or any other test runner you want to use
end
