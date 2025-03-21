class CreateSubtypeIconCommand < BaseCommand
  option :params, type: SubtypeIconParameters

  def call
    subtype_icon = yield create_subtype_icon
    Success(subtype_icon)
  end

  private

  def create_subtype_icon
    subtype_icon = SubtypeIcon.create(params.to_h)
    subtype_icon.persisted? ? Success(subtype_icon) : Failure(subtype_icon.errors)
  end
end
