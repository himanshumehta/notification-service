class NotificationTemplateParameters < ApplicationParameters
  attribute :name, Types::String.optional
  attribute :entity_type, Types::String.optional
  attribute :entity_subtype, Types::String.optional
  attribute :trigger, Types::String.optional
  attribute :subtype_icon_id, Types::Integer.optional.default(nil)
  attribute :message_template, Types::String.optional
  attribute :source_service, Types::String.optional
  attribute :created_by, Types::String.optional
  attribute :subject, Types::String.optional
  attribute :priority, Types::Integer.optional

  def self.build(params)
    params = params.to_h.symbolize_keys
    params[:priority] = params[:priority].to_i if params[:priority].present?
    new(params)
  end
end
