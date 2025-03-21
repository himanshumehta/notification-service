require "rails_helper"

RSpec.describe SubtypeIconValidation do
  subject { described_class.new }

  describe "#call" do
    let(:params) do
      {
        subtype: "subtype",
        icon_url: "https://example.com/icon.png",
        description: "Subtype icon description"
      }
    end

    context "when params are valid" do
      it "returns success result" do
        result = subject.call(params)
        expect(result).to be_success
        expect(result.to_h).to eq(params)
      end
    end

    context "when params are invalid" do
      before { params.delete(:subtype) }

      it "returns failure result with errors" do
        result = subject.call(params)
        expect(result).to be_failure
        expect(result.errors.to_h).to include(subtype: ["is missing"])
      end
    end
  end
end
