require "acceptance_helper"

resource "Subtype Icons" do
  route "/v1/subtype_icons/:id", "Update Subtype Icon" do
    header "Content-Type", "application/json"

    patch "Update Subtype Icon" do
      explanation "Update a subtype icon."

      attribute :params, "", type: :object, required: true, annotation: <<~MARKDOWN
        + attributes (required, object)
          + subtype (optional, string)
          + icon_url (optional, string)
          + description (optional, string)
          + notification_template_id (optional, integer)
      MARKDOWN

      let(:subtype_icon) { create(:subtype_icon) }
      let(:id) { subtype_icon.id }
      let(:params) do
        { subtype_icon: { subtype: "updated_subtype", icon_url: "updated_url" } }
      end

      context "200" do
        example "A. Success" do
          do_request

          # Return HTTP 200
          expect(status).to eq 200

          # Return the updated subtype icon
          expect(response_body).to eq SubtypeIconSerializer.new(subtype_icon.reload).serialized_json
        end
      end

      context "422" do
        let(:params) do
          { subtype_icon: { subtype: "", icon_url: "updated_url" } }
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
