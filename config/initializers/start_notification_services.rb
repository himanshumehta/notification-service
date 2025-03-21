require "notification_broadcast_service"
require "redis_service"

Rails.application.config.after_initialize do
  Rails.logger.info "ActionCable server initialization process started"
  Rails.logger.info "Program name: #{$PROGRAM_NAME}"
  Rails.logger.info "Arguments: #{ARGV.join(' ')}"

  if ARGV.include?("cable/config.ru")
    Rails.logger.info "Condition met: ActionCable server is running with cable/config.ru"
    NotificationBroadcastService.start
  else
    Rails.logger.info "Condition not met: Not running ActionCable with cable/config.ru"
  end
end
