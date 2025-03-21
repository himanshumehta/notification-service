class AddFieldsToNotifications < ActiveRecord::Migration[7.1]
  def change
    add_column :notifications, :source_service, :string
    add_column :notifications, :event_id, :string
    add_column :notifications, :event_type, :string
    add_column :notifications, :subtype_icon, :string, default: "default_icon"
  end
end
