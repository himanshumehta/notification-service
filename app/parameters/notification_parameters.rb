class NotificationParameters < ApplicationParameters
  attribute :message, Types::Strict::String
  attribute :redirection_url, Types::Strict::String
  attribute :source_service, Types::Strict::String
  attribute :event_id, Types::String
  attribute :event_type, Types::String
  attribute :subtype_icon, Types::Strict::String
  attribute :entity_id, Types::String
  attribute :entity_type, Types::String
  attribute :entity_name, Types::String
end
