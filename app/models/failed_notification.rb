class FailedNotification < ApplicationRecord
  validates :payload, presence: true
  validates :source_service, presence: true
  validates :error_message, presence: true
  validates :last_failed_at, presence: true
end
