FactoryBot.define do
  factory :notification do
    message { "Notification message" }
    event_id { "event_123" }
    event_type { "event_type" }
    redirection_url { "https://example.com" }
    source_service { "service_name" }
    subtype_icon { "icon" }
  end
end
