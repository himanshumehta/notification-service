class SubtypeIconParameters < ApplicationParameters
  attribute :subtype, Types::Strict::String.optional.default("".freeze)
  attribute :icon_url, Types::Strict::String.optional.default(nil)
  attribute :description, Types::Strict::String.optional.default("".freeze)
  attribute :notification_template_id, Types::Strict::Integer

  def self.build(params)
    params = params.to_h.symbolize_keys
    if params[:notification_template_id].present?
      params[:notification_template_id] =
        params[:notification_template_id].to_i
    end

    new(params)
  end
end
