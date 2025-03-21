class CreateFailedNotificationCommand < BaseCommand
  option :error
  option :params

  def call
    failed_notification_params = build_failed_notification_params(error)
    failed_notification = yield create_failed_notification(failed_notification_params)
    Success(failed_notification)
  end

  private

  def build_failed_notification_params(error)
    error_message = if error.is_a?(Hash)
                      deep_stringify_error(error)
                    else
                      error.to_s
                    end
    FailedNotificationParameters.new(
      payload: params&.to_json,
      source_service: params&.fetch(:source_service, nil),
      error_message: error_message.to_s,
      retry_count: 0,
      last_failed_at: DateTime.current
    )
  end

  def create_failed_notification(params)
    failed_notification = FailedNotification.create(params.to_h)
    failed_notification.persisted? ? Success(failed_notification) : Failure(failed_notification.errors)
  end

  def deep_stringify_error(error)
    case error
    when Hash
      error.map { |key, value| "#{key}: #{deep_stringify_error(value)}" }.join("; ")
    when Array
      error.map { |item| deep_stringify_error(item) }.join(", ")
    else
      error.to_s
    end
  end
end
