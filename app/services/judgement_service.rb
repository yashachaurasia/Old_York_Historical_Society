class JudgementService < ApplicationService
  def self.find_all(filters = {})
    sql = <<-SQL
      SELECT j.*, v.name as verdict_name, pu.punishment_code,
             cc.case_created_date, c.name as court_name
      FROM judgement j
      INNER JOIN verdict v ON j.verdict_code = v.verdict_code
      INNER JOIN punishment pu ON j.punishment_code = pu.punishment_code
      INNER JOIN courtCase cc ON j.case_id = cc.case_id
      INNER JOIN court c ON cc.court_id = c.court_id
      WHERE 1=1
    SQL

    params = {}

    if filters[:verdict_code].present?
      sql += " AND j.verdict_code = :verdict_code"
      params[:verdict_code] = filters[:verdict_code]
    end

    if filters[:is_final].present?
      sql += " AND j.is_final = :is_final"
      params[:is_final] = filters[:is_final]
    end

    sql += " ORDER BY j.judgement_date DESC"

    execute_query(sql, params)
  end

  def self.find_by_case_id(case_id)
    sql = <<-SQL
      SELECT j.*, v.name as verdict_name, v.category as verdict_category,
             pu.description as punishment_description, pu.punishment_code
      FROM judgement j
      LEFT JOIN verdict v ON j.verdict_code = v.verdict_code
      LEFT JOIN punishment pu ON j.punishment_code = pu.punishment_code
      WHERE j.case_id = :case_id
      LIMIT 1
    SQL

    result = execute_query(sql, { case_id: case_id })
    result.first
  end

  def self.create(attributes)
    sql = <<-SQL
      INSERT INTO judgement (
        case_id, verdict_by, judgement_date, is_final,
        verdict_code, punishment_code, fine_amount,
        bond_paid, paid_to_complainant
      ) VALUES (
        :case_id, :verdict_by, :judgement_date, :is_final,
        :verdict_code, :punishment_code, :fine_amount,
        :bond_paid, :paid_to_complainant
      )
    SQL

    execute_command(sql, {
      case_id: attributes[:case_id],
      verdict_by: attributes[:verdict_by] || 'UNKNOWN',
      judgement_date: attributes[:judgement_date],
      is_final: attributes[:is_final] || false,
      verdict_code: attributes[:verdict_code],
      punishment_code: attributes[:punishment_code],
      fine_amount: attributes[:fine_amount] || 0.00,
      bond_paid: attributes[:bond_paid] || 0.00,
      paid_to_complainant: attributes[:paid_to_complainant] || 0.00
    })
  end

  def self.update(case_id, attributes)
    sql = <<-SQL
      UPDATE judgement
      SET verdict_by = :verdict_by,
          judgement_date = :judgement_date,
          is_final = :is_final,
          verdict_code = :verdict_code,
          punishment_code = :punishment_code,
          fine_amount = :fine_amount,
          bond_paid = :bond_paid,
          paid_to_complainant = :paid_to_complainant
      WHERE case_id = :case_id
    SQL

    execute_command(sql, {
      case_id: case_id,
      verdict_by: attributes[:verdict_by],
      judgement_date: attributes[:judgement_date],
      is_final: attributes[:is_final],
      verdict_code: attributes[:verdict_code],
      punishment_code: attributes[:punishment_code],
      fine_amount: attributes[:fine_amount],
      bond_paid: attributes[:bond_paid],
      paid_to_complainant: attributes[:paid_to_complainant]
    })
  end

  def self.delete(case_id)
    sql = "DELETE FROM judgement WHERE case_id = :case_id"
    execute_command(sql, { case_id: case_id })
  end
end