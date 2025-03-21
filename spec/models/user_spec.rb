require "rails_helper"

RSpec.describe User do
  describe "validations" do
    it { is_expected.to validate_presence_of(:external_user_id) }
    it { is_expected.to validate_presence_of(:source_service) }
  end

  describe "associations" do
    it { is_expected.to have_many(:user_notifications) }
  end
end
