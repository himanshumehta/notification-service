class UserParameters < ApplicationParameters
  attribute :external_user_id, Types::Strict::String
  attribute :source_service, Types::Strict::String
end
