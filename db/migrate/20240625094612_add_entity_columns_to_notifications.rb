class AddEntityColumnsToNotifications < ActiveRecord::Migration[7.1]
  def change
    add_column :notifications, :entity_id, :string
    add_column :notifications, :entity_name, :string
    add_column :notifications, :entity_type, :string
  end
end
