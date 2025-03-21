# db/seeds.rb

# Create SubtypeIcons
SubtypeIcon.find_or_create_by(subtype: "buildcard_created") do |icon|
  icon.icon_url = "https://example.com/icons/buildcard.png"
  icon.description = "Buildcard Created Icon"
end

SubtypeIcon.find_or_create_by(subtype: "task_assigned") do |icon|
  icon.icon_url = "https://example.com/icons/task.png"
  icon.description = "Task Assigned Icon"
end

SubtypeIcon.find_or_create_by(subtype: "comment_added") do |icon|
  icon.icon_url = "https://example.com/icons/comment.png"
  icon.description = "Comment Added Icon"
end

SubtypeIcon.find_or_create_by(subtype: "milestone_achieved") do |icon|
  icon.icon_url = "https://example.com/icons/milestone.png"
  icon.description = "Milestone Achieved Icon"
end

SubtypeIcon.find_or_create_by(subtype: "approval_requested") do |icon|
  icon.icon_url = "https://example.com/icons/approval.png"
  icon.description = "Approval Requested Icon"
end

# Create Users
user1 = User.create!(external_user_id: "0", source_service: "Origin Microservice", last_seen_at: DateTime.now)
user2 = User.create!(external_user_id: SecureRandom.uuid, source_service: "Origin Microservice",
                     last_seen_at: DateTime.now - 1.day)
user3 = User.create!(external_user_id: SecureRandom.uuid, source_service: "Origin Microservice",
                     last_seen_at: DateTime.now - 2.days)
user4 = User.create!(external_user_id: SecureRandom.uuid, source_service: "Origin Microservice",
                     last_seen_at: DateTime.now - 3.days)
user5 = User.create!(external_user_id: SecureRandom.uuid, source_service: "Origin Microservice",
                     last_seen_at: DateTime.now - 4.days)

# Create Notifications
notification1 = Notification.create(
  message: 'A new buildcard "Project A" has been created.',
  redirection_url: "/buildcards/1",
  source_service: "Origin Microservice",
  event_id: "123",
  event_type: "buildcard_created",
  subtype_icon: "buildcard_created"
)

notification2 = Notification.create(
  message: 'You have been assigned a new task "Review Code".',
  redirection_url: "/tasks/2",
  source_service: "Origin Microservice",
  event_id: "124",
  event_type: "task_assigned",
  subtype_icon: "task_assigned"
)

notification3 = Notification.create(
  message: 'A new comment has been added to "Project A".',
  redirection_url: "/comments/3",
  source_service: "Origin Microservice",
  event_id: "125",
  event_type: "comment_added",
  subtype_icon: "comment_added"
)

notification4 = Notification.create(
  message: 'Congratulations! The milestone "Phase 1 Complete" has been achieved.',
  redirection_url: "/milestones/4",
  source_service: "Origin Microservice",
  event_id: "126",
  event_type: "milestone_achieved",
  subtype_icon: "milestone_achieved"
)

notification5 = Notification.create(
  message: 'Your approval is requested for "Design Document".',
  redirection_url: "/approvals/5",
  source_service: "Origin Microservice",
  event_id: "127",
  event_type: "approval_requested",
  subtype_icon: "approval_requested"
)

# Create UserNotifications
UserNotification.create(user: user1,
                        external_user_id: "123",
                        source_service: "Origin Microservice",
                        notification: notification1,
                        is_read: false,
                        pinned: false,
                        sent_at: DateTime.now)
UserNotification.create(user: user2,
                        external_user_id: "456",
                        source_service: "Origin Microservice",
                        notification: notification2,
                        is_read: true,
                        pinned: true,
                        sent_at: DateTime.now - 1.hour)
UserNotification.create(user: user3,
                        external_user_id: "789",
                        source_service: "Origin Microservice",
                        notification: notification3,
                        is_read: false,
                        pinned: false,
                        sent_at: DateTime.now - 30.minutes)
UserNotification.create(user: user4,
                        external_user_id: "1011",
                        source_service: "Origin Microservice",
                        notification: notification4,
                        is_read: true,
                        pinned: false,
                        sent_at: DateTime.now - 2.hours)
UserNotification.create(user: user5,
                        external_user_id: "1213",
                        source_service: "Origin Microservice",
                        notification: notification5,
                        is_read: false,
                        pinned: true,
                        sent_at: DateTime.now - 15.minutes)

# Create FailedNotifications
FailedNotification.create(
  payload: '{"event_type":"notification","event_id":1234,"source":"Origin Microservice","priority":2,"event_data":{"type":"buildcard","subtype":"buildcard_created","recipients":[123,456,789],"redirection":"/buildcards/123","actioned_by":"Test User","template_data":{"id":123,"buildcard_name":"New Buildcard","buildcard_id":123,"dynamic_field1":"value1","dynamic_field2":"value2"}},"timestamp":"2023-06-10T10:30:00Z"}',
  source_service: "Origin Microservice",
  error_message: "Failed to send notification",
  retry_count: 1,
  last_failed_at: DateTime.now
)

FailedNotification.create(
  payload: '{"event_type":"notification","event_id":5678,"source":"Origin Microservice","priority":1,"event_data":{"type":"task","subtype":"task_assigned","recipients":[456,789],"redirection":"/tasks/456","actioned_by":"Manager","template_data":{"id":456,"task_name":"Fix Bugs","task_id":456,"dynamic_field1":"value3","dynamic_field2":"value4"}},"timestamp":"2023-06-11T14:45:00Z"}',
  source_service: "Origin Microservice",
  error_message: "Notification template not found",
  retry_count: 2,
  last_failed_at: DateTime.now - 1.day
)

FailedNotification.create(
  payload: '{"event_type":"notification","event_id":9012,"source":"Origin Microservice","priority":3,"event_data":{"type":"comment","subtype":"comment_added","recipients":[123,789],"redirection":"/comments/789","actioned_by":"User","template_data":{"id":789,"entity_name":"Task XYZ","comment_id":789,"dynamic_field1":"value5","dynamic_field2":"value6"}},"timestamp":"2023-06-12T09:15:00Z"}',
  source_service: "Origin Microservice",
  error_message: "Invalid recipient user IDs",
  retry_count: 3,
  last_failed_at: DateTime.now - 2.days
)

FailedNotification.create(
  payload: '{"event_type":"notification","event_id":3456,"source":"Origin Microservice","priority":2,"event_data":{"type":"milestone","subtype":"milestone_achieved","recipients":[123,456],"redirection":"/milestones/1011","actioned_by":"Project Manager","template_data":{"id":1011,"milestone_name":"Phase 2 Complete","milestone_id":1011,"dynamic_field1":"value7","dynamic_field2":"value8"}},"timestamp":"2023-06-13T16:30:00Z"}',
  source_service: "Origin Microservice",
  error_message: "Notification service unavailable",
  retry_count: 1,
  last_failed_at: DateTime.now - 3.days
)

FailedNotification.create(
  payload: '{"event_type":"notification","event_id":7890,"source":"Origin Microservice","priority":1,"event_data":{"type":"approval","subtype":"approval_requested","recipients":[456,1213],"redirection":"/approvals/1213","actioned_by":"Manager","template_data":{"id":1213,"entity_name":"Budget Proposal","approval_id":1213,"dynamic_field1":"value9","dynamic_field2":"value10"}},"timestamp":"2023-06-14T11:00:00Z"}',
  source_service: "Origin Microservice",
  error_message: "Insufficient permissions",
  retry_count: 2,
  last_failed_at: DateTime.now - 4.days
)
