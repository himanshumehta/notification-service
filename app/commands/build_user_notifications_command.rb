class BuildUserNotificationsCommand < BaseCommand
  option :event_data
  option :notification

  def call
    user_notifications = event_data[:event_data][:recipients].map do |recipient_id|
      UserNotification.new(
        notification_id: notification.id,
        external_user_id: recipient_id,
        source_service: event_data[:source_service]
      )
    end

    if user_notifications.empty?
      Failure(user_notifications: [], notification: notification, event_data: event_data)
    else
      Success(user_notifications: user_notifications, notification: notification,
              event_data: event_data)
    end
  rescue StandardError => e
    Failure(event_data: event_data, error: e.message)
  end
end
