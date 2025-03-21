class RemoveFieldsFromNotifications < ActiveRecord::Migration[7.1]
  def change
    remove_column :notifications, :entity_id, :string
    remove_column :notifications, :entity_name, :string
    remove_column :notifications, :actioned_by, :string
    remove_column :notifications, :notification_template_id, :bigint
  end
end
