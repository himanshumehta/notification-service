class CreateUserNotifications < ActiveRecord::Migration[6.1]
  def change
    create_table :user_notifications do |t|
      t.references :user, null: false, foreign_key: { on_delete: :cascade }
      t.bigint :external_user_id
      t.string :source_service
      t.references :notification, null: false, foreign_key: { on_delete: :cascade }
      t.boolean :is_read, default: false
      t.boolean :is_seen, default: false
      t.boolean :pinned, default: false
      t.boolean :is_broadcasted, default: false
      t.datetime :sent_at
      t.datetime :deleted_at
      t.timestamps
    end

    add_index :user_notifications, %i[user_id notification_id], unique: true
  end
end
