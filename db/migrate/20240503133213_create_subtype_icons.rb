class CreateSubtypeIcons < ActiveRecord::Migration[6.1]
  def change
    create_table :subtype_icons do |t|
      t.string :subtype
      t.string :icon_url
      t.string :description
      t.references :notification_template, null: false, foreign_key: { on_delete: :cascade }

      t.timestamps
    end
    add_index :subtype_icons, :subtype, unique: true
  end
end
