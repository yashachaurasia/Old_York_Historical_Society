class PunishmentService < ApplicationService
  def self.find_all(filters = {})
    sql = <<-SQL
      SELECT p.*,
             COUNT(DISTINCT j.case_id) as judgement_count
      FROM punishment p
      LEFT JOIN judgement j ON p.punishment_code = j.punishment_code
      WHERE 1=1
    SQL

    params = {}

    # Add active filter
    if filters[:active].present?
      sql += " AND p.active = :active"
      params[:active] = filters[:active] == 'true' || filters[:active] == true
    end

    # Add search filter
    if filters[:search].present?
      sql += " AND (p.punishment_code LIKE :search OR p.description LIKE :search)"
      params[:search] = "%#{filters[:search]}%"
    end

    sql += " GROUP BY p.punishment_code, p.description, p.active"
    sql += " ORDER BY p.active DESC, p.punishment_code"

    # Pagination
    if filters[:limit].present?
      limit_value = filters[:limit].to_i
      sql += " LIMIT #{limit_value}"
      
      if filters[:offset].present?
        offset_value = filters[:offset].to_i
        sql += " OFFSET #{offset_value}"
      end
    end

    results = execute_query(sql, params)

    results.each do |punishment|
      punishment['active'] = punishment['active'] == 1 || punishment['active'] == true
    end
    
    results
  end

  # NEW: count punishments matching filters (for pagination totals)
  def self.count_all(filters = {})
    sql = <<-SQL
      SELECT COUNT(*) AS total
      FROM punishment p
      WHERE 1=1
    SQL

    params = {}

    if filters[:active].present?
      sql += " AND p.active = :active"
      params[:active] = filters[:active] == 'true' || filters[:active] == true
    end

    if filters[:search].present?
      sql += " AND (p.punishment_code LIKE :search OR p.description LIKE :search)"
      params[:search] = "%#{filters[:search]}%"
    end

    result = execute_query(sql, params).first
    (result && result['total'].to_i) || 0
  end

  def self.find_by_code(punishment_code)
    sql = <<-SQL
      SELECT p.*,
             COUNT(DISTINCT j.case_id) as judgement_count
      FROM punishment p
      LEFT JOIN judgement j ON p.punishment_code = j.punishment_code
      WHERE p.punishment_code = :code
      GROUP BY p.punishment_code, p.description, p.active
      LIMIT 1
    SQL
    
    result = execute_query(sql, { code: punishment_code })
    punishment = result.first

    # Convert MySQL TINYINT to Ruby boolean
    if punishment
      punishment['active'] = punishment['active'] == 1 || punishment['active'] == true
    end

    punishment

  end

  def self.create(attributes)
    sql = <<-SQL
      INSERT INTO punishment (punishment_code, description, active)
      VALUES (:punishment_code, :description, :active)
    SQL

    execute_command(sql, {
      punishment_code: attributes[:punishment_code],
      description: attributes[:description],
      active: attributes[:active].nil? ? true : attributes[:active]
    })
  end

  def self.update(punishment_code, attributes)
    sql = <<-SQL
      UPDATE punishment
      SET description = :description,
          active = :active
      WHERE punishment_code = :punishment_code
    SQL

    execute_command(sql, {
      punishment_code: punishment_code,
      description: attributes[:description],
      active: attributes[:active]
    })
  end

  def self.delete(punishment_code)
    sql = "DELETE FROM punishment WHERE punishment_code = :code"
    execute_command(sql, { code: punishment_code })
  end

  # NEW: Soft delete - mark as inactive
  def self.deactivate(punishment_code)
    sql = "UPDATE punishment SET active = FALSE WHERE punishment_code = :code"
    execute_command(sql, { code: punishment_code })
  end

  # NEW: Reactivate
  def self.activate(punishment_code)
    sql = "UPDATE punishment SET active = TRUE WHERE punishment_code = :code"
    execute_command(sql, { code: punishment_code })
  end

  # NEW: Get only active punishments (for dropdowns in forms)
  def self.find_active
    sql = <<-SQL
      SELECT p.*,
             COUNT(DISTINCT j.case_id) as judgement_count
      FROM punishment p
      LEFT JOIN judgement j ON p.punishment_code = j.punishment_code
      WHERE p.active = TRUE
      GROUP BY p.punishment_code, p.description, p.active
      ORDER BY p.punishment_code
    SQL

    execute_query(sql, {})
  end

  def self.get_judgements(punishment_code)
    sql = <<-SQL
      SELECT j.*, cc.case_created_date, c.name as court_name
      FROM judgement j
      INNER JOIN courtCase cc ON j.case_id = cc.case_id
      INNER JOIN court c ON cc.court_id = c.court_id
      WHERE j.punishment_code = :code
      ORDER BY j.judgement_date DESC
    SQL

    execute_query(sql, { code: punishment_code })
  end
end