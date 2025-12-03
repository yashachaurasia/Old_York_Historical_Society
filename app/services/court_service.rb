class CourtService < ApplicationService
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

    sql += " GROUP BY c.court_id ORDER BY c.state, c.city, c.name"

    execute_query(sql, params)
  end

  def self.find_by_id(court_id)
    sql = "SELECT * FROM court WHERE court_id = :court_id LIMIT 1"
    result = execute_query(sql, { court_id: court_id })
    result.first
  end

  def self.create(attributes)
    sql = <<-SQL
      INSERT INTO court (name, city, state, county)
      VALUES (:name, :city, :state, :county)
    SQL

    with_transaction do
      execute_command(sql, {
        name: attributes[:name] || 'UNKNOWN',
        city: attributes[:city] || 'UNKNOWN',
        state: attributes[:state] || 'UNKNOWN',
        county: attributes[:county] || 'UNKNOWN'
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
          county = :county
      WHERE court_id = :court_id
    SQL

    execute_command(sql, {
      court_id: court_id,
      name: attributes[:name],
      city: attributes[:city],
      state: attributes[:state],
      county: attributes[:county]
    })
  end

  def self.delete(court_id)
    sql = "DELETE FROM court WHERE court_id = :court_id"
    execute_command(sql, { court_id: court_id })
  end

  def self.get_cases(court_id)
    sql = <<-SQL
      SELECT cc.*
      FROM courtCase cc
      WHERE cc.court_id = :court_id
      ORDER BY cc.case_created_date DESC
    SQL

    execute_query(sql, { court_id: court_id })
  end
end