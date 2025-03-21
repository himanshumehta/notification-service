module V1
  class NotificationTemplatesController < ApplicationController
    def show
      notification_template = find_notification_template
      render json: serialize_notification_template(notification_template), status: :ok
    rescue ActiveRecord::RecordNotFound
      render json: { error: "NOTIFICATION_TEMPLATE_NOT_FOUND" }, status: :not_found
    end

    def create
      result = create_notification_template
      render_result(result, status: :created)
    rescue Dry::Struct::Error => e
      render json: { error: e.message }, status: :unprocessable_entity
    end

    def update
      notification_template = find_notification_template
      result = update_notification_template(notification_template)
      render_result(result)
    end

    private

    def find_notification_template
      NotificationTemplate.find(params[:id])
    end

    def serialize_notification_template(notification_template)
      NotificationTemplateSerializer.new(notification_template)
    end

    def create_notification_template
      parameters = build_notification_template_parameters
      CreateNotificationTemplateCommand.call(params: parameters)
    end

    def update_notification_template(notification_template)
      merged_params = notification_template.attributes.symbolize_keys.merge(permitted_params)
      parameters = build_notification_template_parameters(merged_params)
      UpdateNotificationTemplateCommand.call(
        notification_template: notification_template,
        params: parameters.to_h
      )
    end

    def build_notification_template_parameters(params = permitted_params)
      NotificationTemplateParameters.build(params)
    end

    def render_result(result, status: :ok)
      if result.success?
        render json: serialize_notification_template(result.success), status: status
      else
        render json: serialize_errors(result.failure.errors.to_a),
               status: :unprocessable_entity
      end
    end

    def serialize_errors(errors)
      ErrorSerializer.new(NotificationTemplate, errors)
    end

    def permitted_params
      params.require(:notification_template).permit(
        :name, :entity_type, :entity_subtype, :trigger,
        :subtype_icon_id, :message_template, :source_service,
        :created_by, :subject, :priority
      )
    end
  end
end
