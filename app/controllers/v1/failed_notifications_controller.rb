module V1
  class FailedNotificationsController < ApplicationController
    def index
      failed_notifications = FailedNotification.order(created_at: :desc)
      render json: failed_notifications
    end
  end
end
