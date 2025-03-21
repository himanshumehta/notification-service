module V1
  class UserNotificationsController < ApplicationController
    def create
      result = CreateUserNotificationCommand.call(params: params)
      result.success { |user_notification| render json: user_notification, status: :created }
      result.failure { |errors| render json: { errors: errors.to_h }, status: :unprocessable_entity }
    end
  end
end
