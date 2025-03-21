require "rails_helper"

RSpec.describe ApplicationCable::Connection do
  let(:user) { create(:user) }
  let(:token) { JWT.encode({ user_id: user.external_user_id }, Rails.application.credentials.secret_key_base, "HS256") }
  let(:invalid_token) { JWT.encode({ user_id: "invalid_id" }, Rails.application.credentials.secret_key_base, "HS256") }

  describe "#connect" do
    context "with a valid token" do
      xit "successfully connects and sets the current_user" do
        connect "/cable", params: { token: token }
        expect(connection.current_user).to eq(user)
      end
    end

    context "with an invalid token" do
      it "rejects the unauthorized connection" do
        expect { connect "/cable", params: { token: invalid_token } }.to have_rejected_connection
      end
    end

    context "with a missing token" do
      it "rejects the unauthorized connection" do
        expect { connect "/cable" }.to have_rejected_connection
      end
    end
  end
end
