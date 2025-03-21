require "rails_helper"

RSpec.describe EventDataValidation do
  subject { described_class.new }

  describe "#call" do
    let(:params) do
      {
        event_type: "notification",
        event_id: "event_id",
        source_service: "source",
        event_data: {
          recipients: %w[recipient1 recipient2],
          redirection: "https://example.com",
          message: "Hello"
        }
      }
    end

    context "when params are valid" do
      it "returns success result" do
        result = subject.call(params)
        expect(result).to be_success
      end
    end

    context "when params are invalid" do
      before { params[:event_data].delete(:recipients) }

      it "returns failure result with errors" do
        result = subject.call(params)
        expect(result).to be_failure
        expect(result.errors.to_h).to eq(event_data: { recipients: ["is missing"] })
      end
    end
  end
end
