module V1
  class SubtypeIconsController < ApplicationController
    def show
      subtype_icon = find_subtype_icon
      render json: serialize_subtype_icon(subtype_icon), status: :ok
    rescue ActiveRecord::RecordNotFound
      render json: { error: "SUBTYPE_ICON_NOT_FOUND" }, status: :not_found
    end

    def create
      result = create_subtype_icon
      render_result(result, status: :created)
    rescue Dry::Struct::Error => e
      render json: { error: e.message }, status: :unprocessable_entity
    end

    def update
      subtype_icon = find_subtype_icon
      result = update_subtype_icon(subtype_icon)
      render_result(result)
    end

    private

    def find_subtype_icon
      SubtypeIcon.find(params[:id])
    end

    def serialize_subtype_icon(subtype_icon)
      SubtypeIconSerializer.new(subtype_icon)
    end

    def create_subtype_icon
      parameters = build_subtype_icon_parameters
      CreateSubtypeIconCommand.call(params: parameters)
    end

    def update_subtype_icon(subtype_icon)
      merged_params = subtype_icon.attributes.symbolize_keys.merge(permitted_params)
      parameters = build_subtype_icon_parameters(merged_params)
      UpdateSubtypeIconCommand.call(
        subtype_icon: subtype_icon,
        params: parameters.to_h
      )
    end

    def build_subtype_icon_parameters(params = permitted_params)
      SubtypeIconParameters.build(params)
    end

    def render_result(result, status: :ok)
      if result.success?
        render json: serialize_subtype_icon(result.value!), status: status
      else
        render json: serialize_errors(result.failure.errors.to_a),
               status: :unprocessable_entity
      end
    end

    def serialize_errors(errors)
      ErrorSerializer.new(SubtypeIcon, errors)
    end

    def permitted_params
      params.require(:subtype_icon).permit(
        :subtype, :icon_url, :description, :notification_template_id
      )
    end
  end
end
