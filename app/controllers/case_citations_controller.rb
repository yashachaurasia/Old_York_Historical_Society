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
    @citations = CitationService.find_all
  end

  def create
    authorize CaseCitation
    
    begin
      CaseCitationService.create(case_citation_params)
      redirect_to case_citations_url, notice: 'Case citation was successfully created.'
    rescue => e
      flash.now[:alert] = "Error creating case citation: #{e.message}"
      @court_cases = CourtCaseService.find_all
      @citations = CitationService.find_all
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize CaseCitation
    @court_cases = CourtCaseService.find_all
    @citations = CitationService.find_all
  end

  def update
    authorize CaseCitation
    
    begin
      CaseCitationService.update(params[:case_id], params[:citation_code], case_citation_params)
      redirect_to case_citations_url, notice: 'Case citation was successfully updated.'
    rescue => e
      flash.now[:alert] = "Error updating case citation: #{e.message}"
      @court_cases = CourtCaseService.find_all
      @citations = CitationService.find_all
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize CaseCitation
    
    begin
      CaseCitationService.delete(params[:case_id], params[:citation_code])
      redirect_to case_citations_url, notice: 'Case citation was successfully deleted.'
    rescue => e
      redirect_to case_citations_url, alert: "Error deleting case citation: #{e.message}"
    end
  end

  private

  def set_case_citation
    @case_citation = CaseCitationService.find_by_composite_key(params[:case_id], params[:citation_code])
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