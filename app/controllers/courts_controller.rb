class CourtsController < ApplicationController
  protect_from_forgery with: :null_session
  before_action :set_court, only: [:show, :update, :destroy]

  def index
    courts = Court.order(:court_id)
    render json: courts
  end

  def show
    render json: @court
  end

  def create
    court = Court.new(court_params)
    if court.save
      render json: court, status: :created
    else
      render json: { errors: court.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def update
    if @court.update(court_params)
      render json: @court
    else
      render json: { errors: @court.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def destroy
    @court.destroy
    head :no_content
  end

  private

  def set_court
    @court = Court.find(params[:id])
  end

  def court_params
    params.require(:court).permit(
      :name, :city, :state, :country
    )
  end
end