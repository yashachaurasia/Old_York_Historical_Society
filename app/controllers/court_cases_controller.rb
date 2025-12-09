class CourtCasesController < ApplicationController
  require 'csv'

  before_action :set_court_case, only: [:show, :edit, :update, :destroy]

  def index
    authorize CourtCase

    @stats = StatisticsService.get_dashboard_stats

    # For filters
    @courts = CourtService.find_active
    @states = @courts
                .map { |c| c['state'] }
                .compact
                .reject { |s| s == 'UNKNOWN' }
                .uniq
                .sort

    # Pagination setup
    page = params[:page].to_i
    page = 1 if page < 1
    per_page = 20
    offset = (page - 1) * per_page

    # Filters for the index list
    filters = {
      court_id:  params[:court_id],
      state:     params[:state],
      date_from: params[:date_from],
      date_to:   params[:date_to],
      limit:     per_page,
      offset:    offset
    }.compact

    @court_cases = CourtCaseService.find_all(filters)

    # NEW: filtered total count for pagination
    count_filters = filters.except(:limit, :offset)
    @total_cases  = CourtCaseService.count_all(count_filters)

    respond_to do |format|
      format.html

      format.csv do
        # Filters for CSV (no pagination)
        csv_filters = {
          court_id:  params[:court_id],
          state:     params[:state],
          date_from: params[:date_from],
          date_to:   params[:date_to]
        }.compact

        if params[:all] == 'true'
          # Export EVERYTHING in the DB, ignoring filters & pagination
          full_rows = CourtCaseService.get_all_cases_full_summary
          filename  = "case_full_summary_ALL_#{Date.current}.csv"

        elsif params[:filtered] == 'true'
          # Export ALL filtered cases (ignores pagination, respects filters)
          filtered_cases = CourtCaseService.find_all(csv_filters)
          case_ids       = filtered_cases.map { |cc| cc['case_id'] }
          full_rows      = CourtCaseService.get_cases_full_summary(case_ids)
          filename       = "case_full_summary_filtered_#{Date.current}.csv"

        else
          # Default: export only the cases on the current page
          case_ids  = @court_cases.map { |cc| cc['case_id'] }
          full_rows = CourtCaseService.get_cases_full_summary(case_ids)
          filename  = "case_full_summary_page#{page}_#{Date.current}.csv"
        end

        csv_data = CSV.generate(headers: true) do |csv|
          csv << [
            'case_id',
            'case_created_date',
            'court_fees',
            'court_name',
            'accusation_description',
            'evidence',
            'defendants',
            'verdict_name',
            'punishment_description',
            'fine_amount',
            'paid_to_complainant'
          ]

          full_rows.each do |row|
            csv << [
              row['case_id'],
              row['case_created_date'],
              row['court_fees'],
              row['court_name'],
              row['description'],              # accusation description
              row['evidence'],
              row['defendants'],
              row['verdict_name'],
              row['punishment_description'],
              row['fine_amount'],
              row['paid_to_complainant']
            ]
          end
        end

        send_data csv_data,
                  filename: filename,
                  type: 'text/csv'
      end
    end
  end

def show
    authorize CourtCase
    
    # Use stored procedure sp_GetCaseDetails for complete case information
    @case_details = StoredProcedureService.get_case_details(@court_case['case_id'])

    @case_summary  = CourtCaseService.get_case_summary(@court_case['case_id'])

    # NEW: full summary rows from case_full_summary view
    @case_full_summary_rows = CourtCaseService.get_case_full_summary(@court_case['case_id'])

    # NEW: accusations + aggregated defendants from view
    @accusations_with_defendants = CourtCaseService.get_defendants_by_accusation(@court_case['case_id'])

    # Load options for admin modals
    if current_user&.admin?
      @all_accusations = AccusationService.find_active || []
      @all_citations = CitationService.find_active || []
      @all_verdicts = VerdictService.find_active || []
      @all_punishments = PunishmentService.find_active || []
      
      Rails.logger.info "Loaded #{@all_accusations.length} accusations for modal"
      Rails.logger.info "Loaded #{@all_citations.length} citations for modal"
      Rails.logger.info "Loaded #{@all_verdicts.length} verdicts for modal"
      Rails.logger.info "Loaded #{@all_punishments.length} punishments for modal"
    end

  respond_to do |format|
    format.html
    format.csv do
      csv_data = CSV.generate(headers: true) do |csv|
        csv << [
          'case_id',
          'case_created_date',
          'court_fees',
          'court_name',
          'accusation_description',
          'evidence',
          'defendants',
          'verdict_name',
          'punishment_description',
          'fine_amount',
          'paid_to_complainant'
        ]

        @case_full_summary_rows.each do |row|
          csv << [
            row['case_id'],
            row['case_created_date'],
            row['court_fees'],
            row['court_name'],
            row['description'],
            row['evidence'],
            row['defendants'],
            row['verdict_name'],
            row['punishment_description'],
            row['fine_amount'],
            row['paid_to_complainant']
          ]
        end
      end

      send_data csv_data,
                filename: "case_#{@court_case['case_id']}_full_summary_#{Date.current}.csv",
                type: 'text/csv'
    end
  end

end

  def new
    authorize CourtCase
    
    # Initialize with empty nested arrays
    @court_case = {
      'participants' => [],
      'accusations' => [],
      'citations' => [],
      'judgement' => {}
    }
    
    load_form_data
  end

  def create
    authorize CourtCase
    
    begin
      # Create case with all nested data in one transaction
      case_id = CourtCaseService.create_with_nested_data(comprehensive_case_params)
      redirect_to court_case_path(case_id), notice: 'Case and all related data successfully created.'
    rescue => e
      flash.now[:alert] = "Error creating case: #{e.message}"
      @court_case = params[:court_case].to_unsafe_h
      @errors = [e.message]
      load_form_data
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize CourtCase
    
    # Load existing nested data for editing
    @court_case['participants'] = CourtCaseService.get_participations(@court_case['case_id'])
    @court_case['accusations'] = CourtCaseService.get_accusations(@court_case['case_id'])
    @court_case['citations'] = CourtCaseService.get_citations(@court_case['case_id'])
    @court_case['judgement'] = CourtCaseService.get_judgement(@court_case['case_id']) || {}
    
    load_form_data
  end

  def update
    authorize CourtCase
    
    begin
      # Update case with all nested data
      CourtCaseService.update_with_nested_data(@court_case['case_id'], comprehensive_case_params)
      redirect_to court_case_path(@court_case['case_id']), notice: 'Case and all related data successfully updated.'
    rescue => e
      flash.now[:alert] = "Error updating case: #{e.message}"
      @errors = [e.message]
      load_form_data
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize CourtCase
    
    begin
      CourtCaseService.delete(@court_case['case_id'])
      redirect_to court_cases_url, notice: 'Case was successfully deleted.'
    rescue => e
      redirect_to court_cases_url, alert: "Error deleting case: #{e.message}"
    end
  end

  private

  def set_court_case
    @court_case = CourtCaseService.find_by_id(params[:id])
    unless @court_case
      redirect_to court_cases_path, alert: 'Court case not found'
    end
  end

  def load_form_data
    # Load only active records for case creation/editing
    @courts = CourtService.find_active
    @people = PersonService.find_active
    @accusations = AccusationService.find_active
    @citations = CitationService.find_active
    @verdicts = VerdictService.find_active
    @punishments = PunishmentService.find_active
  end

  # Basic params for simple case creation (backward compatible)
  def court_case_params
    params.require(:court_case).permit(
      :court_id, :case_created_date, :court_fees
    ).to_h.symbolize_keys
  end

  # Comprehensive params for nested data creation
  def comprehensive_case_params
    # Get the court_case hash from params
    case_params = params.require(:court_case)
    
    # Extract and structure the data
    {
      court_id: case_params[:court_id],
      case_created_date: case_params[:case_created_date],
      court_fees: case_params[:court_fees],
      
      # Participants array
      participants: extract_participants(case_params[:participants]),
      
      # Accusations array
      accusations: extract_accusations(case_params[:accusations]),
      
      # Citations array
      citations: extract_citations(case_params[:citations]),
      
      # Judgement hash
      judgement: extract_judgement(case_params[:judgement])
    }
  end

  def extract_participants(participants_params)
    return [] unless participants_params.present?
    
    participants_params.values.map do |p|
      next if p[:person_id].blank?
      {
        person_id: p[:person_id].to_i,
        participant_type: p[:participant_type],
        proxy: p[:proxy] == '1' || p[:proxy] == true
      }
    end.compact
  end

  def extract_accusations(accusations_params)
    return [] unless accusations_params.present?
    
    accusations_params.values.map do |a|
      next if a[:accusation_code].blank?
      {
        accusation_code: a[:accusation_code],
        evidence: a[:evidence] || 'UNKNOWN'
      }
    end.compact
  end

  def extract_citations(citations_params)
    return [] unless citations_params.present?
    
    citations_params.values.map do |c|
      next if c[:citation_code].blank?
      {
        citation_code: c[:citation_code],
        notes: c[:notes] || 'UNKNOWN'
      }
    end.compact
  end

  def extract_judgement(judgement_params)
    return {} unless judgement_params.present? && judgement_params[:verdict_code].present?
    
    {
      verdict_by: judgement_params[:verdict_by],
      judgement_date: judgement_params[:judgement_date],
      is_final: judgement_params[:is_final] == '1' || judgement_params[:is_final] == true,
      verdict_code: judgement_params[:verdict_code],
      punishment_code: judgement_params[:punishment_code],
      fine_amount: judgement_params[:fine_amount]&.to_f || 0.0,
      bond_paid: judgement_params[:bond_paid]&.to_f || 0.0,
      paid_to_complainant: judgement_params[:paid_to_complainant]&.to_f || 0.0
    }
  end
end