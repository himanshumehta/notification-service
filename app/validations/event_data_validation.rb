class EventDataValidation < BaseValidation
  params do
    required(:event_type).filled(:string)
    required(:event_id).filled(:string)
    required(:source_service).filled(:string)
    required(:event_data).schema do
      required(:recipients).filled(:array).each(:string)
      optional(:redirection).filled(:string)
      required(:message).filled(:string)
      optional(:subtype_icon).filled(:string)
      optional(:entity_id).filled(:string)
      optional(:entity_name).filled(:string)
      optional(:entity_type).filled(:string)
    end
  end
end
