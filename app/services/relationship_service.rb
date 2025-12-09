class RelationshipService < ApplicationService

  # Find all relationships with optional filters
  def self.find_all(filters = {})
    sql = <<-SQL
      SELECT r.*,
             CONCAT(p1.first_name, ' ', p1.last_name) as person1_name,
             CONCAT(p2.first_name, ' ', p2.last_name) as person2_name,
             p1.first_name as person1_first_name,
             p1.last_name as person1_last_name,
             p2.first_name as person2_first_name,
             p2.last_name as person2_last_name,
             p1.city as person1_city,
             p1.state as person1_state,
             p2.city as person2_city,
             p2.state as person2_state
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

    if filters[:related_id].present?
      sql += " AND r.related_id = :related_id"
      params[:related_id] = filters[:related_id]
    end

    if filters[:related_to].present?
      sql += " AND r.related_to = :related_to"
      params[:related_to] = filters[:related_to]
    end

    if filters[:relation].present?
      sql += " AND r.relation = :relation"
      params[:relation] = filters[:relation]
    end

    # NEW: free-text search on names and locations
    if filters[:search].present?
      sql += <<-SQL
        AND (
          p1.first_name LIKE :search OR p1.last_name LIKE :search OR
          p2.first_name LIKE :search OR p2.last_name LIKE :search OR
          CONCAT(p1.first_name, ' ', p1.last_name) LIKE :search OR
          CONCAT(p2.first_name, ' ', p2.last_name) LIKE :search OR
          p1.city LIKE :search OR p1.state LIKE :search OR
          p2.city LIKE :search OR p2.state LIKE :search
        )
      SQL
      params[:search] = "%#{filters[:search]}%"
    end

    sql += " ORDER BY p1.last_name, p1.first_name, p2.last_name, p2.first_name"
    
    # Pagination (direct integer interpolation to avoid quoting)
    if filters[:limit].present?
      limit_value = filters[:limit].to_i
      sql += " LIMIT #{limit_value}"
      
      if filters[:offset].present?
        offset_value = filters[:offset].to_i
        sql += " OFFSET #{offset_value}"
      end
    end

    execute_query(sql, params)
  end

  # NEW: count for pagination (filtered total)
  def self.count_all(filters = {})
    sql = <<-SQL
      SELECT COUNT(*) AS count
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

    if filters[:related_id].present?
      sql += " AND r.related_id = :related_id"
      params[:related_id] = filters[:related_id]
    end

    if filters[:related_to].present?
      sql += " AND r.related_to = :related_to"
      params[:related_to] = filters[:related_to]
    end

    if filters[:relation].present?
      sql += " AND r.relation = :relation"
      params[:relation] = filters[:relation]
    end

    if filters[:search].present?
      sql += <<-SQL
        AND (
          p1.first_name LIKE :search OR p1.last_name LIKE :search OR
          p2.first_name LIKE :search OR p2.last_name LIKE :search OR
          CONCAT(p1.first_name, ' ', p1.last_name) LIKE :search OR
          CONCAT(p2.first_name, ' ', p2.last_name) LIKE :search OR
          p1.city LIKE :search OR p1.state LIKE :search OR
          p2.city LIKE :search OR p2.state LIKE :search
        )
      SQL
      params[:search] = "%#{filters[:search]}%"
    end

    result = execute_query(sql, params)
    result.first['count'].to_i
  end

  # Find a specific relationship by composite key
  def self.find_by_composite_key(related_id, related_to)
    sql = <<-SQL
      SELECT r.*,
             CONCAT(p1.first_name, ' ', p1.last_name) as person1_name,
             CONCAT(p2.first_name, ' ', p2.last_name) as person2_name,
             p1.first_name as person1_first_name,
             p1.last_name as person1_last_name,
             p2.first_name as person2_first_name,
             p2.last_name as person2_last_name,
             p1.city as person1_city,
             p1.state as person1_state,
             p2.city as person2_city,
             p2.state as person2_state
      FROM relationship r
      INNER JOIN person p1 ON r.related_id = p1.person_id
      INNER JOIN person p2 ON r.related_to = p2.person_id
      WHERE r.related_id = :related_id AND r.related_to = :related_to
      LIMIT 1
    SQL

    result = execute_query(sql, { related_id: related_id, related_to: related_to })
    result.first
  end

  # Find relationships for a specific person (outgoing only)
  def self.find_for_person(person_id)
    sql = <<-SQL
      SELECT r.*,
             CONCAT(p.first_name, ' ', p.last_name) as related_person_name,
             p.first_name as related_first_name,
             p.last_name as related_last_name,
             p.city as related_city,
             p.state as related_state,
             p.date_of_birth as related_date_of_birth
      FROM relationship r
      INNER JOIN person p ON r.related_to = p.person_id
      WHERE r.related_id = :person_id
      ORDER BY p.last_name, p.first_name
    SQL

    execute_query(sql, { person_id: person_id })
  end

  # ========================================
  # SEARCH METHODS FOR ADDING RELATIONSHIPS
  # ========================================

  # Advanced search specifically for adding relationships
  # Excludes: self, already related people, inactive people
  # Includes: full person details and court case information
  def self.search_available_people(person_id, filters = {})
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
        COUNT(DISTINCT part.case_id) as total_cases,
        GROUP_CONCAT(DISTINCT part.participant_type ORDER BY part.participant_type SEPARATOR ', ') as case_roles,
        GROUP_CONCAT(DISTINCT c.name ORDER BY c.name SEPARATOR ' | ') as court_names,
        GROUP_CONCAT(DISTINCT CONCAT(cc.case_id, ':', DATE_FORMAT(cc.case_created_date, '%Y-%m-%d')) ORDER BY cc.case_created_date DESC SEPARATOR ' | ') as case_dates,
        GROUP_CONCAT(DISTINCT v.name ORDER BY v.name SEPARATOR ', ') as verdicts,
        GROUP_CONCAT(DISTINCT acc.description ORDER BY acc.description SEPARATOR ', ') as accusations
      FROM person p
      LEFT JOIN participation part ON p.person_id = part.person_id
      LEFT JOIN courtCase cc ON part.case_id = cc.case_id
      LEFT JOIN court c ON cc.court_id = c.court_id
      LEFT JOIN judgement j ON cc.case_id = j.case_id
      LEFT JOIN verdict v ON j.verdict_code = v.verdict_code
      LEFT JOIN caseAccusation ca ON cc.case_id = ca.case_id
      LEFT JOIN accusation acc ON ca.accusation_code = acc.accusation_code
      WHERE p.active = TRUE
        AND p.person_id != :exclude_person_id
        AND p.person_id NOT IN (
          SELECT related_to 
          FROM relationship 
          WHERE related_id = :exclude_person_id
        )
    SQL

    params = { exclude_person_id: person_id }
    conditions = []

    # SEARCH 1: By name (first, last, or full name)
    if filters[:name].present? && filters[:name].to_s.strip.length > 0
      search_term = "%#{filters[:name].to_s.strip}%"
      conditions << "(p.first_name LIKE :name_search OR p.last_name LIKE :name_search OR CONCAT(p.first_name, ' ', p.last_name) LIKE :name_search)"
      params[:name_search] = search_term
    end

    # SEARCH 2: By state (exact match)
    if filters[:state].present? && filters[:state].to_s.strip.length > 0
      conditions << "UPPER(p.state) = :state"
      params[:state] = filters[:state].to_s.strip.upcase
    end

    # SEARCH 3: By city (partial match)
    if filters[:city].present? && filters[:city].to_s.strip.length > 0
      conditions << "p.city LIKE :city"
      params[:city] = "%#{filters[:city].to_s.strip}%"
    end

    # SEARCH 4: By age range
    if filters[:min_age].present?
      conditions << "p.age >= :min_age"
      params[:min_age] = filters[:min_age].to_i
    end

    if filters[:max_age].present?
      conditions << "p.age <= :max_age"
      params[:max_age] = filters[:max_age].to_i
    end

    # SEARCH 5: By deceased status
    if filters[:deceased].present?
      conditions << "p.deceased = :deceased"
      params[:deceased] = filters[:deceased] == 'true' || filters[:deceased] == true
    end

    # SEARCH 6: By date of birth range
    if filters[:birth_year].present?
      conditions << "YEAR(p.date_of_birth) = :birth_year"
      params[:birth_year] = filters[:birth_year].to_i
    end

    # Add all conditions
    if conditions.any?
      sql += " AND #{conditions.join(' AND ')}"
    end

    # GROUP BY for aggregations
    sql += " GROUP BY p.person_id"

    # ORDER BY relevance
    sql += " ORDER BY "
    
    # Exact name matches first
    if filters[:name].present?
      sql += "CASE 
                WHEN LOWER(CONCAT(p.first_name, ' ', p.last_name)) = LOWER(:exact_name) THEN 0
                WHEN LOWER(p.first_name) = LOWER(:exact_name) THEN 1
                WHEN LOWER(p.last_name) = LOWER(:exact_name) THEN 2
                WHEN LOWER(p.first_name) LIKE CONCAT(LOWER(:exact_name), '%') THEN 3
                WHEN LOWER(p.last_name) LIKE CONCAT(LOWER(:exact_name), '%') THEN 4
                ELSE 5
              END,
              "
      params[:exact_name] = filters[:name].to_s.strip
    end
    
    # Then by last name, first name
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
      
      # Clean up full_name by removing extra spaces
      person['full_name'] = person['full_name'].gsub(/\s+/, ' ').strip if person['full_name']
      
      person
    end
  end

  # Quick search - just name
  def self.quick_search(person_id, query)
    search_available_people(person_id, { name: query, limit: 20 })
  end

  # Location-based search
  def self.search_by_location(person_id, state:, city: nil)
    filters = { state: state, limit: 100 }
    filters[:city] = city if city.present?
    search_available_people(person_id, filters)
  end

  # Search by age group
  def self.search_by_age_group(person_id, min_age: nil, max_age: nil)
    filters = {}
    filters[:min_age] = min_age if min_age.present?
    filters[:max_age] = max_age if max_age.present?
    search_available_people(person_id, filters)
  end

  # Search living relatives (for family tree)
  def self.search_living_people(person_id, query: nil)
    filters = { deceased: false }
    filters[:name] = query if query.present?
    search_available_people(person_id, filters)
  end

  # Search deceased people (for historical records)
  def self.search_deceased_people(person_id, query: nil)
    filters = { deceased: true }
    filters[:name] = query if query.present?
    search_available_people(person_id, filters)
  end

  # Combined search - name + location
  def self.advanced_search(person_id, name: nil, state: nil, city: nil, deceased: nil)
    filters = {}
    filters[:name] = name if name.present?
    filters[:state] = state if state.present?
    filters[:city] = city if city.present?
    filters[:deceased] = deceased unless deceased.nil?
    
    search_available_people(person_id, filters)
  end

  # Search statistics - for debugging/testing
  def self.search_stats(person_id)
    sql = <<-SQL
      SELECT 
        COUNT(*) as total_people,
        COUNT(CASE WHEN p.person_id != :person_id THEN 1 END) as excluding_self,
        COUNT(CASE WHEN r.related_to IS NOT NULL THEN 1 END) as already_related,
        COUNT(CASE 
          WHEN p.person_id != :person_id 
          AND r.related_to IS NULL 
          AND p.active = TRUE 
          THEN 1 
        END) as available_for_relationship
      FROM person p
      LEFT JOIN relationship r ON r.related_id = :person_id AND r.related_to = p.person_id
    SQL

    result = execute_query(sql, { person_id: person_id })
    result.first
  end

  # ========================================
  # CRUD METHODS
  # ========================================

  # Create a new relationship
  def self.create(attributes)
    # Validate relation type
    relation = attributes[:relation] || 'UNKNOWN'
    unless valid_relation?(relation)
      raise ArgumentError, "Invalid relation type: #{relation}. Must be one of: #{valid_relations.join(', ')}"
    end

    # Check if relationship already exists
    if exists?(attributes[:related_id], attributes[:related_to])
      raise ArgumentError, "Relationship already exists between person #{attributes[:related_id]} and #{attributes[:related_to]}"
    end

    sql = <<-SQL
      INSERT INTO relationship (related_id, related_to, relation)
      VALUES (:related_id, :related_to, :relation)
    SQL

    execute_command(sql, {
      related_id: attributes[:related_id],
      related_to: attributes[:related_to],
      relation: relation
    })
  end

  # Update a relationship
  def self.update(related_id, related_to, attributes)
    # Validate relation type
    relation = attributes[:relation]
    unless valid_relation?(relation)
      raise ArgumentError, "Invalid relation type: #{relation}"
    end

    sql = <<-SQL
      UPDATE relationship
      SET relation = :relation
      WHERE related_id = :related_id AND related_to = :related_to
    SQL

    execute_command(sql, {
      related_id: related_id,
      related_to: related_to,
      relation: relation
    })
  end

  # Delete a specific relationship
  def self.delete(related_id, related_to)
    sql = "DELETE FROM relationship WHERE related_id = :related_id AND related_to = :related_to"
    execute_command(sql, { related_id: related_id, related_to: related_to })
  end

  # Delete all relationships for a person (both directions)
  def self.delete_all_for_person(person_id)
    sql = <<-SQL
      DELETE FROM relationship
      WHERE related_id = :person_id OR related_to = :person_id
    SQL

    execute_command(sql, { person_id: person_id })
  end

  # Check if a relationship exists
  def self.exists?(related_id, related_to)
    sql = <<-SQL
      SELECT COUNT(*) as count
      FROM relationship
      WHERE related_id = :related_id AND related_to = :related_to
    SQL

    result = execute_query(sql, {
      related_id: related_id,
      related_to: related_to
    })
    
    result.first['count'].to_i > 0
  end

  # ========================================
  # HELPER METHODS
  # ========================================

  # Get bidirectional relationships (both ways)
  def self.find_bidirectional(person_id)
    sql = <<-SQL
      SELECT 
        r.related_id,
        r.related_to,
        r.relation,
        CASE 
          WHEN r.related_id = :person_id THEN CONCAT(p2.first_name, ' ', p2.last_name)
          ELSE CONCAT(p1.first_name, ' ', p1.last_name)
        END as related_person_name,
        CASE 
          WHEN r.related_id = :person_id THEN p2.person_id
          ELSE p1.person_id
        END as other_person_id,
        CASE 
          WHEN r.related_id = :person_id THEN 'outgoing'
          ELSE 'incoming'
        END as direction,
        CASE 
          WHEN r.related_id = :person_id THEN p2.city
          ELSE p1.city
        END as city,
        CASE 
          WHEN r.related_id = :person_id THEN p2.state
          ELSE p1.state
        END as state
      FROM relationship r
      LEFT JOIN person p1 ON r.related_id = p1.person_id
      LEFT JOIN person p2 ON r.related_to = p2.person_id
      WHERE r.related_id = :person_id OR r.related_to = :person_id
      ORDER BY related_person_name
    SQL

    rows = execute_query(sql, { person_id: person_id })

    # Add a display_relation that is reversed for incoming edges
    rows.each do |row|
      row['display_relation'] =
        if row['direction'] == 'outgoing'
          row['relation']
        else
          inverse_relation(row['relation'])
        end
    end

    rows
  end

  # Get relationship statistics for a person
  def self.get_stats(person_id)
    sql = <<-SQL
      SELECT 
        r.relation,
        COUNT(*) as count
      FROM relationship r
      WHERE r.related_id = :person_id
      GROUP BY r.relation
      ORDER BY count DESC
    SQL

    execute_query(sql, { person_id: person_id })
  end

  # Get relationship count for a person
  def self.count_for_person(person_id)
    sql = <<-SQL
      SELECT COUNT(*) as count
      FROM relationship
      WHERE related_id = :person_id OR related_to = :person_id
    SQL

    result = execute_query(sql, { person_id: person_id })
    result.first['count'].to_i
  end

  # Find mutual relationships (where A->B and B->A both exist)
  def self.find_mutual(person_id)
    sql = <<-SQL
      SELECT 
        r1.related_id,
        r1.related_to,
        r1.relation as relation_from,
        r2.relation as relation_to,
        CONCAT(p.first_name, ' ', p.last_name) as related_person_name
      FROM relationship r1
      INNER JOIN relationship r2 
        ON r1.related_id = r2.related_to 
        AND r1.related_to = r2.related_id
      INNER JOIN person p ON r1.related_to = p.person_id
      WHERE r1.related_id = :person_id
      ORDER BY related_person_name
    SQL

    execute_query(sql, { person_id: person_id })
  end

  # Get all people related to this person by specific relation type
  def self.find_by_relation_type(person_id, relation_type)
    sql = <<-SQL
      SELECT 
        r.related_to as person_id,
        CONCAT(p.first_name, ' ', p.last_name) as full_name,
        p.first_name,
        p.last_name,
        p.city,
        p.state,
        p.date_of_birth
      FROM relationship r
      INNER JOIN person p ON r.related_to = p.person_id
      WHERE r.related_id = :person_id
        AND r.relation = :relation
      ORDER BY p.last_name, p.first_name
    SQL

    execute_query(sql, {
      person_id: person_id,
      relation: relation_type
    })
  end

  # Valid relationship types (from CHECK constraint)
  def self.valid_relations
    [
      'spouse', 'parent', 'father', 'mother', 'daughter', 'son',
      'brother', 'sister', 'uncle', 'aunt', 'child', 'sibling',
      'guardian', 'friend', 'dependent', 'family member', 'other',
      'business_partner', 'colleague', 'UNKNOWN'
    ]
  end

  # Validate relation type
  def self.valid_relation?(relation)
    return false if relation.nil?
    valid_relations.include?(relation.to_s.downcase)
  end

  # Get relation display name
  def self.relation_display_name(relation)
    return 'Unknown' if relation.nil? || relation.to_s.blank?
    relation.to_s.split('_').map(&:capitalize).join(' ')
  end

  # Get relation options for select dropdown
  def self.relation_options
    valid_relations.reject { |r| r == 'UNKNOWN' }.map do |relation|
      [relation_display_name(relation), relation]
    end
  end

  def self.inverse_relation(relation)
    return nil if relation.nil?
    case relation.to_s.downcase
    when 'spouse'
      'spouse'
    when 'parent', 'father', 'mother'
      'child'
    when 'child', 'daughter', 'son'
      'parent'
    when 'brother', 'sister', 'sibling'
      'sibling'
    when 'guardian'
      'dependent'
    when 'dependent'
      'guardian'
    when 'friend'
      'friend'
    when 'family member'
      'family member'
    when 'business_partner'
      'business_partner'
    when 'colleague'
      'colleague'
    when 'uncle', 'aunt'
      # we don't have niece/nephew, so fall back to a generic family tie
      'family member'
    else
      relation  # fallback: show it as stored
    end
  end

end