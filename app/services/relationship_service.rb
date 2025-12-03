class RelationshipService < ApplicationService
  def self.find_all(filters = {})
    sql = <<-SQL
      SELECT r.*,
             p1.first_name as person1_first_name,
             p1.last_name as person1_last_name,
             p2.first_name as person2_first_name,
             p2.last_name as person2_last_name
      FROM relationship r
      INNER JOIN person p1 ON r.related_id = p1.person_id
      INNER JOIN person p2 ON r.related_to = p2.person_id
      WHERE 1=1
    SQL

    params = {}

    if filters[:person_id].present?
      sql += " AND (r.related_id = :person_id OR r.related_to = :person_id)"
      params[:person_id] = filters[:person_id]
    end

    if filters[:relation].present?
      sql += " AND r.relation = :relation"
      params[:relation] = filters[:relation]
    end

    sql += " ORDER BY p1.last_name, p2.last_name"

    execute_query(sql, params)
  end

  def self.find_by_composite_key(related_id, related_to)
    sql = <<-SQL
      SELECT r.*,
             p1.first_name as person1_first_name,
             p1.last_name as person1_last_name,
             p2.first_name as person2_first_name,
             p2.last_name as person2_last_name
      FROM relationship r
      INNER JOIN person p1 ON r.related_id = p1.person_id
      INNER JOIN person p2 ON r.related_to = p2.person_id
      WHERE r.related_id = :related_id AND r.related_to = :related_to
      LIMIT 1
    SQL

    result = execute_query(sql, { related_id: related_id, related_to: related_to })
    result.first
  end

  def self.create(attributes)
    sql = <<-SQL
      INSERT INTO relationship (related_id, related_to, relation)
      VALUES (:related_id, :related_to, :relation)
    SQL

    execute_command(sql, {
      related_id: attributes[:related_id],
      related_to: attributes[:related_to],
      relation: attributes[:relation] || 'UNKNOWN'
    })
  end

  def self.update(related_id, related_to, attributes)
    sql = <<-SQL
      UPDATE relationship
      SET relation = :relation
      WHERE related_id = :related_id AND related_to = :related_to
    SQL

    execute_command(sql, {
      related_id: related_id,
      related_to: related_to,
      relation: attributes[:relation]
    })
  end

  def self.delete(related_id, related_to)
    sql = "DELETE FROM relationship WHERE related_id = :related_id AND related_to = :related_to"
    execute_command(sql, { related_id: related_id, related_to: related_to })
  end
end