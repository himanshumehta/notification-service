FactoryBot.define do
  factory :notification_template do
    name { FFaker::Lorem.word }
    entity_type { FFaker::Lorem.word }
    entity_subtype { FFaker::Lorem.word }
    trigger { FFaker::Lorem.word }
    message_template { FFaker::Lorem.paragraph }
    source_service { FFaker::Lorem.word }
    created_by { FFaker::Name.name }
    subject { FFaker::Lorem.sentence }
    priority { FFaker::Random.rand(1..5) }
  end
end
