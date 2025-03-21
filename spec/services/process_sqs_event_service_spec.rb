# spec/services/process_sqs_event_service_spec.rb
require "rails_helper"

RSpec.describe ProcessSqsEventService do
  describe ".process" do
    subject(:service) { described_class.process(params: event_data) }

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
        expect { service }.to change(Notification, :count).by(1)
      end

      it "creates user notifications for recipients" do
        expect { service }.to change(UserNotification, :count).by(event_data[:event_data][:recipients].size)
      end

      it "returns a success result" do
        expect(service).to be_success
      end
    end

    context "when event data is invalid" do
      before { event_data[:event_data][:recipients] = nil }

      it "does not create a notification" do
        expect { service }.not_to change(Notification, :count)
      end

      it "does not create user notifications" do
        expect { service }.not_to change(UserNotification, :count)
      end

      it "returns a failure result" do
        expect(service).to be_failure
      end

      it "creates a failed notification" do
        expect { service }.to change(FailedNotification, :count).by(1)
      end
    end

    context "when an error occurs during data persistence" do
      before do
        allow(CreateNotificationsService).to receive(:call).and_raise(StandardError, "Database connection error")
      end

      it "does not create a notification" do
        expect { service }.not_to change(Notification, :count)
      end

      it "does not create user notifications" do
        expect { service }.not_to change(UserNotification, :count)
      end

      it "returns a failure result" do
        expect(service).to be_failure
      end

      it "creates a failed notification" do
        expect { service }.to change(FailedNotification, :count).by(1)
      end
    end
  end
end
