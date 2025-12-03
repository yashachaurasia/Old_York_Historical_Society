class CaseCitationService < ApplicationService
  def self.find_all
    sql = <<-SQL
      SELECT cc.*,
             c.description as citation_description,
             ccase.case_created_date,
             co.name as court_name
      FROM caseCitation cc
      INNER JOIN citation c ON cc.citation_code = c.citation_code
      INNER JOIN courtCase ccase ON cc.case_id = ccase.case_id
      INNER JOIN court co ON ccase.court_id = co.court_id
      ORDER BY ccase.case_created_date DESC
    SQL

    execute_query(sql)
  end

  def self.find_by_composite_key(case_id, citation_code)
    sql = <<-SQL
      SELECT cc.*,
             c.description as citation_description
      FROM caseCitation cc
      INNER JOIN citation c ON cc.citation_code = c.citation_code
      WHERE cc.case_id = :case_id AND cc.citation_code = :citation_code
      LIMIT 1
    SQL

    result = execute_query(sql, { case_id: case_id, citation_code: citation_code })
    result.first
  end

  def self.create(attributes)
    sql = <<-SQL
      INSERT INTO caseCitation (case_id, citation_code, notes)
      VALUES (:case_id, :citation_code, :notes)
    SQL

    execute_command(sql, {
      case_id: attributes[:case_id],
      citation_code: attributes[:citation_code],
      notes: attributes[:notes] || 'UNKNOWN'
    })
  end

  def self.update(case_id, citation_code, attributes)
    sql = <<-SQL
      UPDATE caseCitation
      SET notes = :notes
      WHERE case_id = :case_id AND citation_code = :citation_code
    SQL

    execute_command(sql, {
      case_id: case_id,
      citation_code: citation_code,
      notes: attributes[:notes]
    })
  end

  def self.delete(case_id, citation_code)
    sql = "DELETE FROM caseCitation WHERE case_id = :case_id AND citation_code = :citation_code"
    execute_command(sql, { case_id: case_id, citation_code: citation_code })
  end
end