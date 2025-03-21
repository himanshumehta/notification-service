class UpdateUserCommand < BaseCommand
  option :user
  option :params, type: UserParameters

  def call
    user = yield find_user
    user = yield update_user(user)
    Success(user)
  end

  private

  def find_user
    user ? Success(user) : Failure(:user_not_found)
  end

  def update_user(user)
    user.update(params.to_h) ? Success(user) : Failure(user.errors)
  end
end
