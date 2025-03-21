class UpdateSubtypeIconCommand < BaseCommand
  option :subtype_icon
  option :params, type: SubtypeIconParameters

  def call
    subtype_icon = yield update_subtype_icon
    Success(subtype_icon)
  end

  private

  def update_subtype_icon
    updated_attributes = subtype_icon.attributes.merge(params.to_h.compact)
    subtype_icon.assign_attributes(updated_attributes)
    if subtype_icon.valid?
      subtype_icon.save
      Success(subtype_icon)
    else
      Failure(subtype_icon.errors)
    end
  end
end
