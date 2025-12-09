class CitationService < ApplicationService
  def self.find_all(filters = {})
    sql = <<-SQL
      SELECT c.*,
             COUNT(DISTINCT cc.case_id) as case_count
      FROM citation c
      LEFT JOIN caseCitation cc ON c.citation_code = cc.citation_code
      WHERE 1=1
    SQL

    params = {}

    # Add active filter
    if filters[:active].present?
      sql += " AND c.active = :active"
      params[:active] = filters[:active] == 'true' || filters[:active] == true
    end

    # Add search filter
    if filters[:search].present?
      sql += " AND (c.citation_code LIKE :search OR c.description LIKE :search)"
      params[:search] = "%#{filters[:search]}%"
    end

    sql += " GROUP BY c.citation_code, c.description, c.active"
    sql += " ORDER BY c.active DESC, c.citation_code"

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
    results.each do |citation|
      citation['active'] = citation['active'] == 1 || citation['active'] == true
    end
    
    results
  end

  # NEW: count citations matching filters (for pagination)
  def self.count_all(filters = {})
    sql = <<-SQL
      SELECT COUNT(*) AS total
      FROM citation c
      WHERE 1=1
    SQL

    params = {}

    if filters[:active].present?
      sql += " AND c.active = :active"
      params[:active] = filters[:active] == 'true' || filters[:active] == true
    end

    if filters[:search].present?
      sql += " AND (c.citation_code LIKE :search OR c.description LIKE :search)"
      params[:search] = "%#{filters[:search]}%"
    end

    result = execute_query(sql, params).first
    (result && result['total'].to_i) || 0
  end


  def self.find_by_code(citation_code)
    sql = <<-SQL
      SELECT c.*,
             COUNT(DISTINCT cc.case_id) as case_count
      FROM citation c
      LEFT JOIN caseCitation cc ON c.citation_code = cc.citation_code
      WHERE c.citation_code = :code
      GROUP BY c.citation_code, c.description, c.active
      LIMIT 1
    SQL
    
    result = execute_query(sql, { code: citation_code })
    citation = result.first

    # Convert MySQL TINYINT to Ruby boolean
    if citation
      citation['active'] = citation['active'] == 1 || citation['active'] == true
    end

    citation
    
  end

  def self.create(attributes)
    sql = <<-SQL
      INSERT INTO citation (citation_code, description, active)
      VALUES (:citation_code, :description, :active)
    SQL

    execute_command(sql, {
      citation_code: attributes[:citation_code],
      description: attributes[:description] || 'UNKNOWN',
      active: attributes[:active].nil? ? true : attributes[:active]
    })
  end

  def self.update(citation_code, attributes)
    sql = <<-SQL
      UPDATE citation
      SET description = :description,
          active = :active
      WHERE citation_code = :citation_code
    SQL

    execute_command(sql, {
      citation_code: citation_code,
      description: attributes[:description],
      active: attributes[:active]
    })
  end

  def self.delete(citation_code)
    sql = "DELETE FROM citation WHERE citation_code = :code"
    execute_command(sql, { code: citation_code })
  end

  # NEW: Soft delete - mark as inactive
  def self.deactivate(citation_code)
    sql = "UPDATE citation SET active = FALSE WHERE citation_code = :code"
    execute_command(sql, { code: citation_code })
  end

  # NEW: Reactivate
  def self.activate(citation_code)
    sql = "UPDATE citation SET active = TRUE WHERE citation_code = :code"
    execute_command(sql, { code: citation_code })
  end

  # NEW: Get only active citations (for dropdowns in forms)
  def self.find_active
    sql = <<-SQL
      SELECT c.*,
             COUNT(DISTINCT cc.case_id) as case_count
      FROM citation c
      LEFT JOIN caseCitation cc ON c.citation_code = cc.citation_code
      WHERE c.active = TRUE
      GROUP BY c.citation_code, c.description, c.active
      ORDER BY c.citation_code
    SQL

    execute_query(sql, {})
  end

  def self.get_cases(citation_code)
    sql = <<-SQL
      SELECT cc.*, ccase.case_created_date, c.name as court_name
      FROM caseCitation cc
      INNER JOIN courtCase ccase ON cc.case_id = ccase.case_id
      INNER JOIN court c ON ccase.court_id = c.court_id
      WHERE cc.citation_code = :code
      ORDER BY ccase.case_created_date DESC
    SQL

    execute_query(sql, { code: citation_code })
  end
end