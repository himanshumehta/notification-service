class CreateUsers < ActiveRecord::Migration[6.1]
  def change
    create_table :users do |t|
      t.string :external_user_id
      t.string :source_service
      t.datetime :last_seen_at
      t.boolean :is_dnd, default: false

      t.timestamps
    end

    add_index :users, %i[external_user_id source_service], unique: true
  end
end
