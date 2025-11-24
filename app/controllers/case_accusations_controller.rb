class CaseAccusationsController < ApplicationController
  protect_from_forgery with: :null_session

  def index
    records = CaseAccusation.includes(:court_case, :accusation).all
    render json: records.as_json(include: [:court_case, :accusation])
  end

  def create
    record = CaseAccusation.new(case_accusation_params)
    if record.save
      render json: record, status: :created
    else
      render json: { errors: record.errors.full_messages }, status: :unprocessable_entity
    end
  end

  private

  def case_accusation_params
    params.require(:case_accusation).permit(
      :case_id,
      :accusation_code,
      :evidence
    )
  end
end