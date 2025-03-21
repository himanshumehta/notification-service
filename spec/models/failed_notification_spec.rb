require "rails_helper"

RSpec.describe FailedNotification do
  describe "validations" do
    it { is_expected.to validate_presence_of(:payload) }
    it { is_expected.to validate_presence_of(:error_message) }
    it { is_expected.to validate_presence_of(:last_failed_at) }
  end
end
