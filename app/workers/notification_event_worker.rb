require "shoryuken"

class NotificationEventWorker
  include Shoryuken::Worker

  shoryuken_options queue: ENV.fetch("SQS_CONSUMER_QUEUE", nil), auto_delete: true

  def perform(_sqs_msg, event)
    params = JSON.parse(event)
    process_event(params)
  end

  private

  def process_event(params)
    result = ProcessSqsEventService.process(params: params)
    log_event_status(params["event_id"], result)
  end

  def log_event_status(event_id, result)
    if result.success?
      log_success(event_id)
    else
      log_failure(event_id, result.failure)
    end
  end

  def log_success(event_id)
    # TODO: Add failed/success event_id to table
    puts "Event ID - #{event_id} processed successfully."
  end

  def log_failure(event_id, failure)
    # TODO: Improve failure error message handling
    error_message = failure.is_a?(Hash) ? failure[:error].to_s : failure.to_s
    puts "Event ID - #{event_id} Failed. Reason: #{error_message}"
  end
end
