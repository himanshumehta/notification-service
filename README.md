# Notification Service

This is standalone WebSocket services can receive notifications, events from multiple micro services, and broadcast to the frontend UI.

This codebase runs two types of servers:
1. Shoryuken - Which consumes events from SQS and creates notifications
2. ActionCable Server - Which connects with frontend clients and sends/receives events in real-time


## System design
![System Design](documentation/systemdesign.png)
![System Design](documentation/dataflow.png)


### Prerequisites

- Ruby version: 3.3.x
- PostgreSQL

### Installation

1. Clone the repository:

2. Install dependencies:
```ruby
bundle install
```

3. Set up the database:
```make
bin/rails db:setup
```

4. Configure environment variables via:
```ruby
gem 'dotenv'
```

5. Start PostgreSQL container
```bash
docker run -d --name postgres -p 5432:5432 -v pgdata:/var/lib/postgresql/data -e POSTGRES_PASSWORD=postgres postgres:13
```

6. Start Redis container
```bash
docker run -d --name redis -p 6379:6379 -v redisdata:/data redis
```

7. Start LocalStack container
```bash
docker run -d --name localstack -p 4566:4566 -e SERVICES=sqs localstack/localstack
```

8. Start the shoryuken server:
```ruby
dotenv -f .env.test.local ./bin/rails && RAILS_ENV=test bundle exec shoryuken -R -C ./config/shoryuken.yml --pidfile '/tmp/shoryuken.pid' -q notification_events_queue -r ./app/workers/notification_event_worker.rb
```

9. Start the action cable server:
```ruby
RAILS_ENV=test bundle exec rails s -p 3000
```

## Usage
#### API Documentation - In documentation/api/index.apib
- API doc is in apib format, generated via rspec. There are many tools to view apib doc. One of options to view is API Blueprint Viewer plugin in VS code

[API Documentation](documentation/api/index.apib)

#### This is how documentation should look like

![API documentation Sample](documentation/apiDocumentationSample.png)


#### Websocket Documentation - In documentation/WebSocketEvents.md
[WebSocket Events Documentation](documentation/WebSocketEvents.md)


### Deployment
The Notification Service is designed to be deployed on Kubernetes, with separate pods for the Shoryuken App, and ActionCable WebSocket server.

### Contribution
- Ensure rubocop autocorrect is passing
- Ensure test cases are added
- Ensure API documentation is updated

### Contact
For any inquiries or support, please contact the Notification Service team
