class UserNotification < ApplicationRecord
  belongs_to :notification
  belongs_to :user

  scope :unread, -> { where(is_read: false) }
  scope :unseen, -> { where(is_seen: false) }
  scope :not_broadcasted, -> { where(is_broadcasted: false) }
end
