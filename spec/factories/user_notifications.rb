FactoryBot.define do
  factory :user_notification do
    user
    notification
    external_user_id { FFaker::Number.rand(1_000_000_000..9_999_999_999) }
    source_service { FFaker::Lorem.word }
    is_read { FFaker::Boolean.random }
    pinned { FFaker::Boolean.random }
    is_broadcasted { false }
    sent_at { FFaker::Time.between(3.days.ago, Time.current) }
  end
end
