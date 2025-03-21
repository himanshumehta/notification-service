class BuildNotificationCommand < BaseCommand
  option :event_data

  def call
    params = NotificationParameters.new(
      message: event_data[:event_data][:message],
      redirection_url: event_data[:event_data][:redirection],
      subtype_icon: event_data[:event_data][:subtype_icon],
      source_service: event_data[:source_service],
      event_id: event_data[:event_id],
      event_type: event_data[:event_type],
      entity_id: event_data[:event_data][:entity_id],
      entity_type: event_data[:event_data][:entity_type],
      entity_name: event_data[:event_data][:entity_name]
    )
    Success(notification: Notification.new(params.to_h), event_data: event_data)
  rescue StandardError => e
    Failure(event_data: event_data, error: e.message)
  end
end
