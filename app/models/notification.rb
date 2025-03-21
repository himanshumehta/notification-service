class Notification < ApplicationRecord
  has_many :user_notifications, dependent: :destroy

  validates :message, presence: true
  validates :redirection_url, presence: true
  validates :source_service, presence: true
  validates :subtype_icon, presence: true
  validates :event_id, presence: true
  validates :event_type, presence: true
end
