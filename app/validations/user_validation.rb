class UserValidation < BaseValidation
  params do
    required(:external_user_id).filled(:string)
    required(:source_service).filled(:string)
    optional(:last_seen_at).maybe(:date_time)
  end
end
