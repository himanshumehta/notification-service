class NotificationChannel < ApplicationCable::Channel
  rescue_from StandardError, with: :handle_exception

  ERROR_CODES = {
    invalid_request: "ERR_INVALID_REQUEST",
    internal_server_error: "ERR_INTERNAL_SERVER_ERROR"
  }.freeze

  def subscribed
    reject_unauthorized_connection and return if current_user.nil?

    stream_for current_user
    ConnectedUsersTracker.add(connection.connection_identifier, current_user&.external_user_id)
    log_info("User subscribed to NotificationChannel", user_id: current_user&.id)
    send_subscription_confirmation
  rescue ArgumentError => e
    log_error("Error adding user to connection tracker", error: e.message)
    reject_unauthorized_connection
  rescue StandardError => e
    handle_exception(e)
  end

  def unsubscribed
    ConnectedUsersTracker.remove(connection.connection_identifier, current_user.external_user_id)
    log_info("User unsubscribed from NotificationChannel", user_id: current_user.id)
    stop_all_streams
  end

  def receive(data)
    action = data["activity"]
    handle_action(action, data)
  rescue StandardError => e
    handle_exception(e)
  end

  private

  def handle_action(action, data)
    case action
    when "getAllNotifications"
      get_notifications(data["page"], data["perPage"], :all)
    when "getUnreadNotifications"
      get_notifications(data["page"], data["perPage"], :unread)
    when "markAsSeen"
      mark_as_seen(data["notificationIds"])
    when "markAsRead"
      mark_as_read(data["notificationIds"])
    when "markAllAsRead"
      mark_all_as_read
    when "UpdateDnd"
      update_dnd_mode(data["dnd"])
    else
      send_error_response(ERROR_CODES[:invalid_request], "Invalid request payload")
    end
  end

  def current_user
    @current_user ||= User.find_by(external_user_id: decoded_token["user_id"]) if decoded_token
    raise ActionCable::Connection::Authorization::UnauthorizedError if @current_user.nil?

    @current_user
  rescue JWT::DecodeError
    reject_unauthorized_connection
    nil
  end

  def decoded_token
    @decoded_token ||= JWT.decode(params[:token], Rails.application.credentials.secret_key_base, true,
                                  algorithm: "HS256").first
    raise ActionCable::Connection::Authorization::UnauthorizedError if @decoded_token.nil?

    @decoded_token
  rescue JWT::DecodeError
    raise ActionCable::Connection::Authorization::UnauthorizedError
  end

  def send_subscription_confirmation
    unseen_count = current_user.user_notifications.unseen.count
    unread_count = current_user.user_notifications.unread.count
    transmit({
               type: "subscriptionConfirmation",
               unseenNotificationsCount: unseen_count,
               unreadNotificationCount: unread_count,
               dnd: current_user.is_dnd
             })
    log_info("Subscription confirmation sent", user_id: current_user.id, unseen_count: unseen_count,
                                               unread_count: unread_count)
  rescue StandardError => e
    handle_exception(e)
  end

  def get_notifications(page, per_page, scope)
    notifications = current_user.user_notifications
                                .send(scope)
                                .order(created_at: :desc)
                                .page(page)
                                .per(per_page)

    serialized_data = UserNotificationSerializer.new(notifications).serializable_hash[:data]
                                                .group_by { |un| un[:attributes][:created_at]&.to_date&.to_time&.to_i }
                                                .map do |key, value|
      { key: key.to_s, value: value.map do |un|
                                un[:attributes]
                              end }
    end

    unseen_count = current_user.user_notifications.unseen.count
    unread_count = current_user.user_notifications.unread.count

    transmit({
               type: "#{scope}Notifications",
               data: serialized_data,
               unseenNotificationsCount: unseen_count,
               unreadNotificationCount: unread_count,
               pagination: extract_pagination_data(notifications)
             })

    notifications.update_all(is_broadcasted: true)

    log_info("#{scope.to_s.capitalize} notifications sent",
             user_id: current_user.id, page: page, per_page: per_page, total_count: notifications.total_count)
  rescue StandardError => e
    handle_exception(e)
  end

  def extract_pagination_data(paginated_data)
    {
      currentPage: paginated_data.current_page,
      totalPages: paginated_data.total_pages,
      totalCount: paginated_data.total_count
    }
  end

  def mark_as_seen(notification_ids)
    current_user.user_notifications.where(id: notification_ids).update_all(is_seen: true)
    broadcast_updated_notifications_count
    log_info("Notifications marked as seen", user_id: current_user.id, notification_ids: notification_ids)
  rescue StandardError => e
    handle_exception(e)
  end

  def mark_as_read(notification_ids)
    current_user.user_notifications.where(id: notification_ids).update_all(is_read: true, is_seen: true)
    broadcast_updated_notifications_count
    log_info("Notifications marked as read", user_id: current_user.id, notification_ids: notification_ids)
  rescue StandardError => e
    handle_exception(e)
  end

  def mark_all_as_read
    current_user.user_notifications.unread.update_all(is_read: true, is_seen: true)
    broadcast_updated_notifications_count
    log_info("All notifications marked as read", user_id: current_user.id)
    NotificationChannel.broadcast_to(current_user,
                                     type: "markedAllAsRead")
  rescue StandardError => e
    handle_exception(e)
  end

  def update_dnd_mode(dnd_enabled)
    current_user.update(is_dnd: dnd_enabled)
    transmit({ type: "dndUpdated", dndEnabled: dnd_enabled })
    broadcast_dnd_updated
    log_info("DND mode updated", user_id: current_user.id, dnd_enabled: dnd_enabled)
  rescue StandardError => e
    handle_exception(e)
  end

  def broadcast_dnd_updated
    dnd_enabled = current_user.is_dnd
    NotificationChannel.broadcast_to(current_user, type: "dndUpdated", dnd: dnd_enabled)
  rescue StandardError => e
    handle_exception(e)
  end

  def broadcast_updated_notifications_count
    unseen_count = current_user.user_notifications.unseen.count
    unread_count = current_user.user_notifications.unread.count
    NotificationChannel.broadcast_to(current_user,
                                     type: "updatedNotificationsCount",
                                     unreadNotificationCount: unread_count,
                                     unseenNotificationsCount: unseen_count)

    log_info("Unread notifications count transmitted",
             user_id: current_user.id,
             unread_count: unread_count,
             unseen_count: unseen_count)
  rescue StandardError => e
    handle_exception(e)
  end

  def send_error_response(code, message)
    transmit({ type: "error", code: code, message: message })
    log_error("Error response sent: #{code} - #{message}", user_id: current_user&.id)
  end

  def log_info(message, **data)
    Rails.logger.info({
                        message: message,
                        source: "NotificationChannel",
                        **data
                      })
  end

  def log_error(message, **data)
    Rails.logger.error({
                         message: message,
                         source: "NotificationChannel",
                         **data
                       })
  end

  def handle_exception(exception)
    log_error("An error occurred: #{exception.class} - #{exception.message}", backtrace: exception.backtrace.join("\n"))
    send_error_response(ERROR_CODES[:internal_server_error], "An unexpected error occurred")
  end
end
