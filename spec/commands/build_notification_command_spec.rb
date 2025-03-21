require "rails_helper"

RSpec.describe BuildNotificationCommand do
  describe "#call" do
    subject(:command) { described_class.call(event_data: event_data) }

    let(:event_data) do
      {
        event_data: {
          message: "Hello John!",
          redirection: "https://example.com",
          subtype_icon: "icon",
          entity_id: "entity_id",
          entity_type: "entity_type",
          entity_name: "entity_name"
        },
        source_service: "service",
        event_id: "event_id",
        event_type: "event_type"
      }
    end

    it "returns a success result" do
      expect(command).to be_success
    end

    it "builds a notification with the correct message" do
      expect(command.success[:notification].message).to eq("Hello John!")
    end

    it "sets the redirection URL" do
      expect(command.success[:notification].redirection_url).to eq("https://example.com")
    end

    it "sets the subtype icon" do
      expect(command.success[:notification].subtype_icon).to eq("icon")
    end

    it "sets the source service" do
      expect(command.success[:notification].source_service).to eq("service")
    end

    it "sets the event ID" do
      expect(command.success[:notification].event_id).to eq("event_id")
    end

    it "sets the event type" do
      expect(command.success[:notification].event_type).to eq("event_type")
    end

    context "when an error occurs" do
      before do
        allow(Notification).to receive(:new).and_raise(StandardError, "Something went wrong")
      end

      it "returns a failure result" do
        expect(command).to be_failure
      end

      it "includes the error message" do
        expect(command.failure[:error]).to eq("Something went wrong")
      end
    end
  end
end
