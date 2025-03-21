class PersistDataCommand < BaseCommand
  option :notification
  option :user_notifications
  option :event_data

  def call
    ActiveRecord::Base.transaction do
      persist_notification
      user_ids = find_existing_user_ids
      new_user_ids = create_new_users(user_ids)
      create_user_notifications(user_ids, new_user_ids)
    end
    Success()
  rescue StandardError => e
    Failure(event_data: event_data, error: e.message)
  end

  private

  def persist_notification
    notification.save!
  end

  def find_existing_user_ids
    user_keys = user_notifications.map { |un| [un.external_user_id.to_s, un.source_service.to_s] }
    User.where(
      "(external_user_id, source_service) IN (#{(['(?, ?)'] * user_keys.size).join(', ')})",
      *user_keys.flatten
    ).pluck(:external_user_id, :source_service, :id).to_h { |(ext_id, src, id)| [[ext_id, src], id] }
  end

  def create_new_users(existing_user_ids)
    new_user_data = user_notifications
                    .reject { |un| existing_user_ids.key?([un.external_user_id.to_s, un.source_service.to_s]) }
                    .map do |un|
                      {
                        external_user_id: un.external_user_id,
                        source_service: un.source_service
                      }
                    end

    User.import(
      new_user_data,
      validate: false,
      on_duplicate_key_ignore: true,
      returning: %i[id external_user_id source_service]
    ).results.to_h { |attrs| [[attrs[1], attrs[2]], attrs[0]] }
  end

  def create_user_notifications(existing_user_ids, new_user_ids)
    user_notifications.each do |un|
      un.notification_id = notification.id
      un.user_id = existing_user_ids[[un.external_user_id.to_s, un.source_service.to_s]] ||
                   new_user_ids[[un.external_user_id.to_s, un.source_service.to_s]]
    end
    UserNotification.import(user_notifications, validate: false)
  end
end
