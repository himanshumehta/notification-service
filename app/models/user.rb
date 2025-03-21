class User < ApplicationRecord
  has_many :user_notifications

  validates :external_user_id, presence: true, uniqueness: { scope: :source_service }
  validates :source_service, presence: true
end
