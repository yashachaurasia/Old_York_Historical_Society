class CaseCitationsController < ApplicationController
  before_action :set_case_citation, only: [:show, :edit, :update, :destroy]

  def index
    authorize CaseCitation
    @case_citations = CaseCitationService.find_all
  end

  def show
    authorize CaseCitation
  end

  def new
    authorize CaseCitation
    @case_citation = {}
    @court_cases = CourtCaseService.find_all
    @citations = CitationService.find_active
  end

  def create
    authorize CaseCitation
    
    # Extract params from either modal submission or regular form
    case_id = params[:case_id] || params[:case_citation][:case_id]
    citation_code = params[:citation_code] || params[:case_citation][:citation_code]
    notes = params[:notes] || params[:case_citation][:notes]
    
    if case_id.blank? || citation_code.blank?
      redirect_back(
        fallback_location: court_cases_path,
        alert: 'Missing required fields: case or citation.'
      )
      return
    end
    
    begin
      CaseCitationService.create(
        case_id: case_id.to_i,
        citation_code: citation_code,
        notes: notes || 'UNKNOWN'
      )
      
      redirect_back(
        fallback_location: court_case_path(case_id),
        notice: 'Citation added successfully.'
      )
    rescue => e
      Rails.logger.error "CaseCitation create error: #{e.message}"
      redirect_back(
        fallback_location: court_case_path(case_id),
        alert: "Error adding citation: #{e.message}"
      )
    end
  end

  def edit
    authorize CaseCitation
    @court_cases = CourtCaseService.find_all
    @citations = CitationService.find_active
  end

  def update
    authorize CaseCitation
    
    begin
      CaseCitationService.update(
        params[:case_id],
        params[:citation_code],
        case_citation_params
      )
      redirect_to case_citations_path, notice: 'Case citation updated successfully.'
    rescue => e
      redirect_back(
        fallback_location: case_citations_path,
        alert: "Error updating citation: #{e.message}"
      )
    end
  end

  def destroy
    authorize CaseCitation
    
    case_id = params[:case_id]
    citation_code = params[:citation_code] || params[:id]
    
    begin
      CaseCitationService.delete(case_id, citation_code)
      
      redirect_back(
        fallback_location: court_case_path(case_id),
        notice: 'Citation removed successfully.'
      )
    rescue => e
      redirect_back(
        fallback_location: court_case_path(case_id),
        alert: "Error removing citation: #{e.message}"
      )
    end
  end

  private

  def set_case_citation
    case_id = params[:case_id]
    citation_code = params[:citation_code] || params[:id]
    
    @case_citation = CaseCitationService.find_by_composite_key(case_id, citation_code)
    unless @case_citation
      redirect_to case_citations_path, alert: 'Case citation not found'
    end
  end

  def case_citation_params
    params.require(:case_citation).permit(
      :case_id, :citation_code, :notes
    ).to_h.symbolize_keys
  end
end