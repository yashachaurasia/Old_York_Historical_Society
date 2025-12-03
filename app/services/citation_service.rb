class CitationService < ApplicationService
  def self.find_all
    sql = <<-SQL
      SELECT c.*,
             COUNT(DISTINCT cc.case_id) as case_count
      FROM citation c
      LEFT JOIN caseCitation cc ON c.citation_code = cc.citation_code
      GROUP BY c.citation_code
      ORDER BY c.citation_code
    SQL

    execute_query(sql)
  end

  def self.find_by_code(citation_code)
    sql = "SELECT * FROM citation WHERE citation_code = :code LIMIT 1"
    result = execute_query(sql, { code: citation_code })
    result.first
  end

  def self.create(attributes)
    sql = <<-SQL
      INSERT INTO citation (citation_code, description)
      VALUES (:citation_code, :description)
    SQL

    execute_command(sql, {
      citation_code: attributes[:citation_code],
      description: attributes[:description] || 'UNKNOWN'
    })
  end

  def self.update(citation_code, attributes)
    sql = <<-SQL
      UPDATE citation
      SET description = :description
      WHERE citation_code = :citation_code
    SQL

    execute_command(sql, {
      citation_code: citation_code,
      description: attributes[:description]
    })
  end

  def self.delete(citation_code)
    sql = "DELETE FROM citation WHERE citation_code = :code"
    execute_command(sql, { code: citation_code })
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