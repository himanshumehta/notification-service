class CreateNotificationsService
  include Dry::Monads[:result]
  include Dry::Transaction

  class << self
    def call(params:)
      new.call(params: params)
    end
  end

  step :validate_event_data
  step :build_notification
  step :build_user_notifications
  step :persist_data

  def validate_event_data(params:)
    ValidateEventDataCommand.call(params: params)
  end

  def build_notification(event_data:)
    BuildNotificationCommand.call(event_data: event_data)
  end

  def build_user_notifications(event_data:, notification:)
    BuildUserNotificationsCommand.call(event_data: event_data, notification: notification)
  end

  def persist_data(notification:, user_notifications:, event_data:)
    result = PersistDataCommand.call(
      notification: notification,
      user_notifications: user_notifications,
      event_data: event_data
    )

    enqueue_user_notifications(user_notifications) if result.success?

    result
  end

  private

  def enqueue_user_notifications(user_notifications)
    user_notifications.each do |user_notification|
      external_user_id = user_notification.external_user_id
      if ConnectedUsersTracker.user_has_active_connection?(external_user_id)
        NotificationQueueService.enqueue(user_notification.id)
      end
    end
  end
end
