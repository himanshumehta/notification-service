module ApplicationCable
  class Connection < ActionCable::Connection::Base
    identified_by :current_user
    attr_accessor :connection_identifier

    def connect
      self.current_user = find_or_create_user
      reject_unauthorized_connection unless current_user
      self.connection_identifier = generate_connection_identifier
    end

    private

    def find_or_create_user
      token = request.params[:token]
      payload = decode_jwt_token(token)
      if payload
        user_id = payload["user_id"]
        source_service = payload["source_service"] || "Origin Microservice"
      end

      return unless user_id

      User.find_or_create_by(external_user_id: user_id, source_service: source_service)
    end

    def decode_jwt_token(token)
      JWT.decode(token, ENV.fetch("JWT_TOKEN", nil), true, algorithm: "HS256").first
    rescue JWT::DecodeError
      nil
    end

    def generate_connection_identifier
      "#{current_user&.id}:#{SecureRandom.uuid}"
    end
  end
end
