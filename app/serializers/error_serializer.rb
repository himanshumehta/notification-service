class ErrorSerializer
  extend Dry::Initializer

  param :model, reader: :private
  param :attributes, reader: :private

  def to_json(_options)
    JSON.generate(errors: errors)
  end

  private

  def errors
    attributes.map do |error|
      {
        code: "#{error.attribute}_#{error.type}".upcase,
        details: I18n.t("details", scope: scope(error), error: error.type),
        source: { pointer: "/data/attributes/#{error.attribute}" }
      }
    end
  end

  def scope(error)
    "errors.models.#{model.name.underscore}.attributes.#{error.attribute}.#{error.type}"
  end
end
