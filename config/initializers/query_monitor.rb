if Rails.env.development?
  ActiveSupport::Notifications.subscribe('sql.active_record') do |name, start, finish, id, payload|
    # Log suspicious queries
    if payload[:sql].match?(/DROP|TRUNCATE|GRANT|REVOKE/i)
      Rails.logger.warn "Suspicious SQL detected: #{payload[:sql]}"
    end
  end
end