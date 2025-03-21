class ConnectedUsersTracker
  PREFIX = "notification_service".freeze

  class << self
    def add(connection_identifier, external_user_id)
      raise ArgumentError, "external_user_id cannot be nil" if external_user_id.nil?

      RedisService.with_redis do |redis|
        key = user_connections_key(external_user_id)
        redis.multi do
          redis.sadd(key, connection_identifier)
          redis.expire(key, 24.hours)
        end
      end
    rescue Redis::BaseError => e
      Rails.logger.error("Failed to add connection: #{e.message}")
      raise
    end

    def remove(connection_identifier, external_user_id)
      RedisService.with_redis do |redis|
        key = user_connections_key(external_user_id)
        redis.srem(key, connection_identifier)
      end
    rescue Redis::BaseError => e
      Rails.logger.error("Failed to remove connection: #{e.message}")
      raise
    end

    def user_has_active_connection?(external_user_id)
      RedisService.with_redis do |redis|
        key = user_connections_key(external_user_id)
        redis.exists?(key)
      end
    rescue Redis::BaseError => e
      Rails.logger.error("Failed to check active connection: #{e.message}")
      raise
    end

    def get_user_connection_ids(external_user_id)
      RedisService.with_redis do |redis|
        key = user_connections_key(external_user_id)
        redis.smembers(key)
      end
    rescue Redis::BaseError => e
      Rails.logger.error("Failed to get connection IDs: #{e.message}")
      raise
    end

    def get_all_user_connections
      RedisService.with_redis do |redis|
        keys = redis.keys("#{PREFIX}:user_connections:*")
        user_connections = {}

        keys.each do |key|
          external_user_id = key.split(":").last
          connection_ids = redis.smembers(key)
          user_connections[external_user_id] = connection_ids
        end

        user_connections
      end
    rescue Redis::BaseError => e
      Rails.logger.error("Failed to get all user connections: #{e.message}")
      raise
    end

    private

    def user_connections_key(external_user_id)
      "#{PREFIX}:user_connections:#{external_user_id}"
    end

    def generate_unique_connection_identifier(connection_identifier)
      "#{connection_identifier}:#{SecureRandom.uuid}"
    end
  end
end
