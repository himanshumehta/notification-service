class SubtypeIconSerializer
  include FastJsonapi::ObjectSerializer

  attributes :id, :subtype, :icon_url, :description
  belongs_to :notification_template
end
