class JudgementsController < ApplicationController
  before_action :set_judgement, only: [:show, :edit, :update, :destroy]

  def index
    authorize Judgement

    filters = {
      verdict_code: params[:verdict_code],
      is_final:     params[:is_final]
    }.compact

    @judgements = JudgementService.find_all(filters)
  end

  def show
    authorize Judgement
    # @judgement is a Hash from JudgementService
  end

  def new
    authorize Judgement
    # Use a plain hash, consistent with service usage and the _form partial
    @judgement = {}
    load_form_data
  end

  def create
    authorize Judgement

    attrs = judgement_params

    begin
      JudgementService.create(attrs)
      # PK is case_id → always go back to the case page
      redirect_to court_case_path(attrs[:case_id]),
                  notice: 'Judgement was successfully created.'
    rescue => e
      flash.now[:alert] = "Error creating judgement: #{e.message}"
      # Keep user input so the form can re-render
      @judgement = attrs.stringify_keys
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

    attrs   = judgement_params
    case_id = @judgement['case_id']

    begin
      JudgementService.update(case_id, attrs)
      redirect_to court_case_path(case_id),
                  notice: 'Judgement was successfully updated.'
    rescue => e
      flash.now[:alert] = "Error updating judgement: #{e.message}"
      # Merge new values into the hash so the form shows user edits
      @judgement = (@judgement || {}).merge(attrs.stringify_keys)
      load_form_data
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize Judgement

    case_id = @judgement['case_id']

    begin
      JudgementService.delete(case_id)
      redirect_to court_case_path(case_id),
                  notice: 'Judgement was successfully deleted.'
    rescue => e
      redirect_to court_case_path(case_id),
                  alert: "Error deleting judgement: #{e.message}"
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
    @verdicts    = VerdictService.find_all
    @punishments = PunishmentService.find_all
  end

  # Supports BOTH:
  #  - /judgements/new (params[:judgement]...)
  #  - Case page modal (flat params: case_id, verdict_code, ...)
  def judgement_params
    raw =
      if params[:judgement].present?
        params.require(:judgement).permit(
          :case_id, :verdict_by, :judgement_date, :is_final,
          :verdict_code, :punishment_code, :fine_amount,
          :bond_paid, :paid_to_complainant
        )
      else
        # Modal submits flat params
        params.permit(
          :case_id, :verdict_by, :judgement_date, :is_final,
          :verdict_code, :punishment_code, :fine_amount,
          :bond_paid, :paid_to_complainant
        )
      end

    attrs = raw.to_h.symbolize_keys

    # Normalize types
    attrs[:case_id]  = attrs[:case_id].presence&.to_i
    attrs[:is_final] = %w[1 true on yes].include?(attrs[:is_final].to_s)

    [:fine_amount, :bond_paid, :paid_to_complainant].each do |key|
      val = attrs[key]
      attrs[key] = val.present? ? val.to_f : 0.0
    end

    attrs
  end
end