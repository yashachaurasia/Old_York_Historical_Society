class CourtCasesController < ApplicationController
  before_action :set_court_case, only: [:show, :edit, :update, :destroy]

  def index
    authorize CourtCase
    filters = {
      court_id: params[:court_id],
      date_from: params[:date_from],
      date_to: params[:date_to]
    }.compact
    
    @court_cases = CourtCaseService.find_all(filters)
  end

  def show
    authorize CourtCase
    @participations = CourtCaseService.get_participations(@court_case['case_id'])
    @accusations = CourtCaseService.get_accusations(@court_case['case_id'])
    @citations = CourtCaseService.get_citations(@court_case['case_id'])
    @judgement = CourtCaseService.get_judgement(@court_case['case_id'])
  end

  def new
    authorize CourtCase
    @court_case = {}
    @courts = CourtService.find_all
  end

  def create
    authorize CourtCase
    
    begin
      case_id = CourtCaseService.create(court_case_params)
      redirect_to court_case_path(case_id), notice: 'Case was successfully created.'
    rescue => e
      flash.now[:alert] = "Error creating case: #{e.message}"
      @courts = CourtService.find_all
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize CourtCase
    @courts = CourtService.find_all
  end

  def update
    authorize CourtCase
    
    begin
      CourtCaseService.update(@court_case['case_id'], court_case_params)
      redirect_to court_case_path(@court_case['case_id']), notice: 'Case was successfully updated.'
    rescue => e
      flash.now[:alert] = "Error updating case: #{e.message}"
      @courts = CourtService.find_all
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

  def court_case_params
    params.require(:court_case).permit(
      :court_id, :case_created_date, :court_fees
    ).to_h.symbolize_keys
  end
end