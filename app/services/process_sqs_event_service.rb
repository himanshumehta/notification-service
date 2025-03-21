class ProcessSqsEventService
  include Dry::Monads[:result, :do]
  include Dry::Transaction

  class << self
    def process(params:)
      new.call(params: params)
    end
  end

  step :process_event

  def process_event(params:)
    result = CreateNotificationsService.call(params: params.deep_symbolize_keys)
    result.bind do |value|
      Success(value)
    end.or do |failure|
      create_failed_notification(error: failure[:error], params: params).bind do |_|
        Failure(failure)
      end
    end
  rescue StandardError => e
    create_failed_notification(error: e, params: params)
    Failure(error: e)
  end

  private

  def create_failed_notification(error:, params:)
    CreateFailedNotificationCommand.call(error: error, params: params)
  end
end
