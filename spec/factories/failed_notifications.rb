FactoryBot.define do
  factory :failed_notification do
    payload { FFaker::Lorem.paragraph }
    source_service { FFaker::Lorem.word }
    error_message { FFaker::Lorem.sentence }
    retry_count { 0 }
    last_failed_at { Time.current }
  end
end
