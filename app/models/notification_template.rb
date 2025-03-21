class NotificationTemplate < ApplicationRecord
  validates :name, presence: true
  validates :message_template, presence: true
  validates :source_service, presence: true
end
