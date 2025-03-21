require "acceptance_helper"

resource "Subtype Icons" do
  route "/v1/subtype_icons", "Create Subtype Icon" do
    header "Content-Type", "application/json"

    post "Create Subtype Icon" do
      explanation "Create a new subtype icon."

      attribute :params, "", type: :object, required: true, annotation: <<~MARKDOWN
        + attributes (required, object)
          + subtype (required, string)
          + icon_url (required, string)
          + description (optional, string)
          + notification_template_id (required, integer)
      MARKDOWN

      let(:notification_template) { create(:notification_template) }
      let(:params) do
        { subtype_icon: attributes_for(:subtype_icon,
                                       notification_template_id: notification_template.id).stringify_keys }
      end

      context "201" do
        example "A. Success" do
          do_request

          # Return HTTP 201
          expect(status).to eq 201

          # Return the created subtype icon
          expect(response_body).to eq SubtypeIconSerializer.new(SubtypeIcon.last).serialized_json
        end
      end

      context "422" do
        let(:params) do
          { subtype_icon: attributes_for(
            :subtype_icon,
            subtype: "",
            notification_template_id: notification_template.id
          )
            .stringify_keys }
        end

        example "B. Validation Errors" do
          do_request

          # Return HTTP 422
          expect(status).to eq 422

          # Return validation errors
          expect(response_body).to include("SUBTYPE_BLANK")
        end
      end
    end
  end
end
