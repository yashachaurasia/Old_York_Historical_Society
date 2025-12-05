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

    # Add active filter
    if filters[:active].present?
      sql += " AND p.active = :active"
      params[:active] = filters[:active] == 'true' || filters[:active] == true
    end

    sql += " ORDER BY p.active DESC, p.last_name, p.first_name"

    results = execute_query(sql, params)
    
    # Convert MySQL TINYINT to Ruby boolean for all results
    results.each do |person|
      person['active'] = person['active'] == 1 || person['active'] == true
    end
    
    results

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
    end

    person
    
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

    with_transaction do
      execute_command(sql, sanitize_person_attributes(attributes))
      # Get last inserted ID
      last_id_result = execute_query("SELECT LAST_INSERT_ID() as id")
      last_id_result.first['id']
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
    sql = "DELETE FROM person WHERE person_id = :person_id"
    execute_command(sql, { person_id: person_id })
  end

  # NEW: Soft delete - mark as inactive
  def self.deactivate(person_id)
    sql = "UPDATE person SET active = FALSE WHERE person_id = :person_id"
    execute_command(sql, { person_id: person_id })
  end

  # NEW: Reactivate
  def self.activate(person_id)
    sql = "UPDATE person SET active = TRUE WHERE person_id = :person_id"
    execute_command(sql, { person_id: person_id })
  end

  # NEW: Get only active people (for dropdowns in forms)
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
    {
      first_name: attrs[:first_name] || 'UNKNOWN',
      middle_name: attrs[:middle_name] || 'UNKNOWN',
      last_name: attrs[:last_name] || 'UNKNOWN',
      suffix: attrs[:suffix] || 'NA',
      title: attrs[:title] || 'NA',
      alias: attrs[:alias] || 'NA',
      original_text: attrs[:original_text],
      age: attrs[:age],
      date_of_birth: attrs[:date_of_birth],
      street: attrs[:street] || 'UNKNOWN',
      unit: attrs[:unit] || 'UNKNOWN',
      city: attrs[:city] || 'UNKNOWN',
      county: attrs[:county] || 'UNKNOWN',
      state: attrs[:state] || 'UNKNOWN',
      zip: attrs[:zip] || 'UNKNOWN',
      deceased: attrs[:deceased].nil? ? true : attrs[:deceased],
      date_of_death: attrs[:date_of_death],
      active: attrs[:active].nil? ? true : attrs[:active]  # Add active field
    }
  end
end