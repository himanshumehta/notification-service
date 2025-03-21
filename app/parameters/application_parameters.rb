require "dry-struct"
require "dry-types"

module Types
  include Dry.Types

  AnyType = Types::Strict::Any
end

class ApplicationParameters < Dry::Struct
  transform_keys(&:to_sym)

  class << self
    def attribute(name, type, options = {})
      super(name, type.is_a?(Dry::Types::Type) ? type : type.constructor(method(:build)) { options })
    end

    def build(parameters)
      parameters
    end
  end
end
