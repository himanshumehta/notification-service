require "rails_helper"

RSpec.describe UserValidation do
  subject { described_class.new }

  describe "#call" do
    let(:params) do
      {
        external_user_id: "user123",
        source_service: "service"
      }
    end

    context "when params are valid" do
      it "returns success result" do
        result = subject.call(params)
        expect(result).to be_success
      end
    end

    context "when params are invalid" do
      before { params.delete(:external_user_id) }

      it "returns failure result with errors" do
        result = subject.call(params)
        expect(result).to be_failure
        expect(result.errors.to_h).to include(external_user_id: ["is missing"])
      end
    end
  end
end
