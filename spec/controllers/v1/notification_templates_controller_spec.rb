require "rails_helper"

RSpec.describe V1::NotificationTemplatesController do
  describe "POST #create" do
    let(:params) { { notification_template: attributes_for(:notification_template).stringify_keys } }

    context "when params are invalid" do
      let(:params) { { notification_template: attributes_for(:notification_template, name: "") } }

      it "returns HTTP status 422" do
        post :create, params: params
        expect(response).to have_http_status(:unprocessable_entity)
      end

      it "does not create a notification template" do
        expect { post :create, params: params }.not_to change(NotificationTemplate, :count)
      end

      it "returns the validation errors" do
        post :create, params: params
        expect(JSON.parse(response.body)["errors"]).to be_present
      end
    end
  end

  describe "PATCH #update" do
    let(:notification_template) { create(:notification_template) }
    let(:params) do
      { id: notification_template.id, notification_template: attributes_for(:notification_template).stringify_keys }
    end

    context "when params are valid" do
      it "returns HTTP status 200" do
        patch :update, params: params
        expect(response).to have_http_status(:ok)
      end

      it "updates the notification template" do
        patch :update, params: params
        expect(notification_template.reload.attributes.symbolize_keys).to include(
          params[:notification_template].symbolize_keys
        )
      end
    end

    context "when params are invalid" do
      let(:params) do
        { id: notification_template.id, notification_template: attributes_for(:notification_template, name: "") }
      end

      it "returns HTTP status 422" do
        patch :update, params: params
        expect(response).to have_http_status(:unprocessable_entity)
      end

      it "does not update the notification template" do
        expect { patch :update, params: params }.not_to(change { notification_template.reload.attributes })
      end

      it "returns the validation errors" do
        patch :update, params: params
        expect(JSON.parse(response.body)["errors"]).to be_present
      end
    end
  end
end
