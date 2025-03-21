class CreateFailedNotifications < ActiveRecord::Migration[6.1]
  def change
    create_table :failed_notifications do |t|
      t.text :payload
      t.references :notification_template, null: true
      t.string :source_service
      t.text :error_message
      t.integer :retry_count
      t.datetime :last_failed_at

      t.timestamps
    end
  end
end
