class StoredProcedureService < ApplicationService
  
  require 'mysql2'

  # ===================================================================
  # STORED PROCEDURES
  # ===================================================================
  
  # Call sp_GetCaseDetails - Returns comprehensive case information
  def self.get_case_details(case_id)
    # Get DB config from ActiveRecord
    db_config =
      if ActiveRecord::Base.respond_to?(:connection_db_config)
        ActiveRecord::Base.connection_db_config.configuration_hash
      else
        ActiveRecord::Base.connection_config
      end

    # Create a dedicated mysql2 client – separate from AR connection
    client = Mysql2::Client.new(
      host:     db_config[:host],
      username: db_config[:username],
      password: db_config[:password],
      database: db_config[:database],
      port:     db_config[:port],
      socket:   db_config[:socket],
      encoding: db_config[:encoding] || 'utf8mb4',
      reconnect: true,
      symbolize_keys: false
    )

    # Call the stored procedure
    sql = "CALL sp_GetCaseDetails(#{case_id.to_i})"

    # 1) First result set: main case info
    case_info_rows = client.query(sql, as: :hash) # first result set
    case_info      = case_info_rows.to_a.first || {}

    # 2) Participants
    participants = []
    if client.more_results?
      client.next_result
      res = client.store_result
      participants = res ? res.to_a : []
      # Convert proxy TINYINT to boolean
      participants.each do |participant|
        participant['proxy'] = participant['proxy'] == 1 || participant['proxy'] == true
      end
    end

    # 3) Accusations
    accusations = []
    if client.more_results?
      client.next_result
      res = client.store_result
      accusations = res ? res.to_a : []
    end

    # 4) Citations
    citations = []
    if client.more_results?
      client.next_result
      res = client.store_result
      citations = res ? res.to_a : []
    end

    # 5) Judgement
    judgement = nil
    if client.more_results?
      client.next_result
      res = client.store_result
      judgement = res&.to_a&.first
      # Convert is_final TINYINT to boolean if judgement exists
      if judgement
        judgement['is_final'] = judgement['is_final'] == 1 || judgement['is_final'] == true
      end
    end

    # Drain any remaining results (belt and suspenders)
    while client.more_results?
      client.next_result
      client.store_result&.free
    end

    {
      case_info:   case_info,    # Hash, e.g. case_info['case_id']
      participants: participants, # Array of hashes
      accusations:  accusations,  # Array of hashes
      citations:    citations,    # Array of hashes
      judgement:    judgement     # Hash or nil
    }
  rescue => e
    Rails.logger.error "Error calling sp_GetCaseDetails: #{e.class} - #{e.message}"
    nil
  ensure
    client&.close
  end
  
  # Call sp_AddParticipation - Add participant with validation
  def self.add_participation(case_id, person_id, participant_type, proxy = false)
    sql = "CALL sp_AddParticipation(:case_id, :person_id, :type, :proxy)"
    
    params = {
      case_id: case_id,
      person_id: person_id,
      type: participant_type,
      proxy: proxy
    }
    
    begin
      result = execute_query(sql, params)
      # Check if result contains success message
      if result.first && result.first['success_message']
        { success: true, message: result.first['success_message'] }
      else
        { success: false, message: 'Unknown error' }
      end
    rescue ActiveRecord::StatementInvalid => e
      { success: false, message: e.message }
    end
  end
  
  # Call sp_CreateCase - Create case with validation
  def self.create_case(court_id, court_fees = 0.00)
    # Note: OUT parameters in MySQL require special handling
    connection = ActiveRecord::Base.connection
    
    sql = <<-SQL
      SET @new_case_id = NULL;
      CALL sp_CreateCase(:court_id, :court_fees, @new_case_id);
      SELECT @new_case_id as case_id;
    SQL
    
    sanitized_sql = ActiveRecord::Base.sanitize_sql_array([
      sql, 
      { court_id: court_id, court_fees: court_fees }
    ])
    
    begin
      # Execute multi-statement query
      connection.execute(sanitized_sql)
      result = connection.select_value("SELECT @new_case_id")
      { success: true, case_id: result }
    rescue ActiveRecord::StatementInvalid => e
      { success: false, message: e.message }
    end
  end
  
  # Call sp_GetPersonHistory - Get complete case history
  def self.get_person_history(person_id)
    sql = "CALL sp_GetPersonHistory(:person_id)"
    
    begin
      execute_query(sql, { person_id: person_id })
    rescue ActiveRecord::StatementInvalid => e
      Rails.logger.error "Error calling sp_GetPersonHistory: #{e.message}"
      []
    end
  end
  
  # ===================================================================
  # STORED FUNCTIONS
  # ===================================================================
  
  # Call fn_GetPersonCaseCount - Count cases by role
  def self.get_person_case_count(person_id, role = nil)
    if role.present?
      sql = "SELECT fn_GetPersonCaseCount(:person_id, :role) as case_count"
      result = execute_query(sql, { person_id: person_id, role: role })
    else
      sql = "SELECT fn_GetPersonCaseCount(:person_id, NULL) as case_count"
      result = execute_query(sql, { person_id: person_id })
    end
    
    result.first['case_count'].to_i
  end
  
  # Call fn_CalculateTotalCourtFees - Calculate total fees
  def self.calculate_total_court_fees(person_id)
    sql = "SELECT fn_CalculateTotalCourtFees(:person_id) as total_fees"
    result = execute_query(sql, { person_id: person_id })
    result.first['total_fees'].to_f
  end
  
  # Call fn_GetPersonAge - Calculate age from DOB
  def self.get_person_age(date_of_birth)
    return nil unless date_of_birth.present?
    
    sql = "SELECT fn_GetPersonAge(:dob) as age"
    result = execute_query(sql, { dob: date_of_birth })
    result.first['age']&.to_i
  end
end