require "rspec_api_documentation"
require "simplecov"
require "database_cleaner"

RSpec.configure do |config|
  # Other configuration options...

  config.before(:suite) do
    DatabaseCleaner.clean_with(:truncation)
  end

  config.before do
    DatabaseCleaner.strategy = :transaction
  end

  config.before(:each, :js) do
    DatabaseCleaner.strategy = :truncation
  end

  config.before do
    DatabaseCleaner.start
  end

  config.after do
    DatabaseCleaner.clean
  end

  DatabaseCleaner.allow_remote_database_url = true
end

SimpleCov.start do
  add_filter "/spec/" # Exclude test files from coverage
  add_group "Channels", "app/channels"
  add_group "Commands", "app/commands"
  add_group "Controllers", "app/controllers"
  add_group "Jobs", "app/jobs"
  add_group "Models", "app/models"
  add_group "Parameters", "app/parameters"
  add_group "Schemas", "app/schemas"
  add_group "Serializers", "app/serializers"
  add_group "Services", "app/services"
  add_group "Validations", "app/validations"
  add_group "Workers", "app/workers"
end
