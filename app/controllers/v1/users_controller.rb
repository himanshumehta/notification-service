module V1
  class UsersController < ApplicationController
    def index
      users = User.order(last_seen_at: :desc)
      render json: users
    end
  end
end
