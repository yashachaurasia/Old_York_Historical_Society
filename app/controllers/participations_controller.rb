class ParticipationsController < ApplicationController
  before_action :set_participation, only: [:show, :edit, :update, :destroy]

  def index
    authorize Participation
    filters = {
      case_id: params[:case_id],
      person_id: params[:person_id],
      participant_type: params[:participant_type]
    }.compact
    
    @participations = ParticipationService.find_all(filters)
  end

  def show
    authorize Participation
  end

  def new
    authorize Participation
    @participation = {}
    @people = PersonService.find_active
    @court_cases = CourtCaseService.find_all
  end

  # Search for available people to add as participants
  # GET /participations/search?case_id=123&q=John
  def search
    authorize Participation
    
    case_id = params[:case_id]
    query = params[:q]
    
    unless case_id.present?
      render json: { success: false, error: 'Case ID required' }, status: :bad_request
      return
    end
    
    Rails.logger.info "=== PARTICIPANT SEARCH REQUEST ==="
    Rails.logger.info "Case ID: #{case_id}"
    Rails.logger.info "Query: #{query}"
    
    results = ParticipationService.quick_search(case_id, query || '')
    
    Rails.logger.info "Found #{results.length} results"
    
    render json: {
      success: true,
      count: results.length,
      case_id: case_id,
      results: results
    }
  rescue => e
    Rails.logger.error "Participant search error: #{e.message}"
    Rails.logger.error e.backtrace.join("\n")
    
    render json: {
      success: false,
      error: e.message,
      results: []
    }, status: :unprocessable_entity
  end

  def create
    authorize Participation
    
    # Get params from either nested route or regular params
    case_id = params[:case_id] || params[:participation][:case_id]
    person_id = params[:person_id] || params[:participation][:person_id]
    participant_type = params[:participant_type] || params[:participation][:participant_type]
    proxy = params[:proxy] || params[:participation][:proxy] || false
    
    # Validate required fields
    if case_id.blank? || person_id.blank? || participant_type.blank?
      redirect_back(
        fallback_location: participations_path,
        alert: 'Missing required fields: case, person, or role.'
      )
      return
    end
    
    begin
      # USE STORED PROCEDURE sp_AddParticipation
      result = StoredProcedureService.add_participation(
        case_id.to_i,
        person_id.to_i,
        participant_type,
        proxy == '1' || proxy == true || proxy == 'true'
      )
      
      if result[:success]
        redirect_back(
          fallback_location: court_case_path(case_id),
          notice: "Participant added successfully."
        )
      else
        redirect_back(
          fallback_location: court_case_path(case_id),
          alert: "Error: #{result[:message]}"
        )
      end
    rescue => e
      Rails.logger.error "Participation create error: #{e.message}"
      redirect_back(
        fallback_location: court_case_path(case_id),
        alert: "Error adding participant: #{e.message}"
      )
    end
  end

  def edit
    authorize Participation
    @people = PersonService.find_active
    @court_cases = CourtCaseService.find_all
  end

  def update
    authorize Participation
    
    begin
      ParticipationService.update(params[:case_id], params[:person_id], participation_params)
      redirect_to participations_url, notice: 'Participation was successfully updated.'
    rescue => e
      flash.now[:alert] = "Error updating participation: #{e.message}"
      @people = PersonService.find_active
      @court_cases = CourtCaseService.find_all
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize Participation
    
    # Get IDs from URL params (handles both nested and composite key routes)
    case_id = params[:case_id]
    person_id = params[:person_id] || params[:id]
    
    begin
      ParticipationService.delete(case_id, person_id)
      
      redirect_back(
        fallback_location: court_case_path(case_id),
        notice: 'Participant removed successfully.'
      )
    rescue => e
      redirect_back(
        fallback_location: court_case_path(case_id),
        alert: "Error removing participant: #{e.message}"
      )
    end
  end

  private

  def set_participation
    case_id = params[:case_id]
    person_id = params[:person_id] || params[:id]
    
    @participation = ParticipationService.find_by_composite_key(case_id, person_id)
    unless @participation
      redirect_to participations_path, alert: 'Participation not found'
    end
  end

  def participation_params
    params.require(:participation).permit(
      :case_id, :person_id, :participant_type, :proxy
    ).to_h.symbolize_keys
  end
end