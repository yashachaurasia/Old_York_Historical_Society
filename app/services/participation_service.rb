class ParticipationService < ApplicationService
  def self.find_all(filters = {})
    sql = <<-SQL
      SELECT p.*,
             per.first_name, per.last_name,
             cc.case_created_date,
             c.name as court_name
      FROM participation p
      INNER JOIN person per ON p.person_id = per.person_id
      INNER JOIN courtCase cc ON p.case_id = cc.case_id
      INNER JOIN court c ON cc.court_id = c.court_id
      WHERE 1=1
    SQL

    params = {}

    if filters[:case_id].present?
      sql += " AND p.case_id = :case_id"
      params[:case_id] = filters[:case_id]
    end

    if filters[:person_id].present?
      sql += " AND p.person_id = :person_id"
      params[:person_id] = filters[:person_id]
    end

    if filters[:participant_type].present?
      sql += " AND p.participant_type = :participant_type"
      params[:participant_type] = filters[:participant_type]
    end

    sql += " ORDER BY cc.case_created_date DESC"

    execute_query(sql, params)
  end

  def self.find_by_composite_key(case_id, person_id)
    sql = <<-SQL
      SELECT p.*,
             per.first_name, per.last_name,
             cc.case_created_date,
             c.name as court_name
      FROM participation p
      INNER JOIN person per ON p.person_id = per.person_id
      INNER JOIN courtCase cc ON p.case_id = cc.case_id
      INNER JOIN court c ON cc.court_id = c.court_id
      WHERE p.case_id = :case_id AND p.person_id = :person_id
      LIMIT 1
    SQL

    result = execute_query(sql, { case_id: case_id, person_id: person_id })
    result.first
  end

  def self.create(attributes)
    sql = <<-SQL
      INSERT INTO participation (case_id, person_id, participant_type, proxy)
      VALUES (:case_id, :person_id, :participant_type, :proxy)
    SQL

    execute_command(sql, {
      case_id: attributes[:case_id],
      person_id: attributes[:person_id],
      participant_type: attributes[:participant_type] || 'UNKNOWN',
      proxy: attributes[:proxy] || false
    })
  end

  def self.update(case_id, person_id, attributes)
    sql = <<-SQL
      UPDATE participation
      SET participant_type = :participant_type,
          proxy = :proxy
      WHERE case_id = :case_id AND person_id = :person_id
    SQL

    execute_command(sql, {
      case_id: case_id,
      person_id: person_id,
      participant_type: attributes[:participant_type],
      proxy: attributes[:proxy]
    })
  end

  def self.delete(case_id, person_id)
    sql = "DELETE FROM participation WHERE case_id = :case_id AND person_id = :person_id"
    execute_command(sql, { case_id: case_id, person_id: person_id })
  end
end