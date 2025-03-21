class FailedNotificationParameters < ApplicationParameters
  attribute :payload, Types::Strict::String
  attribute :notification_template_id, Types::Strict::Integer.optional.default(nil)
  attribute :source_service, Types::Strict::String.optional.default("None", shared: true)
  attribute :error_message, Types::Strict::String.default("None", shared: true)
  attribute :retry_count, Types::Strict::Integer.optional.default(0)
  attribute :last_failed_at, Types::Strict::DateTime.optional.default(DateTime.now.freeze)
end
