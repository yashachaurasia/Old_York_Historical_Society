class AccusationService < ApplicationService
  def self.find_all(filters = {})
    sql = <<-SQL
      SELECT a.*,
             COUNT(DISTINCT ca.case_id) as case_count
      FROM accusation a
      LEFT JOIN caseAccusation ca ON a.accusation_code = ca.accusation_code
      WHERE 1=1
    SQL

    params = {}

    # Add active filter
    if filters[:active].present?
      sql += " AND a.active = :active"
      params[:active] = filters[:active] == 'true' || filters[:active] == true
    end

    # Add search filter
    if filters[:search].present?
      sql += " AND (a.accusation_code LIKE :search OR a.description LIKE :search)"
      params[:search] = "%#{filters[:search]}%"
    end

    sql += " GROUP BY a.accusation_code, a.description, a.active"
    sql += " ORDER BY a.active DESC, a.accusation_code"

    # Pagination (direct integer interpolation to avoid quoting)
    if filters[:limit].present?
      limit_value = filters[:limit].to_i
      sql += " LIMIT #{limit_value}"
      
      if filters[:offset].present?
        offset_value = filters[:offset].to_i
        sql += " OFFSET #{offset_value}"
      end
    end

    results = execute_query(sql, params)

    # Convert MySQL TINYINT to Ruby boolean for all results
    results.each do |accusation|
      accusation['active'] = accusation['active'] == 1 || accusation['active'] == true
    end
    
    results
  end

  def self.find_by_code(accusation_code)
    sql = <<-SQL
      SELECT a.*,
             COUNT(DISTINCT ca.case_id) as case_count
      FROM accusation a
      LEFT JOIN caseAccusation ca ON a.accusation_code = ca.accusation_code
      WHERE a.accusation_code = :code
      GROUP BY a.accusation_code, a.description, a.active
      LIMIT 1
    SQL
    
    result = execute_query(sql, { code: accusation_code })
    accusation = result.first
    # Convert MySQL TINYINT to Ruby boolean
    if accusation
      accusation['active'] = accusation['active'] == 1 || accusation['active'] == true
    end

    accusation

  end

  def self.create(attributes)
    sql = <<-SQL
      INSERT INTO accusation (accusation_code, description, active)
      VALUES (:accusation_code, :description, :active)
    SQL

    execute_command(sql, {
      accusation_code: attributes[:accusation_code],
      description: attributes[:description],
      active: attributes[:active].nil? ? true : attributes[:active]
    })
  end

  def self.update(accusation_code, attributes)
    sql = <<-SQL
      UPDATE accusation
      SET description = :description,
          active = :active
      WHERE accusation_code = :accusation_code
    SQL

    execute_command(sql, {
      accusation_code: accusation_code,
      description: attributes[:description],
      active: attributes[:active]
    })
  end

  def self.delete(accusation_code)
    sql = "DELETE FROM accusation WHERE accusation_code = :code"
    execute_command(sql, { code: accusation_code })
  end

  # NEW: Soft delete - mark as inactive
  def self.deactivate(accusation_code)
    sql = "UPDATE accusation SET active = FALSE WHERE accusation_code = :code"
    execute_command(sql, { code: accusation_code })
  end

  # NEW: Reactivate
  def self.activate(accusation_code)
    sql = "UPDATE accusation SET active = TRUE WHERE accusation_code = :code"
    execute_command(sql, { code: accusation_code })
  end

  # NEW: Get only active accusations (for dropdowns in forms)
  def self.find_active
    sql = <<-SQL
      SELECT a.*,
             COUNT(DISTINCT ca.case_id) as case_count
      FROM accusation a
      LEFT JOIN caseAccusation ca ON a.accusation_code = ca.accusation_code
      WHERE a.active = TRUE
      GROUP BY a.accusation_code, a.description, a.active
      ORDER BY a.accusation_code
    SQL

    execute_query(sql, {})
  end

  def self.get_cases(accusation_code)
    sql = <<-SQL
      SELECT ca.*, cc.case_created_date, c.name as court_name
      FROM caseAccusation ca
      INNER JOIN courtCase cc ON ca.case_id = cc.case_id
      INNER JOIN court c ON cc.court_id = c.court_id
      WHERE ca.accusation_code = :code
      ORDER BY cc.case_created_date DESC
    SQL

    execute_query(sql, { code: accusation_code })
  end

  def self.count_all(filters = {})
    sql = <<-SQL
      SELECT COUNT(*) AS total
      FROM accusation a
      WHERE 1=1
    SQL

    params = {}

    # Active filter
    if filters[:active].present?
      sql += " AND a.active = :active"
      params[:active] = filters[:active] == 'true' || filters[:active] == true
    end

    # Search filter
    if filters[:search].present?
      sql += " AND (a.accusation_code LIKE :search OR a.description LIKE :search)"
      params[:search] = "%#{filters[:search]}%"
    end

    result = execute_query(sql, params).first
    (result && result['total'].to_i) || 0
  end
  
end