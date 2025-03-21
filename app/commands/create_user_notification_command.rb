class CreateUserNotificationCommand < BaseCommand
  option :params, type: UserNotificationParameters

  def call
    user_notification = yield create_user_notification
    Success(user_notification)
  end

  private

  def create_user_notification
    user_notification = UserNotification.create(params.to_h)
    user_notification.persisted? ? Success(user_notification) : Failure(user_notification.errors)
  end
end
