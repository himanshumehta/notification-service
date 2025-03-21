require "spec_helper"
require "shoulda/matchers"

ENV["RAILS_ENV"] ||= "test"
require File.expand_path("../config/environment", __dir__)
abort("The Rails environment is running in production mode!") if Rails.env.production?
require "rspec/rails"

Dir[Rails.root.join("spec", "support", "**", "*.rb")].each { |f| require f }

begin
  ActiveRecord::Migration.maintain_test_schema!
rescue ActiveRecord::PendingMigrationError => e
  puts e.to_s.strip
  exit 1
end

RSpec.configure do |config|
  config.use_transactional_fixtures = false
  config.infer_spec_type_from_file_location!
  config.filter_rails_from_backtrace!
  config.include FactoryBot::Syntax::Methods
  config.include(Shoulda::Matchers::ActiveModel, type: :model)
  config.include(Shoulda::Matchers::ActiveRecord, type: :model)
end

Shoulda::Matchers.configure do |config|
  config.integrate do |with|
    with.test_framework :rspec
    with.library :rails
  end
end

# Move to spec/support/hash_structure_matcher.rb
RSpec::Matchers.define :match_hash_structure do |expected|
  match do |actual|
    actual.stringify_keys == expected.stringify_keys
  end
end

# Move to spec/support/action_cable_matchers.rb
RSpec::Matchers.define :be_rejected do
  match do |channel_class|
    # Get the last transmission (assuming rejection is the latest action)
    last_transmission = channel_class.connection.transmissions.last

    # Check for the expected error message
    last_transmission &&
      last_transmission["type"] == "error" &&
      last_transmission["message"]["code"] == "ERR_INTERNAL_SERVER_ERROR"
  end

  failure_message do |channel_class|
    "expected channel #{channel_class} to be rejected"
  end
end

# Mock AWS
Aws.config.update(stub_responses: true)
