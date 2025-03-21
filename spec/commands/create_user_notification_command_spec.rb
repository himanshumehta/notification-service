require "rails_helper"

RSpec.describe CreateUserNotificationCommand do
  describe "#call" do
    let(:user) { create(:user) }
    let(:notification) { create(:notification) }
    let(:params) do
      UserNotificationParameters.new(attributes_for(:user_notification, user_id: user.id,
                                                                        notification_id: notification.id))
    end

    context "when params are valid" do
      it "creates a new user notification" do
        expect { described_class.call(params: params) }.to change(UserNotification, :count).by(1)
      end

      it "returns a success result" do
        result = described_class.call(params: params)
        expect(result).to be_success
      end
    end
  end
end
