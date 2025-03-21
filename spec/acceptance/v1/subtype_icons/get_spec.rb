require "acceptance_helper"

resource "Subtype Icons" do
  route "/v1/subtype_icons/:id", "Get Subtype Icon" do
    header "Content-Type", "application/json"

    get "Get Subtype Icon" do
      explanation "Retrieve a subtype icon by ID."

      let(:subtype_icon) { create(:subtype_icon) }
      let(:id) { subtype_icon.id }

      context "200" do
        example "A. Success" do
          do_request

          # Return HTTP 200
          expect(status).to eq 200

          # Return the expected subtype icon
          expect(response_body).to eq SubtypeIconSerializer.new(subtype_icon).serialized_json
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
            "error" => "SUBTYPE_ICON_NOT_FOUND"
          }
          expect(JSON.parse(response_body)).to eq(expected_error)
        end
      end
    end
  end
end
