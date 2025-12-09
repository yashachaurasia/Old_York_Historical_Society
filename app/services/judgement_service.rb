class JudgementService < ApplicationService
  def self.find_all(filters = {})
    sql = <<-SQL
      SELECT j.*, v.name as verdict_name, pu.punishment_code,
             cc.case_created_date, c.name as court_name
      FROM judgement j
      INNER JOIN verdict    v  ON j.verdict_code    = v.verdict_code
      INNER JOIN punishment pu ON j.punishment_code = pu.punishment_code
      INNER JOIN courtCase  cc ON j.case_id         = cc.case_id
      INNER JOIN court      c  ON cc.court_id       = c.court_id
      WHERE 1=1
    SQL

    params = {}

    if filters[:verdict_code].present?
      sql += " AND j.verdict_code = :verdict_code"
      params[:verdict_code] = filters[:verdict_code]
    end

    if filters[:is_final].present?
      sql += " AND j.is_final = :is_final"
      params[:is_final] = ActiveRecord::Type::Boolean.new.cast(filters[:is_final])
    end

    sql += " ORDER BY j.judgement_date DESC"

    execute_query(sql, params)
  end

  def self.find_by_case_id(case_id)
    sql = <<-SQL
      SELECT j.*,
             v.name      AS verdict_name,
             v.category  AS verdict_category,
             pu.description AS punishment_description,
             pu.punishment_code
      FROM judgement j
      LEFT JOIN verdict    v  ON j.verdict_code    = v.verdict_code
      LEFT JOIN punishment pu ON j.punishment_code = pu.punishment_code
      WHERE j.case_id = :case_id
      LIMIT 1
    SQL

    result = execute_query(sql, { case_id: case_id })
    result.first
  end

  # ======================
  # WRITE METHODS (NEW)
  # ======================

  def self.create(attributes)
    attrs = normalize_attributes(attributes)
    # use judgement_date if present, otherwise today
    date_for_case = attrs[:judgement_date].presence || Date.current

    ActiveRecord::Base.transaction do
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

      execute_command(sql, attrs)

      # only after a successful insert
      update_case_updated_date(attrs[:case_id], date_for_case)
    end
  end

  def self.update(case_id, attributes)
    attrs = normalize_attributes(attributes).merge(case_id: case_id)
    date_for_case = attrs[:judgement_date].presence || Date.current

    ActiveRecord::Base.transaction do
      sql = <<-SQL
        UPDATE judgement
        SET verdict_by          = :verdict_by,
            judgement_date      = :judgement_date,
            is_final            = :is_final,
            verdict_code        = :verdict_code,
            punishment_code     = :punishment_code,
            fine_amount         = :fine_amount,
            bond_paid           = :bond_paid,
            paid_to_complainant = :paid_to_complainant
        WHERE case_id = :case_id
      SQL

      execute_command(sql, attrs)

      # only after a successful update
      update_case_updated_date(case_id, date_for_case)
    end
  end

  def self.delete(case_id)
    sql = "DELETE FROM judgement WHERE case_id = :case_id"
    execute_command(sql, { case_id: case_id })
  end

  private

  def self.normalize_attributes(attributes)
    attrs = attributes.symbolize_keys

    attrs[:verdict_by] ||= 'UNKNOWN'
    attrs[:is_final] = ActiveRecord::Type::Boolean.new.cast(attrs[:is_final])

    [:fine_amount, :bond_paid, :paid_to_complainant].each do |key|
      val = attrs[key]
      attrs[key] = val.present? ? val.to_f : 0.0
    end

    attrs
  end

  def self.update_case_updated_date(case_id, date_value)
    sql = <<-SQL
      UPDATE courtCase
      SET case_updated_date = :date_value
      WHERE case_id = :case_id
    SQL

    execute_command(sql, {
      case_id:    case_id,
      date_value: date_value
    })
  end
end