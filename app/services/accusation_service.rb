class AccusationService < ApplicationService
  def self.find_all
    sql = <<-SQL
      SELECT a.*,
             COUNT(DISTINCT ca.case_id) as case_count
      FROM accusation a
      LEFT JOIN caseAccusation ca ON a.accusation_code = ca.accusation_code
      GROUP BY a.accusation_code
      ORDER BY a.accusation_code
    SQL

    execute_query(sql)
  end

  def self.find_by_code(accusation_code)
    sql = "SELECT * FROM accusation WHERE accusation_code = :code LIMIT 1"
    result = execute_query(sql, { code: accusation_code })
    result.first
  end

  def self.create(attributes)
    sql = <<-SQL
      INSERT INTO accusation (accusation_code, description)
      VALUES (:accusation_code, :description)
    SQL

    execute_command(sql, {
      accusation_code: attributes[:accusation_code],
      description: attributes[:description]
    })
  end

  def self.update(accusation_code, attributes)
    sql = <<-SQL
      UPDATE accusation
      SET description = :description
      WHERE accusation_code = :accusation_code
    SQL

    execute_command(sql, {
      accusation_code: accusation_code,
      description: attributes[:description]
    })
  end

  def self.delete(accusation_code)
    sql = "DELETE FROM accusation WHERE accusation_code = :code"
    execute_command(sql, { code: accusation_code })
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
end