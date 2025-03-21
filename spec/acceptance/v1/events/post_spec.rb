# spec/acceptance/v1/events/post_spec.rb
require "acceptance_helper"

resource "Events" do
  route "/v1/events", "Create Event" do
    header "Content-Type", "application/json"
    header "Authorization", "Bearer auth_token"

    post "Create Event" do
      explanation "Create a new event."

      attribute :params, "", type: :object, required: true, annotation: <<~MARKDOWN
        + attributes (required, object)
          + event_type (required, string)
          + event_id (required, string)
          + source_service (required, string)
          + event_data (required, object)
            + recipients (required, array[string])
            + redirection (required, string)
            + message (required, string)
            + subtype_icon (required, string)
            + entity_type (required, string)
            + entity_name (required, string)
      MARKDOWN

      let(:params) do
        {
          event:
          {
            event_type: "notification",
            event_id: "123456", # secure random ID
            source_service: "Origin Microservice_test", # send Origin Microservice
            event_data: {
              recipients: ["0"], # Origin Microservice user ID as array
              redirection: FFaker::Internet.http_url, # Check with FE
              message: "This is text message",
              subtype_icon: "binary",
              entity_type: "BuildCard",
              entity_name: "CarApp"
            }
          }
        }
      end

      context "201" do
        before do
          allow_any_instance_of(EnqueueEventService).to receive(:call).and_return(true)
        end

        example "A. Success" do
          do_request

          # Return HTTP 201
          expect(status).to eq 201
        end
      end

      context "422" do
        before do
          allow_any_instance_of(EnqueueEventService).to receive(:call).and_raise(StandardError, "Enqueue error")
        end

        example "B. Unprocessable Entity" do
          do_request

          # Return HTTP 422
          expect(status).to eq 422
        end
      end
    end
  end
end
