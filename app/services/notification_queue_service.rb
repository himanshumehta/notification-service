class NotificationQueueService
  QUEUE_KEY = "notification_queue".freeze

  ENQUEUE_SCRIPT = <<-LUA.freeze
    redis.call('rpush', KEYS[1], ARGV[1])
  LUA

  DEQUEUE_SCRIPT = <<-LUA.freeze
    local queue_key = KEYS[1]
    local batch_size = tonumber(ARGV[1])
    local ids = redis.call('lrange', queue_key, 0, batch_size - 1)
    if #ids > 0 then
      redis.call('ltrim', queue_key, batch_size, -1)
    end
    return ids
  LUA

  def self.enqueue(user_notification_id)
    RedisService.with_redis do |redis|
      redis.eval(ENQUEUE_SCRIPT, keys: [QUEUE_KEY], argv: [user_notification_id])
    end
  end

  def self.dequeue_batch(batch_size)
    RedisService.with_redis do |redis|
      redis.eval(DEQUEUE_SCRIPT, keys: [QUEUE_KEY], argv: [batch_size])
    end
  end

  def self.queue_size
    RedisService.with_redis do |redis|
      redis.llen(QUEUE_KEY)
    end
  end
end
