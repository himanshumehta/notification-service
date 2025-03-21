require "rails_helper"

RSpec.describe V1::SubtypeIconsController do
  describe "POST #create" do
    let(:notification_template) { create(:notification_template) }
    let(:params) { { subtype_icon: attributes_for(:subtype_icon, notification_template_id: notification_template.id) } }

    context "when params are valid" do
      it "returns HTTP status 201" do
        post :create, params: params

        expect(response).to have_http_status(:created)
      end

      it "creates a new subtype icon" do
        expect { post :create, params: params }.to change(SubtypeIcon, :count).by(1)
      end
    end

    context "when params are invalid" do
      let(:params) { { subtype_icon: attributes_for(:subtype_icon, notification_template_id: nil) } }

      it "returns HTTP status 422" do
        post :create, params: params

        expect(response).to have_http_status(:unprocessable_entity)
      end

      it "does not create a subtype icon" do
        expect { post :create, params: params }.not_to change(SubtypeIcon, :count)
      end
    end
  end

  describe "PATCH #update" do
    let(:subtype_icon) { create(:subtype_icon) }
    let(:params) { { id: subtype_icon.id, subtype_icon: attributes_for(:subtype_icon) } }

    context "when params are valid" do
      it "returns HTTP status 200" do
        patch :update, params: params
        expect(response).to have_http_status(:ok)
      end

      it "updates the subtype icon" do
        patch :update, params: params
        expect(subtype_icon.reload.attributes).to include(params[:subtype_icon].stringify_keys)
      end
    end

    context "when params are invalid" do
      let(:params) { { id: subtype_icon.id, subtype_icon: attributes_for(:subtype_icon, subtype: "") } }

      it "returns HTTP status 422" do
        patch :update, params: params
        expect(response).to have_http_status(:unprocessable_entity)
      end

      it "does not update the subtype icon" do
        patch :update, params: params
        expect(subtype_icon.reload.attributes).not_to include(params[:subtype_icon].stringify_keys)
      end
    end
  end
end
