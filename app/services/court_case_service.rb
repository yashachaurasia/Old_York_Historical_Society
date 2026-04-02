class CourtCaseService < ApplicationService

  # Get complete case details using stored procedure
  def self.get_complete_case_details(case_id)
    begin
      StoredProcedureService.get_case_details(case_id)
    rescue => e
      Rails.logger.error("Error getting complete case details for case_id #{case_id}: #{e.message}")
      raise
    end
  end
  
  # Create case using stored procedure (with validation)
  def self.create_with_validation(attributes)
    begin
      result = StoredProcedureService.create_case(
        attributes[:court_id],
        attributes[:court_fees]
      )
      
      if result[:success]
        result[:case_id]
      else
        raise ActiveRecord::RecordInvalid.new(result[:message])
      end
    rescue => e
      Rails.logger.error("Error creating case with validation: #{e.message}")
      raise
    end
  end
  
  # Add participation using stored procedure
  def self.add_case_participation(case_id, person_id, participant_type, proxy = false)
    begin
      StoredProcedureService.add_participation(case_id, person_id, participant_type, proxy)
    rescue => e
      Rails.logger.error("Error adding participation: #{e.message}")
      raise
    end
  end

  # ===================================================================
  # NEW: Create case with all nested data (participants, accusations, citations, judgement)
  # ===================================================================
  def self.create_with_nested_data(attributes)
    begin
      with_transaction do
        # STEP 1: Create the case
        case_id = create(attributes.slice(:court_id, :case_created_date, :court_fees))
        
        # STEP 2: Add participants
        if attributes[:participants].present?
          attributes[:participants].each do |participant|
            next if participant[:person_id].blank?
            
            ParticipationService.create({
              case_id: case_id,
              person_id: participant[:person_id],
              participant_type: participant[:participant_type],
              proxy: participant[:proxy] || false
            })
          end
        end
        
        # STEP 3: Add accusations
        if attributes[:accusations].present?
          attributes[:accusations].each do |accusation|
            next if accusation[:accusation_code].blank?
            
            CaseAccusationService.create({
              case_id: case_id,
              accusation_code: accusation[:accusation_code],
              evidence: accusation[:evidence] || 'UNKNOWN'
            })
          end
        end
        
        # STEP 4: Add citations
        if attributes[:citations].present?
          attributes[:citations].each do |citation|
            next if citation[:citation_code].blank?
            
            CaseCitationService.create({
              case_id: case_id,
              citation_code: citation[:citation_code],
              notes: citation[:notes] || 'UNKNOWN'
            })
          end
        end
        
        # STEP 5: Add judgement if provided
        if attributes[:judgement].present? && attributes[:judgement][:verdict_code].present?
          JudgementService.create({
            case_id: case_id,
            verdict_by: attributes[:judgement][:verdict_by],
            judgement_date: attributes[:judgement][:judgement_date],
            is_final: attributes[:judgement][:is_final] || false,
            verdict_code: attributes[:judgement][:verdict_code],
            punishment_code: attributes[:judgement][:punishment_code],
            fine_amount: attributes[:judgement][:fine_amount] || 0.00,
            bond_paid: attributes[:judgement][:bond_paid] || 0.00,
            paid_to_complainant: attributes[:judgement][:paid_to_complainant] || 0.00
          })
        end
        
        case_id
      end
    rescue => e
      Rails.logger.error("Error creating case with nested data: #{e.message}")
      Rails.logger.error(e.backtrace.join("\n"))
      raise
    end
  end
  
  # ===================================================================
  # NEW: Update case with all nested data
  # ===================================================================
  def self.update_with_nested_data(case_id, attributes)
    begin
      with_transaction do
        # STEP 1: Update the basic case information
        update(case_id, attributes.slice(:court_id, :case_created_date, :court_fees))
        
        # STEP 2: Delete existing nested records
        execute_command("DELETE FROM participation WHERE case_id = :case_id", { case_id: case_id })
        execute_command("DELETE FROM caseAccusation WHERE case_id = :case_id", { case_id: case_id })
        execute_command("DELETE FROM caseCitation WHERE case_id = :case_id", { case_id: case_id })
        
        # STEP 3: Recreate participants
        if attributes[:participants].present?
          attributes[:participants].each do |participant|
            next if participant[:person_id].blank?
            
            ParticipationService.create({
              case_id: case_id,
              person_id: participant[:person_id],
              participant_type: participant[:participant_type],
              proxy: participant[:proxy] || false
            })
          end
        end
        
        # STEP 4: Recreate accusations
        if attributes[:accusations].present?
          attributes[:accusations].each do |accusation|
            next if accusation[:accusation_code].blank?
            
            CaseAccusationService.create({
              case_id: case_id,
              accusation_code: accusation[:accusation_code],
              evidence: accusation[:evidence] || 'UNKNOWN'
            })
          end
        end
        
        # STEP 5: Recreate citations
        if attributes[:citations].present?
          attributes[:citations].each do |citation|
            next if citation[:citation_code].blank?
            
            CaseCitationService.create({
              case_id: case_id,
              citation_code: citation[:citation_code],
              notes: citation[:notes] || 'UNKNOWN'
            })
          end
        end
        
        # STEP 6: Update or create judgement
        if attributes[:judgement].present? && attributes[:judgement][:verdict_code].present?
          existing_judgement = get_judgement(case_id)
          
          judgement_data = {
            case_id: case_id,
            verdict_by: attributes[:judgement][:verdict_by],
            judgement_date: attributes[:judgement][:judgement_date],
            is_final: attributes[:judgement][:is_final] || false,
            verdict_code: attributes[:judgement][:verdict_code],
            punishment_code: attributes[:judgement][:punishment_code],
            fine_amount: attributes[:judgement][:fine_amount] || 0.00,
            bond_paid: attributes[:judgement][:bond_paid] || 0.00,
            paid_to_complainant: attributes[:judgement][:paid_to_complainant] || 0.00
          }
          
          if existing_judgement
            JudgementService.update(case_id, judgement_data)
          else
            JudgementService.create(judgement_data)
          end
        elsif attributes[:judgement].blank? || attributes[:judgement][:verdict_code].blank?
          execute_command("DELETE FROM judgement WHERE case_id = :case_id", { case_id: case_id })
        end
        
        true
      end
    rescue => e
      Rails.logger.error("Error updating case #{case_id} with nested data: #{e.message}")
      Rails.logger.error(e.backtrace.join("\n"))
      raise
    end
  end

  # ===================================================================
  # EXISTING METHODS WITH ERROR HANDLING
  # ===================================================================

  def self.find_all(filters = {})
    begin
      sql = <<-SQL
        SELECT
          cc.*,
          c.name as court_name,
          COUNT(DISTINCT p.person_id) as participant_count,
          GROUP_CONCAT(
            DISTINCT a.description
            ORDER BY a.description
            SEPARATOR '; '
          ) AS accusations_summary,
          GROUP_CONCAT(
            DISTINCT cda.defendants
            ORDER BY cda.defendants
            SEPARATOR ' | '
          ) AS defendants_summary
        FROM courtCase cc
        INNER JOIN court c
          ON cc.court_id = c.court_id
        LEFT JOIN participation p
          ON cc.case_id = p.case_id
        LEFT JOIN caseAccusation ca
          ON ca.case_id = cc.case_id
        LEFT JOIN accusation a
          ON a.accusation_code = ca.accusation_code
        LEFT JOIN case_defendants_agg cda
          ON cda.case_id = cc.case_id
         AND cda.description = a.description
        WHERE 1=1
      SQL

      params = {}

      if filters[:court_id].present?
        sql += " AND cc.court_id = :court_id"
        params[:court_id] = filters[:court_id]
      end

      if filters[:state].present?
        sql += " AND c.state = :state"
        params[:state] = filters[:state]
      end

      if filters[:date_from].present?
        sql += " AND cc.case_created_date >= :date_from"
        params[:date_from] = filters[:date_from]
      end

      if filters[:date_to].present?
        sql += " AND cc.case_created_date <= :date_to"
        params[:date_to] = filters[:date_to]
      end

      sql += <<-SQL
        GROUP BY 
          cc.case_id,
          cc.case_created_date,
          cc.case_updated_date,
          cc.court_fees,
          cc.court_id,
          c.name
        ORDER BY cc.case_created_date DESC
      SQL

      if filters[:limit].present?
        limit_value = filters[:limit].to_i
        sql += " LIMIT #{limit_value}"

        if filters[:offset].present?
          offset_value = filters[:offset].to_i
          sql += " OFFSET #{offset_value}"
        end
      end

      execute_query(sql, params)
    rescue => e
      Rails.logger.error("Error in CourtCaseService.find_all: #{e.message}")
      Rails.logger.error("Filters: #{filters.inspect}")
      raise
    end
  end

  def self.count_all(filters = {})
    begin
      sql = <<-SQL
        SELECT COUNT(DISTINCT cc.case_id) AS total
        FROM courtCase cc
        INNER JOIN court c ON cc.court_id = c.court_id
        WHERE 1=1
      SQL

      params = {}

      if filters[:court_id].present?
        sql += " AND cc.court_id = :court_id"
        params[:court_id] = filters[:court_id]
      end

      if filters[:state].present?
        sql += " AND c.state = :state"
        params[:state] = filters[:state]
      end

      if filters[:date_from].present?
        sql += " AND cc.case_created_date >= :date_from"
        params[:date_from] = filters[:date_from]
      end

      if filters[:date_to].present?
        sql += " AND cc.case_created_date <= :date_to"
        params[:date_to] = filters[:date_to]
      end

      result = execute_query(sql, params).first
      (result && result['total'].to_i) || 0
    rescue => e
      Rails.logger.error("Error in CourtCaseService.count_all: #{e.message}")
      0
    end
  end

  def self.find_by_id(case_id)
    begin
      sql = <<-SQL
        SELECT cc.*, c.name as court_name, c.city as court_city, c.state as court_state
        FROM courtCase cc
        INNER JOIN court c ON cc.court_id = c.court_id
        WHERE cc.case_id = :case_id
        LIMIT 1
      SQL

      result = execute_query(sql, { case_id: case_id })
      result.first
    rescue => e
      Rails.logger.error("Error finding case by id #{case_id}: #{e.message}")
      raise
    end
  end

  def self.create(attributes)
    begin
      sql = <<-SQL
        INSERT INTO courtCase (court_id, case_created_date, court_fees)
        VALUES (:court_id, :case_created_date, :court_fees)
      SQL

      with_transaction do
        execute_command(sql, {
          court_id: attributes[:court_id],
          case_created_date: attributes[:case_created_date] || Date.current,
          court_fees: attributes[:court_fees] || 0.00
        })
        last_id_result = execute_query("SELECT LAST_INSERT_ID() as id")
        last_id_result.first['id']
      end
    rescue => e
      Rails.logger.error("Error creating case: #{e.message}")
      Rails.logger.error("Attributes: #{attributes.inspect}")
      raise
    end
  end

  def self.update(case_id, attributes)
    begin
      sql = <<-SQL
        UPDATE courtCase
        SET court_id = :court_id,
            case_created_date = :case_created_date,
            court_fees = :court_fees
        WHERE case_id = :case_id
      SQL

      execute_command(sql, {
        case_id: case_id,
        court_id: attributes[:court_id],
        case_created_date: attributes[:case_created_date],
        court_fees: attributes[:court_fees]
      })
    rescue => e
      Rails.logger.error("Error updating case #{case_id}: #{e.message}")
      raise
    end
  end

  def self.delete(case_id)
    begin
      sql = "DELETE FROM courtCase WHERE case_id = :case_id"
      execute_command(sql, { case_id: case_id })
    rescue => e
      Rails.logger.error("Error deleting case #{case_id}: #{e.message}")
      raise
    end
  end

  def self.get_participations(case_id)
    begin
      sql = <<-SQL
        SELECT p.*, per.first_name, per.middle_name, per.last_name
        FROM participation p
        INNER JOIN person per ON p.person_id = per.person_id
        WHERE p.case_id = :case_id
        ORDER BY p.participant_type
      SQL

      execute_query(sql, { case_id: case_id })
    rescue => e
      Rails.logger.error("Error getting participations for case #{case_id}: #{e.message}")
      []
    end
  end

  def self.get_accusations(case_id)
    begin
      sql = <<-SQL
        SELECT ca.*, a.description
        FROM caseAccusation ca
        INNER JOIN accusation a ON ca.accusation_code = a.accusation_code
        WHERE ca.case_id = :case_id
      SQL

      execute_query(sql, { case_id: case_id })
    rescue => e
      Rails.logger.error("Error getting accusations for case #{case_id}: #{e.message}")
      []
    end
  end

  def self.get_citations(case_id)
    begin
      sql = <<-SQL
        SELECT cc.*, c.description
        FROM caseCitation cc
        INNER JOIN citation c ON cc.citation_code = c.citation_code
        WHERE cc.case_id = :case_id
      SQL

      execute_query(sql, { case_id: case_id })
    rescue => e
      Rails.logger.error("Error getting citations for case #{case_id}: #{e.message}")
      []
    end
  end

  def self.get_judgement(case_id)
    begin
      sql = <<-SQL
        SELECT j.*, v.name as verdict_name, v.category as verdict_category,
               pu.description as punishment_description
        FROM judgement j
        LEFT JOIN verdict v ON j.verdict_code = v.verdict_code
        LEFT JOIN punishment pu ON j.punishment_code = pu.punishment_code
        WHERE j.case_id = :case_id
        LIMIT 1
      SQL

      result = execute_query(sql, { case_id: case_id })
      result.first
    rescue => e
      Rails.logger.error("Error getting judgement for case #{case_id}: #{e.message}")
      nil
    end
  end

  def self.get_case_summary(case_id)
    begin
      sql = <<-SQL
        SELECT *
        FROM case_summary
        WHERE case_id = :case_id
        LIMIT 1
      SQL

      result = execute_query(sql, { case_id: case_id })
      result.first
    rescue => e
      Rails.logger.error("Error getting case summary for case #{case_id}: #{e.message}")
      nil
    end
  end

  def self.get_defendants_by_accusation(case_id)
    begin
      sql = <<-SQL
        SELECT 
          case_id,
          case_created_date,
          description AS accusation_description,
          defendants
        FROM case_defendants_agg
        WHERE case_id = :case_id
        ORDER BY accusation_description
      SQL

      execute_query(sql, { case_id: case_id })
    rescue => e
      Rails.logger.error("Error getting defendants by accusation for case #{case_id}: #{e.message}")
      []
    end
  end

  # ---------------------------------------------------
  # FULL SUMMARY HELPERS (using case_full_summary view)
  # ---------------------------------------------------

  def self.get_case_full_summary(case_id)
    begin
      sql = <<-SQL
        SELECT *
        FROM case_full_summary
        WHERE case_id = :case_id
        ORDER BY case_created_date, description
      SQL

      execute_query(sql, { case_id: case_id })
    rescue => e
      Rails.logger.error("Error getting full summary for case #{case_id}: #{e.message}")
      []
    end
  end

  def self.get_cases_full_summary(case_ids)
    begin
      return [] if case_ids.blank?

      placeholders = case_ids.map.with_index { |_, i| ":id_#{i}" }.join(', ')
      params = {}
      case_ids.each_with_index do |cid, i|
        params[:"id_#{i}"] = cid
      end

      sql = <<-SQL
        SELECT *
        FROM case_full_summary
        WHERE case_id IN (#{placeholders})
        ORDER BY case_created_date, case_id, description
      SQL

      execute_query(sql, params)
    rescue => e
      Rails.logger.error("Error getting full summary for multiple cases: #{e.message}")
      []
    end
  end

  def self.get_all_cases_full_summary
    begin
      sql = <<-SQL
        SELECT *
        FROM case_full_summary
        ORDER BY case_created_date, case_id, description
      SQL

      execute_query(sql, {})
    rescue => e
      Rails.logger.error("Error getting all cases full summary: #{e.message}")
      []
    end
  end

end