class SubtypeIconValidation < BaseValidation
  params do
    required(:subtype).filled(:string)
    required(:icon_url).filled(:string)
    required(:description).filled(:string)
  end
end
