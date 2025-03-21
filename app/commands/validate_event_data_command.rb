class ValidateEventDataCommand < BaseCommand
  option :params

  def call
    validation = EventDataValidation.new.call(params.to_h)
    if validation.success?
      Success(event_data: params.to_h)
    else
      Failure(event_data: slice_params(params, validation), error: validation.errors.to_h)
    end
  end

  private

  def slice_params(params, validation)
    if validation.success?
      validation.to_h
    else
      params.to_h.slice(:event_type, :event_id, :source_service, :event_data)
    end
  end
end
