class ParticipationsController < ApplicationController
  protect_from_forgery with: :null_session

  def index
    records = Participation.includes(:court_case, :person).all
    render json: records.as_json(include: [:court_case, :person])
  end

  def create
    record = Participation.new(participation_params)
    if record.save
      render json: record, status: :created
    else
      render json: { errors: record.errors.full_messages }, status: :unprocessable_entity
    end
  end

  private

  def participation_params
    params.require(:participation).permit(
      :case_id,
      :person_id,
      :participant_type,
      :proxy
    )
  end
end