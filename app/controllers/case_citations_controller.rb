class CaseCitationsController < ApplicationController
  protect_from_forgery with: :null_session

  def index
    records = CaseCitation.includes(:court_case, :citation).all
    render json: records.as_json(include: [:court_case, :citation])
  end

  def create
    record = CaseCitation.new(case_citation_params)
    if record.save
      render json: record, status: :created
    else
      render json: { errors: record.errors.full_messages }, status: :unprocessable_entity
    end
  end

  private

  def case_citation_params
    params.require(:case_citation).permit(
      :case_id,
      :citation_code,
      :notes
    )
  end
end