class EventDataParameters < ApplicationParameters
  attribute :entity_name, Types::Strict::String
  attribute :entity_id, Types::Strict::String
  attribute :entity_type, Types::Strict::String
  attribute :entity_subtype, Types::Strict::String
  attribute :recipients, Types::Strict::Array.of(Types::Strict::String)
  attribute :redirection, Types::Strict::String
  attribute :actioned_by, Types::Strict::String
  attribute :template_data, Types::Hash
  attribute :source_service, Types::Strict::String
end
