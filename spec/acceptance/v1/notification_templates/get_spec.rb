require "acceptance_helper"

resource "Notification Templates" do
  route "/v1/notification_templates/:id", "Get Notification Template" do
    header "Content-Type", "application/json"

    get "Get Notification Template" do
      explanation "Retrieve a notification template by ID."

      let(:notification_template) { create(:notification_template) }
      let(:id) { notification_template.id }

      context "200" do
        example "A. Success" do
          do_request

          # Return HTTP 200
          expect(status).to eq 200

          # Return the expected notification template
          expect(response_body).to eq NotificationTemplateSerializer.new(notification_template).serialized_json
        end
      end

      context "404" do
        let(:id) { "invalid_id" }

        example "B. Not Found" do
          do_request

          # Return HTTP 404
          expect(status).to eq 404

          # Return a not found error
          expected_error = {
            "error" => "NOTIFICATION_TEMPLATE_NOT_FOUND"
          }
          expect(JSON.parse(response_body)).to eq(expected_error)
        end
      end
    end
  end
end
