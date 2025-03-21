FactoryBot.define do
  factory :sqs_event, class: Hash do
    event_type { "notification" }
    event_id { FFaker::Number.unique.rand(1000..9999) }
    source_service { "Origin Microservice" }
    priority { FFaker::Random.rand(1..5) }
    event_data do
      {
        entity_id: FFaker::Lorem.word,
        entity_name: FFaker::Lorem.word,
        entity_type: FFaker::Lorem.word,
        entity_subtype: FFaker::Lorem.word,
        recipients: Array.new(3) { FFaker::Number.rand(100..999) },
        redirection: FFaker::Internet.http_url,
        actioned_by: FFaker::Name.name,
        template_data: {
          id: FFaker::Number.rand(100..999),
          buildcard_name: FFaker::Lorem.word,
          buildcard_id: FFaker::Number.rand(100..999),
          dynamic_field1: FFaker::Lorem.word,
          dynamic_field2: FFaker::Lorem.word
        }
      }
    end
    timestamp { FFaker::Time.between(1.day.ago, Time.current).strftime("%Y-%m-%dT%H:%M:%SZ") }

    initialize_with { attributes }
  end
end
