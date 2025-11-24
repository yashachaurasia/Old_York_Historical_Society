class PunishmentsController < ApplicationController
  protect_from_forgery with: :null_session
  before_action :set_punishment, only: [:show, :update, :destroy]

  def index
    punishments = Punishment.order(:punishment_code)
    render json: punishments
  end

  def show
    render json: @punishment
  end

  def create
    punishment = Punishment.new(punishment_params)
    if punishment.save
      render json: punishment, status: :created
    else
      render json: { errors: punishment.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def update
    if @punishment.update(punishment_params)
      render json: @punishment
    else
      render json: { errors: @punishment.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def destroy
    @punishment.destroy
    head :no_content
  end

  private

  def set_punishment
    @punishment = Punishment.find(params[:id])
  end

  def punishment_params
    params.require(:punishment).permit(:punishment_code, :description, :fine_amount)
  end
end