require "rails_helper"

RSpec.describe NotificationTemplate do
  describe "validations" do
    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_presence_of(:message_template) }
    it { is_expected.to validate_presence_of(:source_service) }
  end
end
