# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[7.1].define(version: 2024_06_25_094612) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "failed_notifications", force: :cascade do |t|
    t.text "payload"
    t.bigint "notification_template_id"
    t.string "source_service"
    t.text "error_message"
    t.integer "retry_count"
    t.datetime "last_failed_at", precision: nil
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["notification_template_id"], name: "index_failed_notifications_on_notification_template_id"
  end

  create_table "notification_templates", force: :cascade do |t|
    t.string "name"
    t.string "entity_type"
    t.string "entity_subtype"
    t.string "trigger"
    t.bigint "subtype_icon_id"
    t.text "message_template"
    t.string "source_service"
    t.string "created_by"
    t.string "subject"
    t.integer "priority"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["subtype_icon_id"], name: "index_notification_templates_on_subtype_icon_id"
  end

  create_table "notifications", force: :cascade do |t|
    t.text "message"
    t.string "redirection_url"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "source_service"
    t.string "event_id"
    t.string "event_type"
    t.string "subtype_icon", default: "default_icon"
    t.string "entity_id"
    t.string "entity_name"
    t.string "entity_type"
  end

  create_table "subtype_icons", force: :cascade do |t|
    t.string "subtype"
    t.string "icon_url"
    t.string "description"
    t.bigint "notification_template_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["notification_template_id"], name: "index_subtype_icons_on_notification_template_id"
    t.index ["subtype"], name: "index_subtype_icons_on_subtype", unique: true
  end

  create_table "user_notifications", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "external_user_id"
    t.string "source_service"
    t.bigint "notification_id", null: false
    t.boolean "is_read", default: false
    t.boolean "is_seen", default: false
    t.boolean "pinned", default: false
    t.boolean "is_broadcasted", default: false
    t.datetime "sent_at", precision: nil
    t.datetime "deleted_at", precision: nil
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["notification_id"], name: "index_user_notifications_on_notification_id"
    t.index ["user_id", "notification_id"], name: "index_user_notifications_on_user_id_and_notification_id", unique: true
    t.index ["user_id"], name: "index_user_notifications_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "external_user_id"
    t.string "source_service"
    t.datetime "last_seen_at", precision: nil
    t.boolean "is_dnd", default: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["external_user_id", "source_service"], name: "index_users_on_external_user_id_and_source_service", unique: true
  end

  add_foreign_key "subtype_icons", "notification_templates", on_delete: :cascade
  add_foreign_key "user_notifications", "notifications", on_delete: :cascade
  add_foreign_key "user_notifications", "users", on_delete: :cascade
end
