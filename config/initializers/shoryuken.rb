# Aws.config.update(
#   endpoint: ENV.fetch("SQS_ENDPOINT", nil),
#   access_key_id: ENV.fetch("SQS_AWS_ACCESS_KEY_ID", nil),
#   secret_access_key: ENV.fetch("SQS_AWS_SECRET_ACCESS_KEY", nil),
#   region: ENV.fetch("SQS_AWS_REGION", nil)
# )

# sqs_endpoint = "http://localhost:4566"
# # sqs_endpoint = sqs_endpoint.strip.tr('"', "").chop if ENV.fetch("DOCKER", nil)

# sqs_client = Aws::SQS::Client.new(endpoint: sqs_endpoint)
# Shoryuken.sqs_client = sqs_client

# Shoryuken.sqs_client_receive_message_opts[:attribute_names] = ["All"]
# Shoryuken.sqs_client_receive_message_opts[:message_attribute_names] = ["All"]
# Shoryuken.sqs_client_receive_message_opts[:wait_time_seconds] = 20
# Shoryuken.sqs_client_receive_message_opts[:max_number_of_messages] = 10

# Shoryuken.logger.level = Logger::ERROR
