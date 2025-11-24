class JudgementsController < ApplicationController
  protect_from_forgery with: :null_session
  before_action :set_judgement, only: [:show, :update, :destroy]

  def index
    judgements = Judgement.includes(:court_case, :verdict, :punishment).order(:case_id)
    render json: judgements.as_json(include: [:court_case, :verdict, :punishment])
  end

  def show
    render json: @judgement.as_json(include: [:court_case, :verdict, :punishment])
  end

  def create
    judgement = Judgement.new(judgement_params)
    if judgement.save
      render json: judgement, status: :created
    else
      render json: { errors: judgement.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def update
    if @judgement.update(judgement_params)
      render json: @judgement
    else
      render json: { errors: @judgement.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def destroy
    @judgement.destroy
    head :no_content
  end

  private

  def set_judgement
    # primary key is case_id
    @judgement = Judgement.find(params[:id])
  end

  def judgement_params
    params.require(:judgement).permit(
      :case_id,
      :verdict_by,
      :judgement_date,
      :is_final,
      :verdict_code,
      :punishment_code
    )
  end
end