class CaseAccusationsController < ApplicationController
  before_action :set_case_accusation, only: [:show, :edit, :update, :destroy]

  def index
    authorize CaseAccusation
    @case_accusations = CaseAccusationService.find_all
  end

  def show
    authorize CaseAccusation
  end

  def new
    authorize CaseAccusation
    @case_accusation = {}
    @court_cases = CourtCaseService.find_all
    @accusations = AccusationService.find_active
  end

  def create
    authorize CaseAccusation
    
    # Extract params from either modal submission or regular form
    case_id = params[:case_id] || params[:case_accusation][:case_id]
    accusation_code = params[:accusation_code] || params[:case_accusation][:accusation_code]
    evidence = params[:evidence] || params[:case_accusation][:evidence]
    
    if case_id.blank? || accusation_code.blank?
      redirect_back(
        fallback_location: court_cases_path,
        alert: 'Missing required fields: case or accusation.'
      )
      return
    end
    
    begin
      CaseAccusationService.create(
        case_id: case_id.to_i,
        accusation_code: accusation_code,
        evidence: evidence || 'UNKNOWN'
      )
      
      redirect_back(
        fallback_location: court_case_path(case_id),
        notice: 'Accusation added successfully.'
      )
    rescue => e
      Rails.logger.error "CaseAccusation create error: #{e.message}"
      redirect_back(
        fallback_location: court_case_path(case_id),
        alert: "Error adding accusation: #{e.message}"
      )
    end
  end

  def edit
    authorize CaseAccusation
    @court_cases = CourtCaseService.find_all
    @accusations = AccusationService.find_active
  end

  def update
    authorize CaseAccusation
    
    begin
      CaseAccusationService.update(
        params[:case_id],
        params[:accusation_code],
        case_accusation_params
      )
      redirect_to case_accusations_path, notice: 'Case accusation updated successfully.'
    rescue => e
      redirect_back(
        fallback_location: case_accusations_path,
        alert: "Error updating accusation: #{e.message}"
      )
    end
  end

  def destroy
    authorize CaseAccusation
    
    case_id = params[:case_id]
    accusation_code = params[:accusation_code] || params[:id]
    
    begin
      CaseAccusationService.delete(case_id, accusation_code)
      
      redirect_back(
        fallback_location: court_case_path(case_id),
        notice: 'Accusation removed successfully.'
      )
    rescue => e
      redirect_back(
        fallback_location: court_case_path(case_id),
        alert: "Error removing accusation: #{e.message}"
      )
    end
  end

  private

  def set_case_accusation
    case_id = params[:case_id]
    accusation_code = params[:accusation_code] || params[:id]
    
    @case_accusation = CaseAccusationService.find_by_composite_key(case_id, accusation_code)
    unless @case_accusation
      redirect_to case_accusations_path, alert: 'Case accusation not found'
    end
  end

  def case_accusation_params
    params.require(:case_accusation).permit(
      :case_id, :accusation_code, :evidence
    ).to_h.symbolize_keys
  end
end