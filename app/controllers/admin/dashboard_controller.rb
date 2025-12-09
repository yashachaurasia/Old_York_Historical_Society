# =====================================================================
# app/controllers/admin/dashboard_controller.rb
# =====================================================================
module Admin
  class DashboardController < ApplicationController
    before_action :require_admin

    def index
      # Basic counts using StatisticsService
      @stats = StatisticsService.get_dashboard_stats
      
      # Case statistics by year
      @case_by_year = StatisticsService.get_case_statistics_by_year
      
      # Top courts by case count
      @top_courts = StatisticsService.get_top_courts_by_case_count(10)

      # ========= NEW: Top defendants with admin-controlled limit =========
      raw_limit = params[:top_def_limit]
      limit = raw_limit.present? ? raw_limit.to_i : 10

      # safety bounds
      limit = 10  if limit <= 0
      limit = 100 if limit > 100

      @top_def_limit  = limit
      @top_defendants = StatisticsService.get_top_defendants(limit)
      # ================================================================

      # Most active people with stored function data
      @most_active_people = get_most_active_people(10)
      
      # Recent activity
      @recent_cases  = get_recent_cases(5)
      @recent_people = get_recent_people(5)
    end

    private

    def require_admin
      unless current_user&.admin?
        redirect_to root_path, alert: 'Access denied. Admin privileges required.'
      end
    end
    
    # Get most active people with enhanced statistics using stored functions
    def get_most_active_people(limit = 10)
      sql = <<-SQL
        SELECT 
          p.person_id,
          CONCAT_WS(' ', p.first_name, p.middle_name, p.last_name) as full_name,
          p.city,
          p.state,
          COUNT(DISTINCT pa.case_id) as total_case_count
        FROM person p
        INNER JOIN participation pa ON p.person_id = pa.person_id
        GROUP BY p.person_id, p.first_name, p.middle_name, p.last_name, p.city, p.state
        HAVING total_case_count > 0
        ORDER BY total_case_count DESC
        LIMIT ?
      SQL
      
      # Use execute_prepared instead of execute_query for LIMIT with placeholders
      people = ApplicationService.execute_query(sql.gsub('?', ':limit'), { limit: limit.to_i })
      
      # Enhance each person with stored function data
      people.map do |person|
        begin
          person['defendant_count'] = StoredProcedureService.get_person_case_count(
            person['person_id'], 
            'defendant'
          ) || 0
          person['witness_count'] = StoredProcedureService.get_person_case_count(
            person['person_id'], 
            'witness'
          ) || 0
          person['total_fees'] = StoredProcedureService.calculate_total_court_fees(
            person['person_id']
          ) || 0.0
        rescue => e
          Rails.logger.error "Error getting stats for person #{person['person_id']}: #{e.message}"
          person['defendant_count'] = 0
          person['witness_count'] = 0
          person['total_fees'] = 0.0
        end
        person
      end
    rescue => e
      Rails.logger.error "Error in get_most_active_people: #{e.message}"
      []
    end
    
    # Get recent cases with participant count
    def get_recent_cases(limit = 5)
      sql = <<-SQL
        SELECT 
          cc.case_id,
          cc.case_created_date,
          c.name as court_name,
          COUNT(DISTINCT p.person_id) as participant_count
        FROM courtCase cc
        INNER JOIN court c ON cc.court_id = c.court_id
        LEFT JOIN participation p ON cc.case_id = p.case_id
        GROUP BY cc.case_id, cc.case_created_date, c.name
        ORDER BY cc.case_created_date DESC
        LIMIT ?
      SQL
      
      ApplicationService.execute_query(sql.gsub('?', ':limit'), { limit: limit.to_i })
    rescue => e
      Rails.logger.error "Error in get_recent_cases: #{e.message}"
      []
    end
    
    # Get recently added people with calculated age and case count
    def get_recent_people(limit = 5)
      sql = <<-SQL
        SELECT 
          p.person_id,
          CONCAT_WS(' ', p.first_name, p.middle_name, p.last_name) as full_name,
          p.city,
          p.state,
          p.date_of_birth
        FROM person p
        ORDER BY p.person_id DESC
        LIMIT ?
      SQL
      
      people = ApplicationService.execute_query(sql.gsub('?', ':limit'), { limit: limit.to_i })
      
      # Enhance with stored functions
      people.map do |person|
        begin
          person['calculated_age'] = StoredProcedureService.get_person_age(
            person['date_of_birth']
          )
          person['case_count'] = StoredProcedureService.get_person_case_count(
            person['person_id']
          ) || 0
        rescue => e
          Rails.logger.error "Error getting stats for person #{person['person_id']}: #{e.message}"
          person['calculated_age'] = nil
          person['case_count'] = 0
        end
        person
      end
    rescue => e
      Rails.logger.error "Error in get_recent_people: #{e.message}"
      []
    end
  end
end