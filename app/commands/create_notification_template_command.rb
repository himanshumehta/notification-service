class CreateNotificationTemplateCommand < BaseCommand
  option :params, type: NotificationTemplateParameters

  def call
    notification_template = yield create_notification_template
    Success(notification_template)
  end

  private

  def create_notification_template
    notification_template = NotificationTemplate.create(params.to_h)
    notification_template.persisted? ? Success(notification_template) : Failure(notification_template.errors)
  end
end
