require "acceptance_helper"
resource "Notification Templates" do
  route "/v1/notification_templates", "Create Notification Template" do
    header "Content-Type", "application/json"
    post "Create Notification Template" do
      explanation "Create a new notification template."

      attribute :params, "", type: :object, required: true, annotation: <<~MARKDOWN
        + attributes (required, object)
        + name (required, string)
        + entity_type (required, string)
        + entity_subtype (required, string)#{' '}
        + message_template (required, string)
        + source (required, string)
      MARKDOWN

      let(:params) do
        { notification_template: attributes_for(:notification_template, subtype_icon_id: nil).stringify_keys }
      end

      context "201" do
        example "A. Success" do
          do_request

          # Return HTTP 201
          expect(status).to eq 201

          # Return the created notification template
          expect(response_body).to eq NotificationTemplateSerializer.new(NotificationTemplate.last).serialized_json
        end
      end

      context "422" do
        let(:params) do
          { notification_template: attributes_for(:notification_template, name: "",
                                                                          subtype_icon_id: nil).stringify_keys }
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
