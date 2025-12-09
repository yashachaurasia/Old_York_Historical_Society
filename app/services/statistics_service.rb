# =====================================================================
# app/services/statistics_service.rb - FIXED
# =====================================================================
class StatisticsService < ApplicationService
  
  # Get basic dashboard statistics
  def self.get_dashboard_stats
    sql = <<-SQL
      SELECT 
        (SELECT COUNT(*) FROM person) as people_count,
        (SELECT COUNT(*) FROM court) as courts_count,
        (SELECT COUNT(*) FROM courtCase) as cases_count,
        (SELECT COUNT(*) FROM judgement) as judgements_count,
        (SELECT COUNT(*) FROM accusation) as accusations_count,
        (SELECT COUNT(*) FROM citation) as citations_count,
        (SELECT COUNT(*) FROM punishment) as punishments_count,
        (SELECT COUNT(*) FROM verdict) as verdicts_count,
        (SELECT COUNT(*) FROM participation) as participations_count,
        (SELECT COUNT(*) FROM relationship) as relationships_count,
        (SELECT COUNT(*) FROM users) as users_count
    SQL

    result = execute_query(sql, {})
    result.first
  end

  # Get case statistics by year
  def self.get_case_statistics_by_year(limit = 10)
    # FIX: Build SQL string with limit directly (it's safe - it's an integer)
    sql = <<-SQL
      SELECT 
        YEAR(case_created_date) as year,
        COUNT(*) as case_count
      FROM courtCase
      WHERE YEAR(case_created_date) IS NOT NULL
      GROUP BY YEAR(case_created_date)
      ORDER BY year DESC
      LIMIT #{limit.to_i}
    SQL

    execute_query(sql, {})
  end

  # Get top courts by case count
  def self.get_top_courts_by_case_count(limit = 10)
    # FIX: Build SQL string with limit directly (it's safe - it's an integer)
    sql = <<-SQL
      SELECT 
        c.court_id,
        c.name,
        c.city,
        c.state,
        COUNT(cc.case_id) as case_count
      FROM court c
      LEFT JOIN courtCase cc ON c.court_id = cc.court_id
      GROUP BY c.court_id, c.name, c.city, c.state
      ORDER BY case_count DESC
      LIMIT #{limit.to_i}
    SQL

    execute_query(sql, {})
  end
  
  # Get participation statistics by role
  def self.get_participation_statistics
    sql = <<-SQL
      SELECT 
        participant_type,
        COUNT(*) as count
      FROM participation
      GROUP BY participant_type
      ORDER BY count DESC
    SQL
    
    execute_query(sql, {})
  end
  
  # Get verdict distribution
  def self.get_verdict_distribution
    sql = <<-SQL
      SELECT 
        v.name as verdict_name,
        v.category,
        COUNT(j.case_id) as count
      FROM verdict v
      LEFT JOIN judgement j ON v.verdict_code = j.verdict_code
      GROUP BY v.verdict_code, v.name, v.category
      ORDER BY count DESC
    SQL
    
    execute_query(sql, {})
  end
  
  # Get total court fees collected
  def self.get_total_fees_collected
    sql = <<-SQL
      SELECT 
        IFNULL(SUM(court_fees), 0) as total_fees,
        IFNULL(AVG(court_fees), 0) as average_fees,
        IFNULL(MIN(court_fees), 0) as min_fees,
        IFNULL(MAX(court_fees), 0) as max_fees,
        COUNT(*) as total_cases
      FROM courtCase
    SQL
    
    result = execute_query(sql, {})
    result.first
  end
  
  # Get people statistics
  def self.get_people_statistics
    sql = <<-SQL
      SELECT 
        COUNT(*) as total_people,
        SUM(CASE WHEN deceased = TRUE THEN 1 ELSE 0 END) as deceased_count,
        COUNT(DISTINCT state) as states_represented,
        COUNT(DISTINCT city) as cities_represented
      FROM person
    SQL
    
    result = execute_query(sql, {})
    result.first
  end
  
  # Get cases by court location (state)
  def self.get_cases_by_state
    sql = <<-SQL
      SELECT 
        c.state,
        COUNT(cc.case_id) as case_count
      FROM court c
      LEFT JOIN courtCase cc ON c.court_id = cc.court_id
      GROUP BY c.state
      ORDER BY case_count DESC
    SQL
    
    execute_query(sql, {})
  end
  
  # Get average case duration (if judgement date exists)
  def self.get_average_case_duration
    sql = <<-SQL
      SELECT 
        IFNULL(AVG(DATEDIFF(j.judgement_date, cc.case_created_date)), 0) as avg_days,
        IFNULL(MIN(DATEDIFF(j.judgement_date, cc.case_created_date)), 0) as min_days,
        IFNULL(MAX(DATEDIFF(j.judgement_date, cc.case_created_date)), 0) as max_days
      FROM courtCase cc
      INNER JOIN judgement j ON cc.case_id = j.case_id
      WHERE j.judgement_date IS NOT NULL
        AND j.judgement_date >= cc.case_created_date
    SQL
    
    result = execute_query(sql, {})
    result.first
  end

  def self.get_top_defendants(limit = 10)
    limit = limit.to_i
    # sane defaults / bounds
    limit = 10 if limit <= 0
    limit = 100 if limit > 100  # optional max cap

    sql = <<-SQL
      SELECT
        person_id,
        defendant_name,
        COUNT(DISTINCT case_id) AS case_count,
        MIN(case_created_date) AS first_case_date,
        MAX(case_created_date) AS last_case_date,
        GROUP_CONCAT(
          DISTINCT d.description
          ORDER BY d.description
          SEPARATOR ', '
        ) AS accusation_types
      FROM case_defendants d
      GROUP BY person_id, defendant_name
      ORDER BY case_count DESC, defendant_name
      LIMIT #{limit}
    SQL

    execute_query(sql)
  end

end