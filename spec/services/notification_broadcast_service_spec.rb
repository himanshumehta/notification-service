require "rails_helper"

RSpec.describe NotificationBroadcastService do
  describe "#broadcast_notifications" do
    let(:user) { double("User", external_user_id: "user_id") }
    let(:notification_template) { double("NotificationTemplate") }
    let(:notification) { double("Notification", notification_template: notification_template) }
    let(:user_notification1) do
      double("UserNotification", id: 1, user: user, notification: notification, created_at: Time.now)
    end
    let(:user_notification_ids) { [1] }
    let(:serialized_notifications) do
      {
        data: [
          {
            id: 1,
            attributes: {
              created_at: Time.now,
              message: "Your approval is requested for \"{entity_name}\".",
              redirection_url: "http://example.com",
              actioned_by: "Himanshu",
              entity_id: nil,
              entity_name: nil,
              entity_type: "approval",
              entity_subtype: "approval_requested",
              subtype_icon: "https://example.com/icons/approval.png"
            }
          }
        ]
      }
    end
    let(:service_instance) { described_class.instance }

    before do
      allow(NotificationQueueService).to receive(:dequeue_batch).and_return(user_notification_ids)

      user_notification_relation = instance_double(ActiveRecord::Relation)
      allow(UserNotification).to receive(:where).with(id: user_notification_ids).and_return(user_notification_relation)
      allow(user_notification_relation).to receive(:order).with(created_at: :desc).and_return([user_notification1])

      allow(UserNotificationSerializer).to receive(:new).with([user_notification1]).and_return(double(
                                                                                                 "UserNotificationSerializer", serializable_hash: serialized_notifications
                                                                                               ))

      allow(ConnectedUsersTracker).to receive(:user_has_active_connection?).and_return(true)
      allow(NotificationChannel).to receive(:broadcast_to)
      allow(user_notification_relation).to receive(:update_all).and_return(true)
    end

    xit "retrieves user notifications from the queue, groups them by user, and broadcasts to each user" do
      expect(NotificationQueueService).to receive(:dequeue_batch).with(NotificationBroadcastService::BATCH_SIZE)
      expect(UserNotificationSerializer).to receive(:new).with([user_notification1]).and_return(double(
                                                                                                  "UserNotificationSerializer", serializable_hash: serialized_notifications
                                                                                                ))
      expect(ConnectedUsersTracker).to receive(:user_has_active_connection?).with("user_id")
      expect(NotificationChannel).to receive(:broadcast_to).with(user, {
                                                                   type: "newNotifications",
                                                                   data: serialized_notifications[:data].flat_map do |un|
                                                                           un[:attributes]
                                                                         end
                                                                 })
      # expect(UserNotification).to receive(:where).with(id: [1]).and_return(user_notification_relation)
      service_instance.broadcast_notifications
    end
  end
end
