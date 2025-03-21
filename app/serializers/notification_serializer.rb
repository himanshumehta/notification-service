class NotificationSerializer
  include FastJsonapi::ObjectSerializer

  attributes :id, :entity_name, :entity_id, :message, :redirection_url, :actioned_by
end
