require "rails_helper"

RSpec.describe UpdateNotificationTemplateCommand do
  describe "#call" do
    let(:notification_template) { create(:notification_template) }
    let(:params) { NotificationTemplateParameters.new(attributes_for(:notification_template)) }

    context "when params are valid" do
      it "updates the notification template" do
        expect { described_class.call(notification_template: notification_template, params: params) }
          .to(change { notification_template.reload.attributes })
      end

      it "returns a success result" do
        result = described_class.call(notification_template: notification_template, params: params)
        expect(result).to be_success
      end
    end
  end
end
