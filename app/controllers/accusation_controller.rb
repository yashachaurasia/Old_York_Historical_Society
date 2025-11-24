class AccusationsController < ApplicationController
  protect_from_forgery with: :null_session
  before_action :set_accusation, only: [:show, :update, :destroy]

  def index
    accusations = Accusation.order(:accusation_code)
    render json: accusations
  end

  def show
    render json: @accusation
  end

  def create
    accusation = Accusation.new(accusation_params)
    if accusation.save
      render json: accusation, status: :created
    else
      render json: { errors: accusation.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def update
    if @accusation.update(accusation_params)
      render json: @accusation
    else
      render json: { errors: @accusation.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def destroy
    @accusation.destroy
    head :no_content
  end

  private

  def set_accusation
    @accusation = Accusation.find(params[:id])
  end

  def accusation_params
    params.require(:accusation).permit(:accusation_code, :description)
  end
end