class UserNotificationParameters < ApplicationParameters
  attribute :user_id, Types::Strict::Integer
  attribute :notification_id, Types::Strict::Integer
  attribute :is_read, Types::Strict::Bool.default(false)
  attribute :pinned, Types::Strict::Bool.default(false)
end
