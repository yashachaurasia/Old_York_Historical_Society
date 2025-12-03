class ApplicationService
  class << self
    # Execute parameterized SELECT query
    def execute_query(sql, params = {})
      sanitized_sql = ActiveRecord::Base.sanitize_sql_array([sql, params])
      ActiveRecord::Base.connection.exec_query(sanitized_sql)
    end

    # Execute parameterized INSERT/UPDATE/DELETE
    def execute_command(sql, params = {})
      sanitized_sql = ActiveRecord::Base.sanitize_sql_array([sql, params])
      ActiveRecord::Base.connection.execute(sanitized_sql)
    end

    # Transaction wrapper
    def with_transaction(&block)
      ActiveRecord::Base.transaction(&block)
    end

    # Prepared statement execution
    def execute_prepared(sql, params = [])
      ActiveRecord::Base.connection.exec_query(sql, 'SQL', params)
    end
  end
end