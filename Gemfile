source "https://rubygems.org"
git_source(:github) { |repo| "https://github.com/#{repo}.git" }

ruby "3.3.0"

gem "activerecord-import", "1.6.0"
gem "aws-sdk-rails", "3.12.0"
gem "aws-sdk-sqs", "1.72.0"
gem "bootsnap", "1.18.3", require: false
gem "dry-core", "1.0.1"
gem "dry-initializer", "3.1.1"
gem "dry-monads", "1.6.0"
gem "dry-struct", "1.6.0"
gem "dry-transaction", "0.16.0", git: "https://github.com/dry-rb/dry-transaction"
gem "dry-validation", "1.10.0"
gem "fast_jsonapi", "1.5"
gem "jwt", "~> 2.8", ">= 2.8.1"
gem "kaminari", "~> 1.2", ">= 1.2.2"
gem "lograge", "0.14.0"
gem "nokogiri", "~> 1.16", ">= 1.16.4"
gem "pg", "1.5.6"
gem "puma", "5.6.8"
gem "rails", "~> 7.1.3", ">= 7.1.3.2"
gem "redis", "~> 5.2"
gem "shoryuken", "~> 6.2", ">= 6.2.1"
gem "sprockets-rails", "~> 3.4", ">= 3.4.2"
gem "tzinfo-data", "~> 1.2024", ">= 1.2024.1"

group :development, :test do
  gem "dotenv", "3.1.1"
  gem "factory_bot_rails", "6.4.3"
  gem "ffaker", "2.23.0"
  gem "parallel_tests"
  gem "pry-byebug", "3.10.1"
  gem "rspec_api_documentation", "6.1.0"
  gem "rspec-rails", "6.1.2"
  gem "rubocop-rspec", require: false
end

group :development do
  gem "listen", "3.9.0"
  gem "spring", "4.2.1"
  gem "spring-commands-rspec", "1.0.4"
end

group :test do
  gem "database_cleaner", "2.0.2"
  gem "fakeredis"
  gem "shoulda-matchers", "5.3.0"
  gem "simplecov", require: false
end
