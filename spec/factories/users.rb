FactoryBot.define do
  factory :user do
    external_user_id { FFaker::Number.unique.rand(1_000_000_000..9_999_999_999).to_s }
    source_service { FFaker::Lorem.word }
    last_seen_at { FFaker::Time.between(7.days.ago, Time.current) }
  end
end
