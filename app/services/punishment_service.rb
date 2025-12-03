class PunishmentService < ApplicationService
  def self.find_all
    sql = <<-SQL
      SELECT p.*,
             COUNT(DISTINCT j.case_id) as judgement_count
      FROM punishment p
      LEFT JOIN judgement j ON p.punishment_code = j.punishment_code
      GROUP BY p.punishment_code
      ORDER BY p.punishment_code
    SQL

    execute_query(sql)
  end

  def self.find_by_code(punishment_code)
    sql = "SELECT * FROM punishment WHERE punishment_code = :code LIMIT 1"
    result = execute_query(sql, { code: punishment_code })
    result.first
  end

  def self.create(attributes)
    sql = <<-SQL
      INSERT INTO punishment (punishment_code, description, fine_amount)
      VALUES (:punishment_code, :description, :fine_amount)
    SQL

    execute_command(sql, {
      punishment_code: attributes[:punishment_code],
      description: attributes[:description],
      fine_amount: attributes[:fine_amount]
    })
  end

  def self.update(punishment_code, attributes)
    sql = <<-SQL
      UPDATE punishment
      SET description = :description,
          fine_amount = :fine_amount
      WHERE punishment_code = :punishment_code
    SQL

    execute_command(sql, {
      punishment_code: punishment_code,
      description: attributes[:description],
      fine_amount: attributes[:fine_amount]
    })
  end

  def self.delete(punishment_code)
    sql = "DELETE FROM punishment WHERE punishment_code = :code"
    execute_command(sql, { code: punishment_code })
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