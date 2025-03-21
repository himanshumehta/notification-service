# spec/controllers/v1/events_controller_spec.rb
require "rails_helper"

RSpec.describe V1::EventsController do
  describe "POST #create" do
    let(:event_data) do
      {
        event:
        {
          event_type: "notification",
          event_id: "123456", # secure random ID
          source_service: "Origin Microservice_test", # send Origin Microservice
          event_data: {
            recipients: ["0e"], # Origin Microservice user ID as array
            redirection: FFaker::Internet.http_url, # Check with FE
            message: "This is text message",
            subtype_icon: "binary",
            entity_type: "BuildCard",
            entity_name: "CarApp"
          }
        }
      }
    end
    let(:auth_token) { "auth_token" }

    before do
      request.headers["Authorization"] = "Bearer #{auth_token}"
    end

    context "when event data is valid" do
      before do
        allow_any_instance_of(EnqueueEventService).to receive(:call).and_return(true)
      end

      it "enqueues the event and returns a created status" do
        post :create, params: { event: event_data }
        expect(response).to have_http_status(:created)
      end
    end

    context "when event data is invalid" do
      before do
        allow_any_instance_of(EnqueueEventService).to receive(:call).and_raise(StandardError, "Enqueue error")
      end

      it "logs an error and returns an unprocessable entity status" do
        expect(Rails.logger).to receive(:error).with("Error occurred while creating event: Enqueue error")
        post :create, params: { event: event_data }
        expect(response).to have_http_status(:unprocessable_entity)
      end
    end
  end
end
