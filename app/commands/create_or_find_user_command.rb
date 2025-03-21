class CreateOrFindUserCommand < BaseCommand
  option :params, type: UserParameters

  def call
    validation = UserValidation.new.call(params)
    return Failure(validation.errors) if validation.failure?

    user = yield create_user(validation.to_h)
    Success(user)
  end

  private

  def create_user(params)
    user = User.find_or_create_by(params.to_h)
    user.persisted? ? Success(user) : Failure(user.errors)
  end
end
