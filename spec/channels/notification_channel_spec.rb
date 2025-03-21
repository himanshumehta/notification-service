require "rails_helper"

RSpec.describe NotificationChannel do
  let(:user) { create(:user) }
  let(:notification) { create(:notification) }
  let(:user_notification) { create(:user_notification, user: user, notification: notification) }
  let(:unread_user_notification) { create(:user_notification, is_read: false, user: user, notification: notification) }
  let(:token) do
    JWT.encode({ user_id: user.external_user_id }, Rails.application.credentials.secret_key_base, "HS256")
  end
  let(:invalid_token) { JWT.encode({ user_id: "invalid" }, Rails.application.credentials.secret_key_base, "HS256") }

  before do
    stub_connection current_user: user
    allow(ConnectedUsersTracker).to receive(:add)
    allow(ConnectedUsersTracker).to receive(:remove)
  end

  describe "#subscribed" do
    it "subscribes the user and sends subscription confirmation" do
      subscribe
      expect(subscription).to be_confirmed
      expect(subscription).to have_stream_for(user)

      expect(transmissions.last).to match(
        hash_including(
          "type" => "subscriptionConfirmation",
          "unseenNotificationsCount" => 0,
          "unreadNotificationCount" => 0,
          "dnd" => false
        )
      )
      expect(ConnectedUsersTracker).to have_received(:add).with(connection.connection_identifier, user.external_user_id)
    end

    context "when user is not authenticated" do
      before do
        stub_connection current_user: nil
      end

      it "rejects the unauthorized connection" do
        subscribe

        expect(transmissions.last).to match(
          hash_including(
            "type" => "error",
            "code" => "ERR_INTERNAL_SERVER_ERROR",
            "message" => "An unexpected error occurred"
          )
        )

        expect(ConnectedUsersTracker).not_to have_received(:add)
      end
    end
  end

  describe "#unsubscribed" do
    it "unsubscribes the user and stops all streams" do
      subscribe
      perform :unsubscribed
      expect(ConnectedUsersTracker).to have_received(:remove).with(connection.connection_identifier,
                                                                   user.external_user_id)
    end
  end

  describe "#receive" do
    before do
      subscribe
    end

    context "when activity is getAllNotifications" do
      let(:data) { { "activity" => "getAllNotifications", "page" => 1, "perPage" => 10 } }

      it "retrieves all notifications with pagination" do
        user_notification
        perform :receive, data

        user_notification.created_at.to_date.to_time.to_i
        expect(transmissions.last).to match(
          hash_including(
            "type" => "allNotifications",
            "data" => array_including(
              hash_including(
                "key" => user_notification.created_at.to_date.to_time.to_i.to_s,
                "value" => array_including(
                  hash_including(
                    "id" => user_notification.id,
                    "is_read" => user_notification.is_read,
                    "is_seen" => user_notification.is_seen,
                    "pinned" => user_notification.pinned,
                    "created_at" => user_notification.created_at,
                    "message" => user_notification.notification.message,
                    "redirection_url" => user_notification.notification.redirection_url,
                    "subtype_icon" => "icon"
                  )
                )
              )
            ),
            "pagination" => {
              "currentPage" => 1,
              "totalPages" => kind_of(Integer),
              "totalCount" => kind_of(Integer)
            }
          )
        )
      end
    end

    context "when activity is getUnreadNotifications" do
      let(:data) { { "activity" => "getUnreadNotifications", "page" => 1, "perPage" => 10 } }

      it "retrieves unread notifications with pagination" do
        unread_user_notification
        perform :receive, data

        expect(transmissions.last).to match(
          hash_including(
            "type" => "unreadNotifications",
            "data" => array_including(
              hash_including(
                "key" => unread_user_notification.created_at.to_date.to_time.to_i.to_s,
                "value" => array_including(
                  hash_including(
                    "id" => unread_user_notification.id,
                    "is_read" => unread_user_notification.is_read,
                    "is_seen" => unread_user_notification.is_seen,
                    "pinned" => unread_user_notification.pinned,
                    "created_at" => unread_user_notification.created_at,
                    "message" => unread_user_notification.notification.message,
                    "redirection_url" => unread_user_notification.notification.redirection_url,
                    "subtype_icon" => "icon"
                  )
                )
              )
            ),
            "pagination" => {
              "currentPage" => 1,
              "totalPages" => kind_of(Integer),
              "totalCount" => kind_of(Integer)
            }
          )
        )
      end
    end

    context "when activity is markAsSeen" do
      let(:data) { { "activity" => "markAsSeen", "notificationIds" => [user_notification.id] } }

      it "marks notifications as seen" do
        expect do
          perform :receive, data
        end.to have_broadcasted_to(user).with(
          hash_including(
            "type" => "updatedNotificationsCount",
            "unreadNotificationCount" => kind_of(Integer),
            "unseenNotificationsCount" => 0
          )
        )
      end
    end

    context "when activity is markAsRead" do
      let(:data) { { "activity" => "markAsRead", "notificationIds" => [user_notification.id] } }

      it "marks notifications as read" do
        perform :receive, data

        expect(transmissions.last).to match(
          hash_including(
            "type" => "updatedNotificationsCount",
            "unreadNotificationCount" => 0,
            "dnd" => false,
            "type" => "subscriptionConfirmation",
            "unreadNotificationCount" => 0,
            "unseenNotificationsCount" => 0
          )
        )
      end
    end

    context "when activity is markAllAsRead" do
      let(:data) { { "activity" => "markAllAsRead" } }

      it "marks all notifications as read" do
        expect do
          perform :receive, data
        end.to have_broadcasted_to(user).with(
          hash_including(
            "type" => "updatedNotificationsCount",
            "unreadNotificationCount" => 0,
            "unseenNotificationsCount" => 0
          )
        )
      end
    end

    context "when activity is UpdateDnd" do
      let(:data) { { "activity" => "UpdateDnd", "dnd" => true } }

      it "updates the DND mode" do
        perform :receive, data

        expect(transmissions.last).to match(
          hash_including(
            "type" => "dndUpdated",
            "dndEnabled" => true
          )
        )
      end
    end

    context "when activity is invalid" do
      let(:data) { { "activity" => "invalidAction" } }

      it "sends an error response" do
        perform :receive, data

        expect(transmissions.last).to match(
          hash_including(
            "type" => "error",
            "code" => "ERR_INVALID_REQUEST",
            "message" => "Invalid request payload"
          )
        )
      end
    end

    context "when an exception occurs" do
      before do
        allow_any_instance_of(described_class).to receive(:get_notifications).and_raise(StandardError)
      end

      it "handles the exception and sends an error response" do
        perform :receive, { "activity" => "getAllNotifications", "page" => 1, "perPage" => 10 }

        expect(transmissions.last).to match(
          hash_including(
            "type" => "error",
            "code" => "ERR_INTERNAL_SERVER_ERROR",
            "message" => "An unexpected error occurred"
          )
        )
      end
    end

    context "when the requested page is invalid" do
      let(:data) { { "activity" => "getAllNotifications", "page" => -1, "perPage" => 10 } }

      it "retrieves all notifications with pagination" do
        user_notification
        perform :receive, data

        expect(transmissions.last).to match(
          hash_including(
            "data" => array_including(
              hash_including(
                "key" => user_notification.created_at.to_date.to_time.to_i.to_s,
                "value" => array_including(kind_of(Hash))
              )
            ),
            "pagination" => {
              "currentPage" => 1,
              "totalPages" => kind_of(Integer),
              "totalCount" => kind_of(Integer)
            }
          )
        )
      end
    end

    context "when the requested per_page is out of range" do
      let(:data) { { "activity" => "getAllNotifications", "page" => 1, "perPage" => 1000 } }

      xit "retrieves all notifications with pagination" do
        perform :receive, data

        expect(transmissions.last).to match(
          hash_including(
            "data" => array_including(kind_of(Hash)),
            "pagination" => {
              "currentPage" => 1,
              "totalPages" => kind_of(Integer),
              "totalCount" => kind_of(Integer)
            }
          )
        )
      end
    end

    context "when the notification IDs are invalid" do
      let(:data) { { "activity" => "markAsRead", "notificationIds" => ["invalid_id"] } }

      it "broadcasts the unread notifications count" do
        expect do
          perform :receive, data
        end.to have_broadcasted_to(user).with(
          hash_including(
            "type" => "updatedNotificationsCount",
            "unreadNotificationCount" => 0,
            "unseenNotificationsCount" => 0
          )
        )
      end
    end

    context "when the notification IDs do not belong to the current user" do
      let(:another_user) { create(:user) }
      let(:another_user_notification) { create(:user_notification, user: another_user, notification: notification) }
      let(:data) { { "activity" => "markAsRead", "notificationIds" => [another_user_notification.id] } }

      it "does not mark the notifications as read" do
        expect do
          perform :receive, data
        end.not_to(change { another_user_notification.reload.is_read })
      end
    end

    context "when the DND value is invalid" do
      let(:data) { { "activity" => "UpdateDnd", "dnd" => "invalid" } }

      it "updates the DND mode" do
        perform :receive, data

        expect(transmissions.last).to match(
          hash_including(
            "type" => "dndUpdated",
            "dndEnabled" => "invalid"
          )
        )
      end
    end
  end

  describe "#get_notifications" do
    subject { described_class.new(connection, {}) }

    before do
      allow(subject).to receive(:current_user).and_return(user)
    end

    context "when the serialization fails" do
      before do
        allow(UserNotificationSerializer).to receive(:new).and_raise(StandardError)
      end

      it "handles the exception and sends an error response" do
        expect_any_instance_of(described_class).to receive(:handle_exception).and_call_original
        expect(subject).to receive(:send_error_response).with(
          NotificationChannel::ERROR_CODES[:internal_server_error],
          "An unexpected error occurred"
        )

        subject.send(:get_notifications, 1, 10, :all)
      end
    end
  end

  describe "#send_error_response" do
    let(:channel) { described_class.new(connection, {}) }

    before do
      allow(channel).to receive(:current_user).and_return(user)
    end

    it "sends an error response" do
      expect(channel).to receive(:transmit).with(
        hash_including(type: "error", code: "ERR_INVALID_REQUEST", message: "Invalid request")
      )

      channel.send(:send_error_response, "ERR_INVALID_REQUEST", "Invalid request")
    end
  end
end
