require "rails_helper"

RSpec.describe UpdateSubtypeIconCommand do
  describe "#call" do
    let(:notification_template) { create(:notification_template) }
    let(:subtype_icon) { create(:subtype_icon, notification_template: notification_template) }
    let(:params) do
      SubtypeIconParameters.new(attributes_for(:subtype_icon, notification_template_id: notification_template.id))
    end

    context "when params are valid" do
      it "updates the subtype icon" do
        expect { described_class.call(subtype_icon: subtype_icon, params: params) }
          .to(change { subtype_icon.reload.attributes })
      end

      it "returns a success result" do
        result = described_class.call(subtype_icon: subtype_icon, params: params)
        expect(result).to be_success
      end
    end
  end
end
