class StatisticsService < ApplicationService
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

    result = execute_query(sql)
    result.first
  end

  def self.get_case_statistics_by_year
    sql = <<-SQL
      SELECT 
        YEAR(case_created_date) as year,
        COUNT(*) as case_count
      FROM courtCase
      GROUP BY YEAR(case_created_date)
      ORDER BY year DESC
      LIMIT 10
    SQL

    execute_query(sql)
  end

  def self.get_top_courts_by_case_count(limit = 10)
    sql = <<-SQL
      SELECT 
        c.name,
        c.city,
        c.state,
        COUNT(cc.case_id) as case_count
      FROM court c
      LEFT JOIN courtCase cc ON c.court_id = cc.court_id
      GROUP BY c.court_id
      ORDER BY case_count DESC
      LIMIT :limit
    SQL

    execute_query(sql, { limit: limit })
  end
end