require "rails_helper"

RSpec.describe CreateFailedNotificationCommand do
  describe ".call" do
    subject(:command) { described_class.call(error: error, params: params) }

    let(:params) do
      {
        source_service: "some_service",
        payload: { name: "John" }.to_json
      }
    end

    context "when the error is a string" do
      let(:error) { "Something went wrong" }

      it "creates a failed notification" do
        expect { command }.to change(FailedNotification, :count).by(1)
      end

      it "returns a success result" do
        expect(command).to be_success
      end

      it "sets the error message on the failed notification" do
        expect(command.success.error_message).to eq("Something went wrong")
      end
    end

    context "when the error is a hash" do
      let(:error) { { name: ["can't be blank"] } }

      it "creates a failed notification" do
        expect { command }.to change(FailedNotification, :count).by(1)
      end

      it "returns a success result" do
        expect(command).to be_success
      end

      it "joins the error messages into a string" do
        expect(command.success.error_message).to eq("name: can't be blank")
      end
    end

    context "when the notification template is not found" do
      let(:params) { super().except(:notification_template_id) }
      let(:error) { "Something went wrong" }

      it "creates a failed notification" do
        expect { command }.to change(FailedNotification, :count).by(1)
      end
    end
  end
end
