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

  # ========================================
  # SEARCH METHODS FOR ADDING PARTICIPANTS
  # ========================================

  # Advanced search for available people to add as participants
  # Excludes people already participating in this case
  def self.search_available_people(case_id, filters = {})
    sql = <<-SQL
      SELECT 
        p.person_id as id,
        p.title,
        p.first_name,
        p.last_name,
        p.middle_name,
        p.suffix,
        p.alias,
        CONCAT(
          COALESCE(NULLIF(p.title, 'NA'), ''), ' ',
          p.first_name, ' ',
          COALESCE(NULLIF(p.middle_name, 'UNKNOWN'), ''), ' ',
          p.last_name, ' ',
          COALESCE(NULLIF(p.suffix, 'NA'), '')
        ) as full_name,
        p.street,
        p.unit,
        p.city,
        p.county,
        p.state,
        p.zip,
        p.date_of_birth,
        p.age,
        p.deceased,
        p.date_of_death,
        COUNT(DISTINCT other_part.case_id) as total_cases,
        GROUP_CONCAT(DISTINCT other_part.participant_type ORDER BY other_part.participant_type SEPARATOR ', ') as other_case_roles,
        GROUP_CONCAT(DISTINCT c.name ORDER BY c.name SEPARATOR ' | ') as court_names
      FROM person p
      LEFT JOIN participation other_part ON p.person_id = other_part.person_id AND other_part.case_id != :exclude_case_id
      LEFT JOIN courtCase cc ON other_part.case_id = cc.case_id
      LEFT JOIN court c ON cc.court_id = c.court_id
      WHERE p.active = TRUE
        AND p.person_id NOT IN (
          SELECT person_id 
          FROM participation 
          WHERE case_id = :exclude_case_id
        )
    SQL

    params = { exclude_case_id: case_id }
    conditions = []

    # SEARCH 1: By name
    if filters[:name].present? && filters[:name].to_s.strip.length > 0
      search_term = "%#{filters[:name].to_s.strip}%"
      conditions << "(p.first_name LIKE :name_search OR p.last_name LIKE :name_search OR CONCAT(p.first_name, ' ', p.last_name) LIKE :name_search)"
      params[:name_search] = search_term
    end

    # SEARCH 2: By state
    if filters[:state].present? && filters[:state].to_s.strip.length > 0
      conditions << "UPPER(p.state) = :state"
      params[:state] = filters[:state].to_s.strip.upcase
    end

    # SEARCH 3: By city
    if filters[:city].present? && filters[:city].to_s.strip.length > 0
      conditions << "p.city LIKE :city"
      params[:city] = "%#{filters[:city].to_s.strip}%"
    end

    # SEARCH 4: By deceased status
    if filters[:deceased].present?
      conditions << "p.deceased = :deceased"
      params[:deceased] = filters[:deceased] == 'true' || filters[:deceased] == true
    end

    if conditions.any?
      sql += " AND #{conditions.join(' AND ')}"
    end

    # GROUP BY for aggregations
    sql += " GROUP BY p.person_id"

    # ORDER BY relevance
    sql += " ORDER BY "
    
    if filters[:name].present?
      sql += "CASE 
                WHEN LOWER(CONCAT(p.first_name, ' ', p.last_name)) = LOWER(:exact_name) THEN 0
                WHEN LOWER(p.first_name) = LOWER(:exact_name) THEN 1
                WHEN LOWER(p.last_name) = LOWER(:exact_name) THEN 2
                ELSE 3
              END,
              "
      params[:exact_name] = filters[:name].to_s.strip
    end
    
    sql += "p.last_name, p.first_name"

    # Limit results
    limit = filters[:limit] || 50
    sql += " LIMIT #{limit.to_i}"

    results = execute_query(sql, params)
    
    # Format results
    results.map do |person|
      person['date_of_birth'] = person['date_of_birth']&.strftime('%Y-%m-%d') if person['date_of_birth']
      person['date_of_death'] = person['date_of_death']&.strftime('%Y-%m-%d') if person['date_of_death']
      person['active'] = person['active'] == 1 || person['active'] == true
      person['deceased'] = person['deceased'] == 1 || person['deceased'] == true
      person['total_cases'] = person['total_cases']&.to_i || 0
      person['full_name'] = person['full_name'].gsub(/\s+/, ' ').strip if person['full_name']
      person
    end
  end

  # Quick search - just name
  def self.quick_search(case_id, query)
    search_available_people(case_id, { name: query, limit: 20 })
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