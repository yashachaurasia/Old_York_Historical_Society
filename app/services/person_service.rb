class PersonService < ApplicationService

  # Enhanced find_by_id with calculated age
  def self.find_by_id_with_stats(person_id)
    # Get basic person data
    person = find_by_id(person_id)
    return nil unless person
    
    # Enhance with stored function data
    person['calculated_age'] = StoredProcedureService.get_person_age(person['date_of_birth'])
    person['total_case_count'] = StoredProcedureService.get_person_case_count(person_id)
    person['defendant_case_count'] = StoredProcedureService.get_person_case_count(person_id, 'defendant')
    person['total_court_fees'] = StoredProcedureService.calculate_total_court_fees(person_id)
    
    person
  end
  
  # Get person with complete history using stored procedure
  def self.find_by_id_with_history(person_id)
    person = find_by_id(person_id)
    return nil unless person
    
    person['case_history'] = StoredProcedureService.get_person_history(person_id)
    person
  end

  # Find all persons with optional filters
  def self.find_all(filters = {})
    sql = <<-SQL
      SELECT p.*
      FROM person p
      WHERE 1=1
    SQL

    params = {}

    # Deceased filter: 'true' / 'false'
    if filters[:deceased].present?
      sql += " AND p.deceased = :deceased"
      params[:deceased] = (filters[:deceased] == 'true' || filters[:deceased] == true)
    end

    if filters[:state].present?
      sql += " AND p.state = :state"
      params[:state] = filters[:state]
    end

    # NEW: city partial match
    if filters[:city].present?
      sql += " AND p.city LIKE :city"
      params[:city] = "%#{filters[:city]}%"
    end

    if filters[:search].present?
      sql += " AND (p.first_name LIKE :search OR p.last_name LIKE :search)"
      params[:search] = "%#{filters[:search]}%"
    end

    # Active filter
    if filters[:active].present?
      sql += " AND p.active = :active"
      params[:active] = (filters[:active] == 'true' || filters[:active] == true)
    end

    sql += " ORDER BY p.active DESC, p.last_name, p.first_name"

    # Pagination (direct integer interpolation to avoid quoting)
    if filters[:limit].present?
      limit_value = filters[:limit].to_i
      sql += " LIMIT #{limit_value}"
      
      if filters[:offset].present?
        offset_value = filters[:offset].to_i
        sql += " OFFSET #{offset_value}"
      end
    end

    results = execute_query(sql, params)
    
    # Convert MySQL TINYINT to Ruby boolean for all results
    results.each do |person|
      person['active']   = person['active']   == 1 || person['active']   == true
      person['deceased'] = person['deceased'] == 1 || person['deceased'] == true
    end
    
    results
  end

  # Add distinct_states for dropdown
  def self.distinct_states
    sql = <<-SQL
      SELECT DISTINCT state
      FROM person
      WHERE state IS NOT NULL
        AND state <> 'UNKNOWN'
      ORDER BY state
    SQL

    execute_query(sql, {}).map { |row| row['state'] }
  end

  # Find person by ID
  def self.find_by_id(person_id)
    sql = <<-SQL
      SELECT p.*
      FROM person p
      WHERE p.person_id = :person_id
      LIMIT 1
    SQL

    result = execute_query(sql, { person_id: person_id })
    person = result.first

    # Convert MySQL TINYINT to Ruby boolean
    if person
      person['active'] = person['active'] == 1 || person['active'] == true
      person['deceased'] = person['deceased'] == 1 || person['deceased'] == true
    end

    person
  end

  # Create person with relationships
  def self.create_with_relationships(attributes)
    with_transaction do
      # Create the person record
      person_id = create(attributes)
      
      # Create relationships if provided
      if attributes[:relationships].present? && attributes[:relationships].any?
        create_relationships(person_id, attributes[:relationships])
      end
      
      person_id
    end
  end

  # Create new person
  def self.create(attributes)
    sql = <<-SQL
      INSERT INTO person (
        first_name, middle_name, last_name, suffix, title, alias,
        original_text, age, date_of_birth, street, unit, city,
        county, state, zip, deceased, date_of_death, active
      ) VALUES (
        :first_name, :middle_name, :last_name, :suffix, :title, :alias,
        :original_text, :age, :date_of_birth, :street, :unit, :city,
        :county, :state, :zip, :deceased, :date_of_death, :active
      )
    SQL

    execute_command(sql, sanitize_person_attributes(attributes))
    # Get last inserted ID
    last_id_result = execute_query("SELECT LAST_INSERT_ID() as id")
    last_id_result.first['id']
  end

  # Update person with relationships
  def self.update_with_relationships(person_id, attributes)
    with_transaction do
      # Update the person record
      update(person_id, attributes)
      
      # Delete existing relationships
      delete_relationships(person_id)
      
      # Create new relationships if provided
      if attributes[:relationships].present? && attributes[:relationships].any?
        create_relationships(person_id, attributes[:relationships])
      end
    end
  end

  # Update person
  def self.update(person_id, attributes)
    sql = <<-SQL
      UPDATE person
      SET first_name = :first_name,
          middle_name = :middle_name,
          last_name = :last_name,
          suffix = :suffix,
          title = :title,
          alias = :alias,
          original_text = :original_text,
          age = :age,
          date_of_birth = :date_of_birth,
          street = :street,
          unit = :unit,
          city = :city,
          county = :county,
          state = :state,
          zip = :zip,
          deceased = :deceased,
          date_of_death = :date_of_death,
          active = :active
      WHERE person_id = :person_id
    SQL

    params = sanitize_person_attributes(attributes).merge(person_id: person_id)
    execute_command(sql, params)
  end

  # Delete person
  def self.delete(person_id)
    with_transaction do
      # Delete relationships first (foreign key constraint)
      delete_relationships(person_id)
      
      # Delete the person
      sql = "DELETE FROM person WHERE person_id = :person_id"
      execute_command(sql, { person_id: person_id })
    end
  end

  # Soft delete - mark as inactive
  def self.deactivate(person_id)
    sql = "UPDATE person SET active = FALSE WHERE person_id = :person_id"
    execute_command(sql, { person_id: person_id })
  end

  # Reactivate
  def self.activate(person_id)
    sql = "UPDATE person SET active = TRUE WHERE person_id = :person_id"
    execute_command(sql, { person_id: person_id })
  end

  # Get only active people (for dropdowns in forms)
  def self.find_active
    sql = <<-SQL
      SELECT p.*
      FROM person p
      WHERE p.active = TRUE
      ORDER BY p.last_name, p.first_name
    SQL

    execute_query(sql, {})
  end

  # Get person's case participations
  def self.get_participations(person_id)
    sql = <<-SQL
      SELECT 
        p.case_id,
        p.participant_type,
        p.proxy,
        cc.case_created_date,
        c.name as court_name,
        c.city as court_city,
        c.state as court_state
      FROM participation p
      INNER JOIN courtCase cc ON p.case_id = cc.case_id
      INNER JOIN court c ON cc.court_id = c.court_id
      WHERE p.person_id = :person_id
      ORDER BY cc.case_created_date DESC
    SQL

    execute_query(sql, { person_id: person_id })
  end

  private

  def self.sanitize_person_attributes(attrs)
    # Helper: convert blank/nil/empty to 'UNKNOWN'
    normalize_unknown = ->(val) do
      if val.respond_to?(:blank?) ? val.blank? : (val.nil? || val == '')
        'UNKNOWN'
      else
        val.to_s.strip
      end
    end

    # Helper: convert blank to nil
    normalize_nil = ->(val) do
      if val.respond_to?(:blank?) ? val.blank? : (val.nil? || val == '')
        nil
      else
        val
      end
    end

    # Age: normalize to nil or integer
    age_value = normalize_nil.call(attrs[:age])
    age_value = age_value.to_i if age_value

    # Dates: normalize blank to nil
    dob_value = normalize_nil.call(attrs[:date_of_birth])
    dod_value = normalize_nil.call(attrs[:date_of_death])

    # Fields with default 'UNKNOWN'
    first_name  = normalize_unknown.call(attrs[:first_name])
    middle_name = normalize_unknown.call(attrs[:middle_name])
    last_name   = normalize_unknown.call(attrs[:last_name])
    street      = normalize_unknown.call(attrs[:street])
    unit        = normalize_unknown.call(attrs[:unit])
    city        = normalize_unknown.call(attrs[:city])
    county      = normalize_unknown.call(attrs[:county])
    state_value = normalize_unknown.call(attrs[:state])
    zip_value   = normalize_unknown.call(attrs[:zip])

    # Fields with default 'NA'
    suffix_value = attrs[:suffix]
    suffix_value = 'NA' if suffix_value.respond_to?(:blank?) ? suffix_value.blank? : (suffix_value.nil? || suffix_value == '')
    
    title_value = attrs[:title]
    title_value = 'NA' if title_value.respond_to?(:blank?) ? title_value.blank? : (title_value.nil? || title_value == '')
    
    alias_value = attrs[:alias]
    alias_value = 'NA' if alias_value.respond_to?(:blank?) ? alias_value.blank? : (alias_value.nil? || alias_value == '')

    {
      first_name:    first_name,
      middle_name:   middle_name,
      last_name:     last_name,
      suffix:        suffix_value,
      title:         title_value,
      alias:         alias_value,
      original_text: normalize_nil.call(attrs[:original_text]),
      age:           age_value,
      date_of_birth: dob_value,
      street:        street,
      unit:          unit,
      city:          city,
      county:        county,
      state:         state_value,
      zip:           zip_value,
      deceased:      attrs[:deceased].nil? ? true : attrs[:deceased],
      date_of_death: dod_value,
      active:        attrs[:active].nil? ? true : attrs[:active]
    }
  end

  # Create relationship records
  def self.create_relationships(person_id, relationships)
    relationships.each do |rel|
      next unless rel[:related_to].present?
      
      sql = <<-SQL
        INSERT INTO relationship (related_id, related_to, relation)
        VALUES (:related_id, :related_to, :relation)
      SQL
      
      execute_command(sql, {
        related_id: person_id,
        related_to: rel[:related_to],
        relation: rel[:relation]
      })
    end
  end

  # Delete all relationships for a person
  def self.delete_relationships(person_id)
    sql = <<-SQL
      DELETE FROM relationship
      WHERE related_id = :person_id OR related_to = :person_id
    SQL
    
    execute_command(sql, { person_id: person_id })
  end

  # Advanced search with filters - optimized SQL query for relationship picker
  def self.search_for_relationships(filters = {})
    sql = <<-SQL
      SELECT 
        p.person_id as id,
        CONCAT(p.first_name, ' ', p.last_name) as full_name,
        p.first_name,
        p.last_name,
        p.city,
        p.state,
        p.date_of_birth,
        p.age,
        p.deceased
      FROM person p
      WHERE p.active = TRUE
    SQL

    params = {}
    conditions = []

    # Search term - searches in first name, last name, or full name
    if filters[:search].present? && filters[:search].to_s.strip.length > 0
      search_term = "%#{filters[:search].to_s.strip}%"
      conditions << "(p.first_name LIKE :search OR p.last_name LIKE :search OR CONCAT(p.first_name, ' ', p.last_name) LIKE :search)"
      params[:search] = search_term
    end

    # State filter - exact match, case-insensitive
    if filters[:state].present? && filters[:state].to_s.strip.length > 0
      conditions << "UPPER(p.state) = :state"
      params[:state] = filters[:state].to_s.strip.upcase
    end

    # City filter - partial match, case-insensitive
    if filters[:city].present? && filters[:city].to_s.strip.length > 0
      conditions << "p.city LIKE :city"
      params[:city] = "%#{filters[:city].to_s.strip}%"
    end

    # Exclude specific person (don't show the person we're adding relationships for)
    if filters[:exclude_person_id].present?
      conditions << "p.person_id != :exclude_person_id"
      params[:exclude_person_id] = filters[:exclude_person_id]
    end

    # Add all conditions to SQL
    if conditions.any?
      sql += " AND #{conditions.join(' AND ')}"
    end

    # Order by relevance and name
    sql += " ORDER BY "
    
    # If there's a search term, put exact matches first
    if filters[:search].present?
      sql += "CASE 
                WHEN LOWER(CONCAT(p.first_name, ' ', p.last_name)) = LOWER(:search_exact) THEN 0
                WHEN LOWER(p.first_name) = LOWER(:search_exact) THEN 1
                WHEN LOWER(p.last_name) = LOWER(:search_exact) THEN 2
                ELSE 3
              END,
              "
      params[:search_exact] = filters[:search].to_s.strip
    end
    
    sql += "p.last_name, p.first_name"

    # Limit results for performance
    limit = filters[:limit] || 100
    sql += " LIMIT #{limit.to_i}"

    results = execute_query(sql, params)
    
    # Convert date_of_birth to formatted string and booleans
    results.map do |person|
      person['date_of_birth'] = person['date_of_birth']&.strftime('%Y-%m-%d') if person['date_of_birth']
      person['active'] = person['active'] == 1 || person['active'] == true
      person['deceased'] = person['deceased'] == 1 || person['deceased'] == true
      person
    end
  end

  # Defendant summary for one person
  def self.defendant_summary(person_id)
    sql = <<-SQL
      SELECT
        COUNT(DISTINCT case_id) AS case_count,
        MIN(case_created_date) AS first_case_date,
        MAX(case_created_date) AS last_case_date,
        GROUP_CONCAT(
          DISTINCT d.description
          ORDER BY d.description
          SEPARATOR ', '
        ) AS accusation_types
      FROM case_defendants d
      WHERE d.person_id = :person_id
    SQL

    result = execute_query(sql, { person_id: person_id }).first

    # Map to the key your view expects
    result['total_defendant_cases'] = result['case_count'].to_i if result['case_count']

    result || {}
  end
  
  def self.count_all(filters = {})
    sql = <<-SQL
      SELECT COUNT(*) AS total
      FROM person p
      WHERE 1=1
    SQL

    params = {}

    if filters[:deceased].present?
      sql += " AND p.deceased = :deceased"
      params[:deceased] = filters[:deceased]
    end

    if filters[:state].present?
      sql += " AND p.state = :state"
      params[:state] = filters[:state]
    end

    if filters[:search].present?
      sql += " AND (p.first_name LIKE :search OR p.last_name LIKE :search)"
      params[:search] = "%#{filters[:search]}%"
    end

    if filters[:active].present?
      sql += " AND p.active = :active"
      params[:active] = filters[:active] == 'true' || filters[:active] == true
    end

    result = execute_query(sql, params).first
    (result && result['total'].to_i) || 0
  end
  
end