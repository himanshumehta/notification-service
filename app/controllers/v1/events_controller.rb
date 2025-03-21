module V1
  class EventsController < ApplicationController
    AUTH_TOKEN = ENV.fetch("AUTH_TOKEN", nil)

    before_action :authenticate

    def create
      event_data = params[:event].permit!.to_h
      enqueue_event(event_data)
      head :created
    rescue StandardError => e
      Rails.logger.error("Error occurred while creating event: #{e.message}")
      render json: { error: e.message }, status: :unprocessable_entity
    end

    private

    def enqueue_event(event_data)
      EnqueueEventService.new.call(event_data)
    end

    def authenticate
      provided_token = request.headers["Authorization"]
      return if provided_token == "Bearer #{AUTH_TOKEN}"

      head :unauthorized
    end
  end
end
