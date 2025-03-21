require "dry/monads/do/all"

class BaseCommand
  extend Dry::Initializer
  include Dry::Monads[:result]

  def self.inherited(child)
    child.include Dry::Monads::Do.for(:call)
  end

  def self.call(**args)
    new(**args).call
  end
end
