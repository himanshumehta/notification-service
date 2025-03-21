require "acceptance_helper"
resource "Notification Templates" do
  route "/v1/notification_templates/:id", "Update Notification Template" do
    header "Content-Type", "application/json"
    patch "Update Notification Template" do
      explanation "Update a notification template."

      attribute :params, "", type: :object, required: true, annotation: <<~MARKDOWN
        + attributes (required, object)
        + name (optional, string)
        + entity_type (optional, string)#{' '}
        + entity_subtype (optional, string)
        + message_template (optional, string)
        + source (optional, string)
      MARKDOWN

      let(:notification_template) { create(:notification_template) }
      let(:id) { notification_template.id }
      let(:params) do
        { notification_template: { name: "Updated Name", entity_name: "CarApp", entity_id: "123",
                                   entity_type: "type", entity_subtype: "subtype", trigger: "trigger" } }
      end

      context "200" do
        example "A. Success" do
          do_request

          # Return HTTP 200
          expect(status).to eq 200

          # Return the updated notification template
          expect(response_body).to eq NotificationTemplateSerializer.new(notification_template.reload).serialized_json
        end
      end

      context "422" do
        let(:params) do
          {
            notification_template: {
              name: "",
              entity_type: "type",
              entity_subtype: "subtype",
              trigger: "trigger"
            }
          }
        end

        example "B. Validation Errors" do
          do_request

          # Return HTTP 422
          expect(status).to eq 422

          # Return validation errors
          expect(response_body).to include("NAME_BLANK")
        end
      end
    end
  end
end
