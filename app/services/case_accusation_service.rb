class CaseAccusationService < ApplicationService
  def self.find_all
    sql = <<-SQL
      SELECT ca.*,
             a.description as accusation_description,
             cc.case_created_date,
             c.name as court_name
      FROM caseAccusation ca
      INNER JOIN accusation a ON ca.accusation_code = a.accusation_code
      INNER JOIN courtCase cc ON ca.case_id = cc.case_id
      INNER JOIN court c ON cc.court_id = c.court_id
      ORDER BY cc.case_created_date DESC
    SQL

    execute_query(sql)
  end

  def self.find_by_composite_key(case_id, accusation_code)
    sql = <<-SQL
      SELECT ca.*,
             a.description as accusation_description
      FROM caseAccusation ca
      INNER JOIN accusation a ON ca.accusation_code = a.accusation_code
      WHERE ca.case_id = :case_id AND ca.accusation_code = :accusation_code
      LIMIT 1
    SQL

    result = execute_query(sql, { case_id: case_id, accusation_code: accusation_code })
    result.first
  end

  def self.create(attributes)
    sql = <<-SQL
      INSERT INTO caseAccusation (case_id, accusation_code, evidence)
      VALUES (:case_id, :accusation_code, :evidence)
    SQL

    execute_command(sql, {
      case_id: attributes[:case_id],
      accusation_code: attributes[:accusation_code],
      evidence: attributes[:evidence] || 'UNKNOWN'
    })
  end

  def self.update(case_id, accusation_code, attributes)
    sql = <<-SQL
      UPDATE caseAccusation
      SET evidence = :evidence
      WHERE case_id = :case_id AND accusation_code = :accusation_code
    SQL

    execute_command(sql, {
      case_id: case_id,
      accusation_code: accusation_code,
      evidence: attributes[:evidence]
    })
  end

  def self.delete(case_id, accusation_code)
    sql = "DELETE FROM caseAccusation WHERE case_id = :case_id AND accusation_code = :accusation_code"
    execute_command(sql, { case_id: case_id, accusation_code: accusation_code })
  end
end