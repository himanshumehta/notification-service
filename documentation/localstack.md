## Install LocalStack using Docker:
```bash
docker run -d --name localstack -p 4566:4566 -e SERVICES=sqs localstack/localstack
```

### Create an SQS queue for testing
```ruby
require 'aws-sdk-sqs'

sqs = Aws::SQS::Client.new

queue_name = 'test_queue'
response = sqs.create_queue(queue_name: queue_name)
queue_url = response.queue_url

puts "Created SQS queue: #{queue_url}"
```

### Create an SQS events for testing
Refer to notification_service/scripts
