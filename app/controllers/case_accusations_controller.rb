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
    @accusations = AccusationService.find_all
  end

  def create
    authorize CaseAccusation
    
    begin
      CaseAccusationService.create(case_accusation_params)
      redirect_to case_accusations_url, notice: 'Case accusation was successfully created.'
    rescue => e
      flash.now[:alert] = "Error creating case accusation: #{e.message}"
      @court_cases = CourtCaseService.find_all
      @accusations = AccusationService.find_all
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize CaseAccusation
    @court_cases = CourtCaseService.find_all
    @accusations = AccusationService.find_all
  end

  def update
    authorize CaseAccusation
    
    begin
      CaseAccusationService.update(params[:case_id], params[:accusation_code], case_accusation_params)
      redirect_to case_accusations_url, notice: 'Case accusation was successfully updated.'
    rescue => e
      flash.now[:alert] = "Error updating case accusation: #{e.message}"
      @court_cases = CourtCaseService.find_all
      @accusations = AccusationService.find_all
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize CaseAccusation
    
    begin
      CaseAccusationService.delete(params[:case_id], params[:accusation_code])
      redirect_to case_accusations_url, notice: 'Case accusation was successfully deleted.'
    rescue => e
      redirect_to case_accusations_url, alert: "Error deleting case accusation: #{e.message}"
    end
  end

  private

  def set_case_accusation
    @case_accusation = CaseAccusationService.find_by_composite_key(params[:case_id], params[:accusation_code])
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