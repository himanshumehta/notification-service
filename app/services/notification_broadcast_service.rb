class NotificationBroadcastService
  BATCH_SIZE = 1000
  POLL_INTERVAL = 0.5 # second

  include Singleton

  def initialize
    @started = false
  end

  def self.start
    instance.start
  end

  def self.started?
    instance.started?
  end

  def start
    return if @started

    @started = true
    Thread.new do
      loop do
        ActiveRecord::Base.connection_pool.with_connection do
          broadcast_notifications
        end
        sleep(POLL_INTERVAL)
      end
    end
  end

  def started?
    @started
  end

  def broadcast_notifications
    user_notification_ids = NotificationQueueService.dequeue_batch(BATCH_SIZE)
    return if user_notification_ids.empty?

    user_notifications = UserNotification.where(id: user_notification_ids)
                                         .order(created_at: :desc)

    # Group user notifications by user
    user_notifications_by_user = user_notifications.group_by(&:user)

    user_notifications_by_user.each do |user, notifications|
      # Skip broadcasting for users who don't have an active connection
      next unless ConnectedUsersTracker.user_has_active_connection?(user.external_user_id)

      serialized_data = UserNotificationSerializer.new(notifications).serializable_hash[:data]
                                                  .group_by { |un| un[:attributes][:created_at]&.to_date&.to_time&.to_i }
                                                  .map do |key, value|
        { key: key.to_s, value: value.map do |un|
                                  un[:attributes]
                                end }
      end

      NotificationChannel.broadcast_to(user, {
                                         type: "newNotifications",
                                         data: serialized_data
                                       })

      UserNotification.where(id: notifications.map(&:id)).update_all(is_broadcasted: true)
    end
  end
end
