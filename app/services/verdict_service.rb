class VerdictService < ApplicationService
  def self.find_all(filters = {})
    sql = <<-SQL
      SELECT v.*,
            COUNT(DISTINCT j.case_id) as judgement_count
      FROM verdict v
      LEFT JOIN judgement j ON v.verdict_code = j.verdict_code
      WHERE 1=1
    SQL

    params = {}

    if filters[:active].present?
      sql += " AND v.active = :active"
      params[:active] = filters[:active] == 'true' || filters[:active] == true
    end

    if filters[:search].present?
      sql += " AND (v.verdict_code LIKE :search OR v.name LIKE :search OR v.category LIKE :search)"
      params[:search] = "%#{filters[:search]}%"
    end

    sql += " GROUP BY v.verdict_code, v.name, v.category, v.active"
    sql += " ORDER BY v.active DESC, v.verdict_code"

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
    
    results.each do |verdict|
      verdict['active'] = verdict['active'] == 1 || verdict['active'] == true
    end
    
    results
  end

  # NEW: count verdicts matching filters (for pagination)
  def self.count_all(filters = {})
    sql = <<-SQL
      SELECT COUNT(*) AS total
      FROM verdict v
      WHERE 1=1
    SQL

    params = {}

    if filters[:active].present?
      sql += " AND v.active = :active"
      params[:active] = filters[:active] == 'true' || filters[:active] == true
    end

    if filters[:search].present?
      sql += " AND (v.verdict_code LIKE :search OR v.name LIKE :search OR v.category LIKE :search)"
      params[:search] = "%#{filters[:search]}%"
    end

    result = execute_query(sql, params).first
    (result && result['total'].to_i) || 0
  end

  def self.find_by_code(verdict_code)
    sql = <<-SQL
      SELECT v.*,
            COUNT(DISTINCT j.case_id) as judgement_count
      FROM verdict v
      LEFT JOIN judgement j ON v.verdict_code = j.verdict_code
      WHERE v.verdict_code = :code
      GROUP BY v.verdict_code, v.name, v.category, v.active
      LIMIT 1
    SQL
    
    result = execute_query(sql, { code: verdict_code })
    verdict = result.first
    
    # Convert MySQL TINYINT to Ruby boolean
    if verdict
      verdict['active'] = verdict['active'] == 1 || verdict['active'] == true
    end
    
    verdict
  end

  def self.create(attributes)
    sql = <<-SQL
      INSERT INTO verdict (verdict_code, name, category, active)
      VALUES (:verdict_code, :name, :category, :active)
    SQL

    execute_command(sql, {
      verdict_code: attributes[:verdict_code],
      name: attributes[:name] || 'UNKNOWN',
      category: attributes[:category] || 'UNKNOWN',
      active: attributes[:active].nil? ? true : attributes[:active]
    })
  end

  def self.update(original_verdict_code, attributes)
    # If verdict_code is being changed, we need to update it
    if attributes[:verdict_code] && attributes[:verdict_code] != original_verdict_code
      # Update with CASCADE will update all related judgements
      sql = <<-SQL
        UPDATE verdict
        SET verdict_code = :new_verdict_code,
            name = :name,
            category = :category,
            active = :active
        WHERE verdict_code = :original_verdict_code
      SQL

      execute_command(sql, {
        original_verdict_code: original_verdict_code,
        new_verdict_code: attributes[:verdict_code],
        name: attributes[:name],
        category: attributes[:category],
        active: attributes[:active]
      })
    else
      # Normal update without changing code
      sql = <<-SQL
        UPDATE verdict
        SET name = :name,
            category = :category,
            active = :active
        WHERE verdict_code = :verdict_code
      SQL

      execute_command(sql, {
        verdict_code: original_verdict_code,
        name: attributes[:name],
        category: attributes[:category],
        active: attributes[:active]
      })
    end
  end

  def self.delete(verdict_code)
    sql = "DELETE FROM verdict WHERE verdict_code = :code"
    execute_command(sql, { code: verdict_code })
  end

  # NEW: Soft delete - mark as inactive
  def self.deactivate(verdict_code)
    sql = "UPDATE verdict SET active = FALSE WHERE verdict_code = :code"
    execute_command(sql, { code: verdict_code })
  end

  # NEW: Reactivate
  def self.activate(verdict_code)
    sql = "UPDATE verdict SET active = TRUE WHERE verdict_code = :code"
    execute_command(sql, { code: verdict_code })
  end

  # NEW: Get only active verdicts (for dropdowns in forms)
  def self.find_active
    sql = <<-SQL
      SELECT v.*,
             COUNT(DISTINCT j.case_id) as judgement_count
      FROM verdict v
      LEFT JOIN judgement j ON v.verdict_code = j.verdict_code
      WHERE v.active = TRUE
      GROUP BY v.verdict_code, v.name, v.category, v.active
      ORDER BY v.verdict_code
    SQL

    execute_query(sql, {})
  end

  def self.get_judgements(verdict_code)
    sql = <<-SQL
      SELECT j.*, cc.case_created_date, c.name as court_name
      FROM judgement j
      INNER JOIN courtCase cc ON j.case_id = cc.case_id
      INNER JOIN court c ON cc.court_id = c.court_id
      WHERE j.verdict_code = :code
      ORDER BY j.judgement_date DESC
    SQL

    execute_query(sql, { code: verdict_code })
  end
end