class SubtypeIcon < ApplicationRecord
  belongs_to :notification_template

  validates :subtype, presence: true
end
