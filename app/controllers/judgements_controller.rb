class JudgementsController < ApplicationController
  before_action :set_judgement, only: [:show, :edit, :update, :destroy]

  def index
    authorize Judgement
    filters = {
      verdict_code: params[:verdict_code],
      is_final: params[:is_final]
    }.compact
    
    @judgements = JudgementService.find_all(filters)
  end

  def show
    authorize Judgement
  end

  def new
    authorize Judgement
    @judgement = {}
    load_form_data
  end

  def create
    authorize Judgement
    
    begin
      JudgementService.create(judgement_params)
      case_id = judgement_params[:case_id]
      redirect_to judgement_path(case_id), notice: 'Judgement was successfully created.'
    rescue => e
      flash.now[:alert] = "Error creating judgement: #{e.message}"
      load_form_data
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize Judgement
    load_form_data
  end

  def update
    authorize Judgement
    
    begin
      JudgementService.update(@judgement['case_id'], judgement_params)
      redirect_to judgement_path(@judgement['case_id']), notice: 'Judgement was successfully updated.'
    rescue => e
      flash.now[:alert] = "Error updating judgement: #{e.message}"
      load_form_data
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize Judgement
    
    begin
      case_id = @judgement['case_id']
      JudgementService.delete(case_id)
      redirect_to judgements_url, notice: 'Judgement was successfully deleted.'
    rescue => e
      redirect_to judgements_url, alert: "Error deleting judgement: #{e.message}"
    end
  end

  private

  def set_judgement
    @judgement = JudgementService.find_by_case_id(params[:id])
    unless @judgement
      redirect_to judgements_path, alert: 'Judgement not found'
    end
  end

  def load_form_data
    @court_cases = CourtCaseService.find_all
    @verdicts = VerdictService.find_all
    @punishments = PunishmentService.find_all
  end

  def judgement_params
    params.require(:judgement).permit(
      :case_id, :verdict_by, :judgement_date, :is_final,
      :verdict_code, :punishment_code, :fine_amount,
      :bond_paid, :paid_to_complainant
    ).to_h.symbolize_keys
  end
end