require "connection_pool"

if Rails.env.test?
  require "fakeredis"
else
  require "redis"
end

module RedisService
  REDIS_POOL = ConnectionPool.new(size: ENV.fetch("REDIS_POOL_SIZE", 5).to_i, timeout: 5) do
    if Rails.env.test?
      Redis.new
    else
      Redis.new(url: ENV.fetch("REDIS_URL", "redis://localhost:6379"))
    end
  end

  def self.with_redis(&block)
    REDIS_POOL.with(&block)
  end
end
