require "rails_helper"

RSpec.describe CreateNotificationTemplateCommand do
  describe ".call" do
    let(:valid_params) { attributes_for(:notification_template) }

    context "with valid parameters" do
      subject(:command) { described_class.call(params: valid_params) }

      it "creates a new notification template" do
        expect { command }.to change(NotificationTemplate, :count).by(1)
      end

      it "returns a success result" do
        expect(command).to be_a(Dry::Monads::Result::Success)
      end

      it "returns the created notification template" do
        result = command
        expect(result.value!).to be_a(NotificationTemplate)
      end
    end
  end
end
