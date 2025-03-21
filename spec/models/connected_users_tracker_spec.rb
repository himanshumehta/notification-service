require "rails_helper"

RSpec.describe ConnectedUsersTracker do
  let(:external_user_id) { "user_123" }
  let(:connection_identifier) { "connection_abc" }

  before do
    RedisService.with_redis(&:flushdb)
  end

  describe ".add" do
    it "adds a connection identifier for a user" do
      expect do
        described_class.add(connection_identifier, external_user_id)
      end.to change { described_class.get_user_connection_ids(external_user_id).count }.by(1)
    end

    it "sets an expiration time for the user's connections" do
      described_class.add(connection_identifier, external_user_id)
      RedisService.with_redis do |redis|
        key = described_class.send(:user_connections_key, external_user_id)
        expect(redis.ttl(key)).to be_within(2).of(24.hours)
      end
    end

    it "raises an ArgumentError when external_user_id is nil" do
      expect do
        described_class.add(connection_identifier, nil)
      end.to raise_error(ArgumentError, "external_user_id cannot be nil")
    end
  end

  describe ".remove" do
    it "removes a connection identifier for a user" do
      described_class.add(connection_identifier, external_user_id)
      expect do
        described_class.remove(connection_identifier, external_user_id)
      end.to change { described_class.get_user_connection_ids(external_user_id).count }.by(-1)
    end
  end

  describe ".user_has_active_connection?" do
    it "returns true when the user has an active connection" do
      described_class.add(connection_identifier, external_user_id)
      expect(described_class.user_has_active_connection?(external_user_id)).to be true
    end

    it "returns false when the user has no active connections" do
      expect(described_class.user_has_active_connection?(external_user_id)).to be false
    end
  end

  describe ".get_user_connection_ids" do
    it "returns the connection identifiers for a user" do
      described_class.add(connection_identifier, external_user_id)
      expect(described_class.get_user_connection_ids(external_user_id)).to eq([connection_identifier])
    end
  end

  describe "thread safety" do
    it "ensures thread-safe operations" do
      connection_ids = Array.new(10) { |i| "connection_#{i}" }

      threads = connection_ids.map do |connection_id|
        Thread.new do
          described_class.add(connection_id, external_user_id)
        end
      end

      threads.each(&:join)

      expect(described_class.get_user_connection_ids(external_user_id)).to match_array(connection_ids)
    end

    it "performs efficiently with a large number of connections" do
      connection_ids = Array.new(1000) { |i| "connection_#{i}" }

      start_time = Time.now
      RedisService.with_redis do |redis|
        redis.pipelined do
          connection_ids.each do |connection_id|
            described_class.add(connection_id, external_user_id)
          end
        end
      end
      elapsed_time = Time.now - start_time

      expect(elapsed_time).to be < 1.0 # Adjust the expected elapsed time as needed
    end
  end

  describe "performance" do
    it "performs efficiently with a large number of connections" do
      start_time = Time.now

      1000.times do |i|
        described_class.add("connection_#{i}", external_user_id)
      end

      elapsed_time = Time.now - start_time
      expect(elapsed_time).to be < 1.0 # Adjust the expected elapsed time as needed
    end
  end

  describe "error handling" do
    it "logs and raises an error when Redis operation fails" do
      allow(RedisService).to receive(:with_redis).and_raise(Redis::BaseError)
      expect(Rails.logger).to receive(:error).with(/Failed to add connection/)

      expect do
        described_class.add(connection_identifier, external_user_id)
      end.to raise_error(Redis::BaseError)
    end
  end
end
