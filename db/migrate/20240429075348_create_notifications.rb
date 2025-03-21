class CreateNotifications < ActiveRecord::Migration[6.1]
  def change
    create_table :notifications do |t|
      t.text :message
      t.string :entity_id
      t.string :entity_name
      t.string :redirection_url
      t.references :notification_template, null: false, foreign_key: { on_delete: :cascade }
      t.string :actioned_by

      t.timestamps
    end
  end
end
