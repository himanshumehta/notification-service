require "rails_helper"

RSpec.describe SubtypeIcon do
  describe "validations" do
    it { is_expected.to validate_presence_of(:subtype) }
  end

  describe "associations" do
    it { is_expected.to belong_to(:notification_template) }
  end
end
