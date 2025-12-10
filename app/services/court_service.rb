class CourtService < ApplicationService
  require 'csv'

  def self.find_all(filters = {})
    sql = <<-SQL
      SELECT c.*,
             COUNT(DISTINCT cc.case_id) as case_count
      FROM court c
      LEFT JOIN courtCase cc ON c.court_id = cc.court_id
      WHERE 1=1
    SQL

    params = {}

    if filters[:state].present?
      sql += " AND c.state = :state"
      params[:state] = filters[:state]
    end

    if filters[:city].present?
      sql += " AND c.city = :city"
      params[:city] = filters[:city]
    end

    if filters[:court_code].present?
      sql += " AND c.court_code LIKE :court_code"
      params[:court_code] = "%#{filters[:court_code]}%"
    end

    if filters[:active].present?
      sql += " AND c.active = :active"
      params[:active] = filters[:active] == 'true' || filters[:active] == true
    end

    sql += " GROUP BY c.court_id, c.name, c.city, c.state, c.county, c.court_code, c.active"
    sql += " ORDER BY c.active DESC, c.state, c.city, c.name"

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
    results.each do |court|
      court['active'] = court['active'] == 1 || court['active'] == true
    end
    
    results
  end

  def self.find_by_id(court_id)
    sql = "SELECT * FROM court WHERE court_id = :court_id LIMIT 1"
    result = execute_query(sql, { court_id: court_id })
    court = result.first
    
    # Convert MySQL TINYINT to Ruby boolean
    if court
      court['active'] = court['active'] == 1 || court['active'] == true
    end
    
    court
  end

  def self.create(attributes)
    sql = <<-SQL
      INSERT INTO court (name, city, state, county, court_code, active)
      VALUES (:name, :city, :state, :county, :court_code, :active)
    SQL

    with_transaction do
      execute_command(sql, {
        name: attributes[:name] || 'UNKNOWN',
        city: attributes[:city] || 'UNKNOWN',
        state: attributes[:state] || 'UNKNOWN',
        county: attributes[:county] || 'UNKNOWN',
        court_code: attributes[:court_code],
        active: attributes[:active].nil? ? true : attributes[:active]
      })
      last_id_result = execute_query("SELECT LAST_INSERT_ID() as id")
      last_id_result.first['id']
    end
  end

  def self.update(court_id, attributes)
    sql = <<-SQL
      UPDATE court
      SET name = :name,
          city = :city,
          state = :state,
          county = :county,
          court_code = :court_code,
          active = :active
      WHERE court_id = :court_id
    SQL

    execute_command(sql, {
      court_id: court_id,
      name: attributes[:name],
      city: attributes[:city],
      state: attributes[:state],
      county: attributes[:county],
      court_code: attributes[:court_code],
      active: attributes[:active]
    })
  end

  def self.delete(court_id)
    sql = "DELETE FROM court WHERE court_id = :court_id"
    execute_command(sql, { court_id: court_id })
  end

  # Soft delete - mark as inactive instead of deleting
  def self.deactivate(court_id)
    sql = "UPDATE court SET active = FALSE WHERE court_id = :court_id"
    execute_command(sql, { court_id: court_id })
  end

  # Reactivate a court
  def self.activate(court_id)
    sql = "UPDATE court SET active = TRUE WHERE court_id = :court_id"
    execute_command(sql, { court_id: court_id })
  end
  
  def self.get_cases(court_id, limit: nil, offset: nil)
    sql = <<-SQL
      SELECT cc.*
      FROM courtCase cc
      WHERE cc.court_id = :court_id
      ORDER BY cc.case_created_date DESC
    SQL

    # Add pagination if provided
    if limit
      sql += " LIMIT #{limit.to_i}"
      sql += " OFFSET #{offset.to_i}" if offset
    end

    execute_query(sql, { court_id: court_id })
  end

  # REMOVED DUPLICATE - kept only one version
  def self.count_cases_for_court(court_id)
    sql = "SELECT COUNT(*) as count FROM courtCase WHERE court_id = :court_id"
    result = execute_query(sql, { court_id: court_id })
    result.first['count'].to_i
  end

  # Get only active courts
  def self.find_active
    sql = <<-SQL
      SELECT c.*,
             COUNT(DISTINCT cc.case_id) as case_count
      FROM court c
      LEFT JOIN courtCase cc ON c.court_id = cc.court_id
      WHERE c.active = TRUE
      GROUP BY c.court_id, c.name, c.city, c.state, c.county, c.court_code, c.active
      ORDER BY c.state, c.city, c.name
    SQL

    execute_query(sql, {})
  end

  def self.get_case_summary(case_id)
    sql = <<-SQL
    SELECT *
    FROM case_summary
    WHERE case_id = :case_id
    LIMIT 1
    SQL
  
    result = execute_query(sql, { case_id: case_id })
    result.first
  end
  
  def self.get_cases_with_summary(court_id, limit: nil, offset: nil)
    sql = <<-SQL
      SELECT 
        cc.case_id,
        cc.case_created_date,
        cc.case_updated_date,
        cc.court_fees,
        cs.description,
        cs.verdict_name,
        cs.punishment_description,
        cs.fine_amount
      FROM courtCase cc
      LEFT JOIN case_summary cs ON cc.case_id = cs.case_id
      WHERE cc.court_id = :court_id
      ORDER BY cc.case_created_date DESC
    SQL

    # Add pagination if provided
    if limit
      sql += " LIMIT #{limit.to_i}"
      sql += " OFFSET #{offset.to_i}" if offset
    end

    execute_query(sql, { court_id: court_id })
  end

  def self.count_all(filters = {})
    sql = <<-SQL
      SELECT COUNT(DISTINCT c.court_id) AS total
      FROM court c
      LEFT JOIN courtCase cc ON c.court_id = cc.court_id
      WHERE 1=1
    SQL

    params = {}

    if filters[:state].present?
      sql += " AND c.state = :state"
      params[:state] = filters[:state]
    end

    if filters[:city].present?
      sql += " AND c.city = :city"
      params[:city] = filters[:city]
    end

    if filters[:court_code].present?
      sql += " AND c.court_code LIKE :court_code"
      params[:court_code] = "%#{filters[:court_code]}%"
    end

    if filters[:active].present?
      sql += " AND c.active = :active"
      params[:active] = filters[:active] == 'true' || filters[:active] == true
    end

    result = execute_query(sql, params).first
    (result && result['total'].to_i) || 0
  end
end