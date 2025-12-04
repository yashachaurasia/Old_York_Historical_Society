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
    @people = PersonService.find_all
    @court_cases = CourtCaseService.find_all
  end

  def create
    authorize Participation
    
    begin
      result = CourtCaseService.add_case_participation(
        participation_params[:case_id],
        participation_params[:person_id],
        participation_params[:participant_type],
        participation_params[:proxy] || false
      )
      
      if result[:success]
        redirect_to participations_url, notice: result[:message]
      else
        flash.now[:alert] = result[:message]
        @people = PersonService.find_all
        @court_cases = CourtCaseService.find_all
        render :new, status: :unprocessable_entity
      end
    rescue => e
      flash.now[:alert] = "Error creating participation: #{e.message}"
      @people = PersonService.find_all
      @court_cases = CourtCaseService.find_all
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize Participation
    @people = PersonService.find_all
    @court_cases = CourtCaseService.find_all
  end

  def update
    authorize Participation
    
    begin
      ParticipationService.update(params[:case_id], params[:person_id], participation_params)
      redirect_to participations_url, notice: 'Participation was successfully updated.'
    rescue => e
      flash.now[:alert] = "Error updating participation: #{e.message}"
      @people = PersonService.find_all
      @court_cases = CourtCaseService.find_all
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize Participation
    
    begin
      ParticipationService.delete(params[:case_id], params[:person_id])
      redirect_to participations_url, notice: 'Participation was successfully deleted.'
    rescue => e
      redirect_to participations_url, alert: "Error deleting participation: #{e.message}"
    end
  end

  private

  def set_participation
    @participation = ParticipationService.find_by_composite_key(params[:case_id], params[:person_id])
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