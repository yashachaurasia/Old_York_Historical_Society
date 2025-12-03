class VerdictService < ApplicationService
  def self.find_all
    sql = <<-SQL
      SELECT v.*,
             COUNT(DISTINCT j.case_id) as judgement_count
      FROM verdict v
      LEFT JOIN judgement j ON v.verdict_code = j.verdict_code
      GROUP BY v.verdict_code
      ORDER BY v.verdict_code
    SQL

    execute_query(sql)
  end

  def self.find_by_code(verdict_code)
    sql = "SELECT * FROM verdict WHERE verdict_code = :code LIMIT 1"
    result = execute_query(sql, { code: verdict_code })
    result.first
  end

  def self.create(attributes)
    sql = <<-SQL
      INSERT INTO verdict (verdict_code, name, category)
      VALUES (:verdict_code, :name, :category)
    SQL

    execute_command(sql, {
      verdict_code: attributes[:verdict_code],
      name: attributes[:name] || 'UNKNOWN',
      category: attributes[:category] || 'UNKNOWN'
    })
  end

  def self.update(verdict_code, attributes)
    sql = <<-SQL
      UPDATE verdict
      SET name = :name,
          category = :category
      WHERE verdict_code = :verdict_code
    SQL

    execute_command(sql, {
      verdict_code: verdict_code,
      name: attributes[:name],
      category: attributes[:category]
    })
  end

  def self.delete(verdict_code)
    sql = "DELETE FROM verdict WHERE verdict_code = :code"
    execute_command(sql, { code: verdict_code })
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