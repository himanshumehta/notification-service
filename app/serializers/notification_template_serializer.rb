class NotificationTemplateSerializer
  include FastJsonapi::ObjectSerializer

  attributes :id, :name, :entity_type, :entity_subtype,
             :trigger, :subtype_icon_id, :message_template, :source_service,
             :created_by, :subject, :priority
end
