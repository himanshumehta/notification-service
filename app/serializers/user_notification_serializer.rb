class UserNotificationSerializer
  include FastJsonapi::ObjectSerializer

  attributes :id, :is_read, :is_seen, :pinned, :created_at

  attribute :message do |user_notification|
    user_notification.notification.message
  end

  attribute :redirection_url do |user_notification|
    user_notification.notification.redirection_url
  end

  attribute :subtype_icon do |user_notification|
    user_notification.notification.subtype_icon
  end

  attribute :entity_id do |user_notification|
    user_notification.notification.entity_id
  end

  attribute :entity_name do |user_notification|
    user_notification.notification.entity_name
  end

  attribute :entity_type do |user_notification|
    user_notification.notification.entity_type
  end
end
