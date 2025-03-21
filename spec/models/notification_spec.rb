require "rails_helper"

RSpec.describe Notification do
  describe "validations" do
    it { is_expected.to validate_presence_of(:message) }
    it { is_expected.to validate_presence_of(:redirection_url) }
    it { is_expected.to validate_presence_of(:source_service) }
    it { is_expected.to validate_presence_of(:subtype_icon) }
    it { is_expected.to validate_presence_of(:event_id) }
    it { is_expected.to validate_presence_of(:event_type) }
  end

  describe "associations" do
    it { is_expected.to have_many(:user_notifications).dependent(:destroy) }
  end
end
