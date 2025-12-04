class CalculatePersonStatisticsJob < ApplicationJob
  queue_as :default

  def perform(person_id)
    # Use stored functions to calculate statistics
    stats = {
      total_cases: StoredProcedureService.get_person_case_count(person_id),
      defendant_cases: StoredProcedureService.get_person_case_count(person_id, 'defendant'),
      complainant_cases: StoredProcedureService.get_person_case_count(person_id, 'complainant'),
      witness_cases: StoredProcedureService.get_person_case_count(person_id, 'witness'),
      total_fees: StoredProcedureService.calculate_total_court_fees(person_id)
    }
    
    # Store in cache or database
    Rails.cache.write("person_stats_#{person_id}", stats, expires_in: 1.hour)
  end
end