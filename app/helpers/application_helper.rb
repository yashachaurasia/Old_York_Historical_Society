module ApplicationHelper

  BLANK_NAME_VALUES = %w[UNKNOWN NA].freeze

  # Build a display name from a person object or hash, omitting blank/UNKNOWN/NA parts.
  # Handles both ActiveRecord objects (respond to methods) and Hash-like objects.
  def person_display_name(person)
    return '' unless person

    if person.respond_to?(:[], false) && !person.respond_to?(:title, false)
      # Hash-like (e.g. raw query result)
      parts = [person['title'], person['first_name'], person['middle_name'],
               person['last_name'], person['suffix']]
    else
      # ActiveRecord object
      parts = []
      parts << person.title  if person.respond_to?(:title)
      parts << person.first_name
      parts << person.middle_name if person.respond_to?(:middle_name)
      parts << person.last_name
      parts << person.suffix if person.respond_to?(:suffix)
    end

    parts.reject { |p| p.blank? || BLANK_NAME_VALUES.include?(p.to_s.strip.upcase) }.join(' ')
  end

  # Display person's age (calculated via stored function)
  def person_age(person_data)
    if person_data['calculated_age']
      person_data['calculated_age']
    elsif person_data['date_of_birth']
      StoredProcedureService.get_person_age(person_data['date_of_birth'])
    else
      'Unknown'
    end
  end

  # Display person's case count
  def person_case_count(person_id, role = nil)
    StoredProcedureService.get_person_case_count(person_id, role)
  end
  
  # Display total court fees for person
  def person_total_fees(person_id)
    lsd_from_shillings(
      StoredProcedureService.calculate_total_court_fees(person_id)
    )
  end

  # Convert an amount given in shillings to £ / s / d
  #
  # Examples:
  #   lsd_from_shillings(37)     #=> "1£ 17s"
  #   lsd_from_shillings(1.5)    #=> "1s 6d"
  #   lsd_from_shillings(0.25)   #=> "3d"
  #   lsd_from_shillings(0)      #=> "0d"
  #
  def lsd_from_shillings(shillings_amount)
    # Convert to total pence
    total_pence = (shillings_amount.to_f * 12).round

    pounds    = total_pence / 240
    remaining = total_pence % 240
    shillings = remaining / 12
    pence     = remaining % 12

    parts = []
    parts << "#{pounds}£"   if pounds.positive?
    parts << "#{shillings}s" if shillings.positive?
    parts << "#{pence}d"     if pence.positive? || parts.empty?

    parts.join(" ")
  end

  # Assume `amount` is in shillings, convert to £ / s / d
  # 20 shillings = 1 pound, 12 pence = 1 shilling
  def number_to_shillings(amount)
    amount = amount.to_i

    pounds   = amount / 20
    shillings = amount % 20

    if pounds.positive?
      "#{pounds}£ #{shillings}s"
    else
      "#{shillings}s"
    end
  end

end