class FindNotificationTemplateCommand < BaseCommand
  option :event_data

  def call
    template = NotificationTemplate.find_by(id: event_data[:notification_template_id])
    if template
      Success(notification_template: template, event_data: event_data)
    else
      Failure(event_data: event_data,
              error: "Notification template not found for ID: #{event_data[:notification_template_id]}")
    end
  end
end
