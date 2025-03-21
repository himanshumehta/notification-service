class UpdateNotificationTemplateCommand < BaseCommand
  option :notification_template
  option :params, type: NotificationTemplateParameters

  def call
    notification_template = yield update_notification_template
    Success(notification_template)
  end

  private

  def update_notification_template
    updated_attributes = notification_template.attributes.merge(params.to_h.compact)
    notification_template.assign_attributes(updated_attributes)
    if notification_template.valid?
      notification_template.save
      Success(notification_template)
    else
      Failure(notification_template.errors)
    end
  end
end
