class CreateNotificationTemplates < ActiveRecord::Migration[6.1]
  def change
    create_table :notification_templates do |t|
      t.string :name
			t.string :entity_type
      t.string :entity_subtype
      t.string :trigger
      t.references :subtype_icon, null: true
      t.text :message_template
      t.string :source_service
      t.string :created_by
      t.string :subject
      t.integer :priority

      t.timestamps
    end
  end
end
