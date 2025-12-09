# app/services/research_service.rb
class ResearchService < ApplicationService
  # 1) Case volume over time (by year)
  def self.case_volume_over_time(filters = {})
    sql = <<-SQL
      SELECT 
        YEAR(cc.case_created_date) AS year,
        COUNT(*) AS case_count
      FROM courtCase cc
      INNER JOIN court c ON cc.court_id = c.court_id
      WHERE 1=1
    SQL

    params = {}
    sql, params = apply_common_filters(sql, params, filters)

    sql += " GROUP BY YEAR(cc.case_created_date)
             ORDER BY YEAR(cc.case_created_date)"

    execute_query(sql, params)
  end

  # 2) Top accusations by number of cases
  def self.top_accusations(filters = {})
    sql = <<-SQL
      SELECT
        ca.accusation_code as accusation_code,
        a.description AS accusation_description,
        COUNT(DISTINCT ca.case_id) AS case_count
      FROM caseAccusation ca
      INNER JOIN courtCase cc ON ca.case_id = cc.case_id
      INNER JOIN court c ON cc.court_id = c.court_id
      INNER JOIN accusation a ON ca.accusation_code = a.accusation_code
      WHERE 1=1
    SQL

    params = {}
    sql, params = apply_common_filters(sql, params, filters)

    sql += " GROUP BY ca.accusation_code, a.description
             ORDER BY case_count DESC
             LIMIT 50"

    execute_query(sql, params)
  end

  # 3) Verdict breakdown by verdict & category
  def self.verdict_breakdown(filters = {})
    sql = <<-SQL
      SELECT 
        v.verdict_code AS verdict_code,
        v.name     AS verdict_name,
        v.category AS verdict_category,
        COUNT(*)   AS case_count
      FROM judgement j
      INNER JOIN courtCase cc ON j.case_id = cc.case_id
      INNER JOIN court c      ON cc.court_id = c.court_id
      LEFT JOIN verdict v     ON j.verdict_code = v.verdict_code
      WHERE 1=1
    SQL

    params = {}
    sql, params = apply_common_filters(sql, params, filters)

    sql += " GROUP BY v.verdict_code, v.name, v.category
             ORDER BY case_count DESC"

    execute_query(sql, params)
  end

  # 4) Sentencing stats by accusation (fines, payments)
  def self.sentencing_by_accusation(filters = {})
    sql = <<-SQL
      SELECT 
        ca.accusation_code AS accusation_code,
        a.description AS accusation_description,
        COUNT(DISTINCT cc.case_id) AS case_count,
        AVG(j.fine_amount)          AS avg_fine,
        SUM(j.fine_amount)          AS total_fine,
        AVG(j.paid_to_complainant)  AS avg_paid_to_complainant,
        SUM(j.paid_to_complainant)  AS total_paid_to_complainant
      FROM courtCase cc
      INNER JOIN court c          ON cc.court_id = c.court_id
      INNER JOIN caseAccusation ca ON ca.case_id = cc.case_id
      INNER JOIN accusation a      ON ca.accusation_code = a.accusation_code
      LEFT JOIN judgement j        ON j.case_id = cc.case_id
      WHERE 1=1
    SQL

    params = {}
    sql, params = apply_common_filters(sql, params, filters)

    sql += " GROUP BY a.description, ca.accusation_code
             HAVING case_count >= 5
             ORDER BY total_fine DESC
             LIMIT 25"

    execute_query(sql, params)
  end

  # 5) Repeat defendants – simple recidivism-style view
  def self.repeat_defendants(filters = {})
    sql = <<-SQL
      SELECT 
        p.person_id,
        CONCAT_WS(' ', p.first_name, p.middle_name, p.last_name) AS full_name,
        COUNT(DISTINCT pa.case_id) AS defendant_case_count,
        MIN(cc.case_created_date) AS first_case_date,
        MAX(cc.case_created_date) AS last_case_date
      FROM participation pa
      INNER JOIN person p   ON pa.person_id = p.person_id
      INNER JOIN courtCase cc ON pa.case_id = cc.case_id
      INNER JOIN court c    ON cc.court_id = c.court_id
      WHERE pa.participant_type = 'defendant'
    SQL

    params = {}
    sql, params = apply_common_filters(sql, params, filters)

    sql += <<-SQL
      GROUP BY p.person_id, full_name
      HAVING COUNT(DISTINCT pa.case_id) >= 2
      ORDER BY defendant_case_count DESC, last_case_date DESC
      LIMIT 50
    SQL

    execute_query(sql, params)
  end

  # 6) Court workload – which courts see the most cases
  def self.court_workload(filters = {})
    sql = <<-SQL
      SELECT 
        c.court_id,
        c.court_code AS court_code,
        c.name  AS court_name,
        c.city,
        c.state,
        COUNT(DISTINCT cc.case_id) AS case_count,
        MIN(cc.case_created_date)  AS first_case_date,
        MAX(cc.case_created_date)  AS last_case_date
      FROM courtCase cc
      INNER JOIN court c ON cc.court_id = c.court_id
      WHERE 1=1
    SQL

    params = {}
    sql, params = apply_common_filters(sql, params, filters)

    sql += " GROUP BY c.court_id, c.court_code, c.name, c.city, c.state
             ORDER BY case_count DESC"

    execute_query(sql, params)
  end

  private

  # Common filter helper used by all queries
  #
  # Supported filters:
  #   :date_from, :date_to, :state, :court_id,
  #   :accusation_code, :verdict_code
  #
  def self.apply_common_filters(sql, params, filters)
    # Date range
    if filters[:date_from].present?
      sql += " AND cc.case_created_date >= :date_from"
      params[:date_from] = filters[:date_from]
    end

    if filters[:date_to].present?
      sql += " AND cc.case_created_date <= :date_to"
      params[:date_to] = filters[:date_to]
    end

    # Geography
    if filters[:state].present?
      sql += " AND c.state = :state"
      params[:state] = filters[:state]
    end

    if filters[:court_id].present?
      sql += " AND cc.court_id = :court_id"
      params[:court_id] = filters[:court_id]
    end

    # Filter by presence of a given accusation in the case
    if filters[:accusation_code].present?
      sql += <<-SQL
        AND EXISTS (
          SELECT 1
          FROM caseAccusation ca_filter
          WHERE ca_filter.case_id = cc.case_id
            AND ca_filter.accusation_code = :accusation_code
        )
      SQL
      params[:accusation_code] = filters[:accusation_code]
    end

    # Filter by verdict
    if filters[:verdict_code].present?
      sql += <<-SQL
        AND EXISTS (
          SELECT 1
          FROM judgement j_filter
          WHERE j_filter.case_id = cc.case_id
            AND j_filter.verdict_code = :verdict_code
        )
      SQL
      params[:verdict_code] = filters[:verdict_code]
    end

    [sql, params]
  end
end