require "rails_helper"

RSpec.describe CreateNotificationsService do
  describe ".call" do
    subject(:command) { described_class.call(params: event_data) }

    let(:event_data) do
      {
        event_type: "notification",
        event_id: "123456",
        source_service: "Origin Microservice",
        event_data: {
          recipients: %w[123 456],
          redirection: FFaker::Internet.http_url,
          message: "This is a text message",
          subtype_icon: "binary",
          entity_id: "entity_id",
          entity_type: "entity_type",
          entity_name: "entity_name"
        }
      }
    end

    context "when event data is valid" do
      it "creates a notification" do
        expect { command }.to change(Notification, :count).by(1)
      end

      it "creates user notifications for recipients" do
        expect { command }.to change(UserNotification, :count).by(event_data[:event_data][:recipients].size)
      end

      it "returns a success result" do
        expect(command).to be_success
      end
    end

    context "when event data is invalid" do
      before { event_data[:event_data][:recipients] = nil }

      it "does not create a notification" do
        expect { command }.not_to change(Notification, :count)
      end

      it "does not create user notifications" do
        expect { command }.not_to change(UserNotification, :count)
      end

      it "returns a failure result" do
        expect(command).to be_failure
      end

      it "returns an error message" do
        expect(command.failure[:error]).to include(event_data: include(recipients: ["must be filled"]))
      end
    end

    context "when an error occurs during data persistence" do
      before do
        allow(Notification).to receive(:new).and_raise(StandardError, "Database connection error")
      end

      it "does not create a notification" do
        expect { command }.not_to change(Notification, :count)
      end

      it "does not create user notifications" do
        expect { command }.not_to change(UserNotification, :count)
      end

      it "returns a failure result" do
        expect(command).to be_failure
      end

      it "returns an error message" do
        expect(command.failure[:error]).to eq("Database connection error")
      end
    end
  end
end
