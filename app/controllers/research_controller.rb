class ResearchController < ApplicationController
  require 'csv'

  def index
    authorize :research, :index?

    @filters = {
      date_from:       params[:date_from],
      date_to:         params[:date_to],
      state:           params[:state],
      court_id:        params[:court_id],
      accusation_code: params[:accusation_code],
      verdict_code:    params[:verdict_code]
    }.compact

    # Dropdown data
    @courts      = CourtService.find_active
    @accusations = AccusationService.find_active
    @verdicts    = VerdictService.find_active

    @states = @courts
      .map { |c| c['state'] }
      .compact
      .reject { |s| s == 'UNKNOWN' }
      .uniq
      .sort

    # Analytics queries (for HTML rendering)
    @case_volume_over_time    = ResearchService.case_volume_over_time(@filters)    || []
    @top_accusations          = ResearchService.top_accusations(@filters)          || []
    @verdict_breakdown        = ResearchService.verdict_breakdown(@filters)        || []
    @sentencing_by_accusation = ResearchService.sentencing_by_accusation(@filters) || []
    @repeat_defendants        = ResearchService.repeat_defendants(@filters)        || []
    @court_workload           = ResearchService.court_workload(@filters)           || []

    # sparkline data (year => count)
    @case_volume_sparkline = @case_volume_over_time.each_with_object({}) do |row, hash|
      year  = row['year']
      count = row['case_count'].to_i
      hash[year] = count
    end

    respond_to do |format|
      format.html
      format.csv do
        section = params[:section].to_s.presence || 'case_volume_over_time'

        headers, rows = csv_data_for_section(section, @filters)

        csv_data = CSV.generate(headers: true) do |csv|
          csv << headers
          rows.each { |row| csv << row }
        end

        send_data csv_data,
                  filename: "research_#{section}_#{Time.current.strftime('%Y%m%d_%H%M%S')}.csv",
                  type: 'text/csv'
      end
    end
  end

  private

  def csv_data_for_section(section, filters)
    case section
    when 'case_volume_over_time'
      data = ResearchService.case_volume_over_time(filters) || []
      headers = %w[year case_count]
      rows = data.map { |r| [r['year'], r['case_count']] }

    when 'top_accusations'
      data = ResearchService.top_accusations(filters) || []
      headers = %w[accusation_code accusation_description case_count]
      rows = data.map { |r| [r['accusation_code'], r['accusation_description'], r['case_count']] }

    when 'verdict_breakdown'
      data = ResearchService.verdict_breakdown(filters) || []
      headers = %w[verdict_code verdict_name category case_count]
      rows = data.map { |r| [r['verdict_code'], r['verdict_name'], r['category'], r['case_count']] }

    when 'sentencing_by_accusation'
      data = ResearchService.sentencing_by_accusation(filters) || []
      headers = %w[accusation_code accusation_description avg_fine avg_paid_to_complainant case_count]
      rows = data.map { |r|
        [
          r['accusation_code'],
          r['accusation_description'],
          r['avg_fine'],
          r['avg_paid_to_complainant'],
          r['case_count']
        ]
      }

    when 'repeat_defendants'
      data = ResearchService.repeat_defendants(filters) || []
      headers = %w[person_id full_name defendant_case_count first_case_date last_case_date]
      rows = data.map { |r|
        [
          r['person_id'],
          r['full_name'],
          r['defendant_case_count'],
          r['first_case_date'],
          r['last_case_date']
        ]
      }

    when 'court_workload'
      data = ResearchService.court_workload(filters) || []
      headers = %w[court_id court_code court_name city state case_count avg_fees]
      rows = data.map { |r|
        [
          r['court_id'],
          r['court_code'],
          r['court_name'],
          r['city'],
          r['state'],
          r['case_count'],
          r['avg_fees']
        ]
      }

    else
      data = ResearchService.case_volume_over_time(filters) || []
      headers = %w[year case_count]
      rows = data.map { |r| [r['year'], r['case_count']] }
    end

    [headers, rows]
  end
end