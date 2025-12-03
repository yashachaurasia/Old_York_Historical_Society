class CourtCaseService < ApplicationService
  def self.find_all(filters = {})
    sql = <<-SQL
      SELECT cc.*,
             c.name as court_name,
             COUNT(DISTINCT p.person_id) as participant_count
      FROM courtCase cc
      INNER JOIN court c ON cc.court_id = c.court_id
      LEFT JOIN participation p ON cc.case_id = p.case_id
      WHERE 1=1
    SQL

    params = {}

    if filters[:court_id].present?
      sql += " AND cc.court_id = :court_id"
      params[:court_id] = filters[:court_id]
    end

    if filters[:date_from].present?
      sql += " AND cc.case_created_date >= :date_from"
      params[:date_from] = filters[:date_from]
    end

    if filters[:date_to].present?
      sql += " AND cc.case_created_date <= :date_to"
      params[:date_to] = filters[:date_to]
    end

    sql += " GROUP BY cc.case_id ORDER BY cc.case_created_date DESC"

    execute_query(sql, params)
  end

  def self.find_by_id(case_id)
    sql = <<-SQL
      SELECT cc.*, c.name as court_name, c.city as court_city, c.state as court_state
      FROM courtCase cc
      INNER JOIN court c ON cc.court_id = c.court_id
      WHERE cc.case_id = :case_id
      LIMIT 1
    SQL

    result = execute_query(sql, { case_id: case_id })
    result.first
  end

  def self.create(attributes)
    sql = <<-SQL
      INSERT INTO courtCase (court_id, case_created_date, court_fees)
      VALUES (:court_id, :case_created_date, :court_fees)
    SQL

    with_transaction do
      execute_command(sql, {
        court_id: attributes[:court_id],
        case_created_date: attributes[:case_created_date] || Date.current,
        court_fees: attributes[:court_fees] || 0.00
      })
      last_id_result = execute_query("SELECT LAST_INSERT_ID() as id")
      last_id_result.first['id']
    end
  end

  def self.update(case_id, attributes)
    sql = <<-SQL
      UPDATE courtCase
      SET court_id = :court_id,
          case_created_date = :case_created_date,
          court_fees = :court_fees
      WHERE case_id = :case_id
    SQL

    execute_command(sql, {
      case_id: case_id,
      court_id: attributes[:court_id],
      case_created_date: attributes[:case_created_date],
      court_fees: attributes[:court_fees]
    })
  end

  def self.delete(case_id)
    sql = "DELETE FROM courtCase WHERE case_id = :case_id"
    execute_command(sql, { case_id: case_id })
  end

  def self.get_participations(case_id)
    sql = <<-SQL
      SELECT p.*, per.first_name, per.middle_name, per.last_name
      FROM participation p
      INNER JOIN person per ON p.person_id = per.person_id
      WHERE p.case_id = :case_id
      ORDER BY p.participant_type
    SQL

    execute_query(sql, { case_id: case_id })
  end

  def self.get_accusations(case_id)
    sql = <<-SQL
      SELECT ca.*, a.description
      FROM caseAccusation ca
      INNER JOIN accusation a ON ca.accusation_code = a.accusation_code
      WHERE ca.case_id = :case_id
    SQL

    execute_query(sql, { case_id: case_id })
  end

  def self.get_citations(case_id)
    sql = <<-SQL
      SELECT cc.*, c.description
      FROM caseCitation cc
      INNER JOIN citation c ON cc.citation_code = c.citation_code
      WHERE cc.case_id = :case_id
    SQL

    execute_query(sql, { case_id: case_id })
  end

  def self.get_judgement(case_id)
    sql = <<-SQL
      SELECT j.*, v.name as verdict_name, v.category as verdict_category,
             pu.description as punishment_description
      FROM judgement j
      LEFT JOIN verdict v ON j.verdict_code = v.verdict_code
      LEFT JOIN punishment pu ON j.punishment_code = pu.punishment_code
      WHERE j.case_id = :case_id
      LIMIT 1
    SQL

    result = execute_query(sql, { case_id: case_id })
    result.first
  end
end 