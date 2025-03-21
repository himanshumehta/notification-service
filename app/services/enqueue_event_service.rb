class EnqueueEventService
  def call(event_data)
    message_group_id = generate_message_group_id(event_data)

    sqs_client.send_message(
      queue_url: sqs_queue_url,
      message_body: event_data.to_json,
      message_group_id: message_group_id,
      message_deduplication_id: message_group_id
    )
    Rails.logger.info("Event enqueued successfully: #{event_data}")
  rescue Aws::SQS::Errors::ServiceError => e
    Rails.logger.error("Failed to enqueue event: #{event_data}. Error: #{e.message}")
    raise
  end

  private

  def sqs_client
    @sqs_client ||= SQS_CLIENT
  end

  def sqs_queue_url
    @sqs_queue_url ||= ENV.fetch("SQS_QUEUE_URL") { raise "SQS_QUEUE_URL not set" }
  end

  def generate_message_group_id(event_data)
    event_data[:event_id] || SecureRandom.uuid
  end
end
