require "rails_helper"

RSpec.describe UserNotification do
  describe "associations" do
    it { is_expected.to belong_to(:user) }
    it { is_expected.to belong_to(:notification) }
  end
end
