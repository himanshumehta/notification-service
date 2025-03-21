FactoryBot.define do
  factory :subtype_icon do
    subtype { FFaker::Lorem.word }
    icon_url { FFaker::Internet.http_url }
    description { FFaker::Lorem.sentence }
    notification_template
  end
end
