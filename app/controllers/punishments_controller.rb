class PunishmentsController < ApplicationController
  before_action :set_punishment, only: [:show, :edit, :update, :destroy]

  def index
    authorize Punishment
    @punishments = PunishmentService.find_all
  end

  def show
    authorize Punishment
    @judgements = PunishmentService.get_judgements(@punishment['punishment_code'])
  end

  def new
    authorize Punishment
    @punishment = {}
  end

  def create
    authorize Punishment
    
    begin
      PunishmentService.create(punishment_params)
      redirect_to punishment_path(punishment_params[:punishment_code]), 
                  notice: 'Punishment was successfully created.'
    rescue => e
      flash.now[:alert] = "Error creating punishment: #{e.message}"
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize Punishment
  end

  def update
    authorize Punishment
    
    begin
      PunishmentService.update(@punishment['punishment_code'], punishment_params)
      redirect_to punishment_path(@punishment['punishment_code']), 
                  notice: 'Punishment was successfully updated.'
    rescue => e
      flash.now[:alert] = "Error updating punishment: #{e.message}"
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize Punishment
    
    begin
      PunishmentService.delete(@punishment['punishment_code'])
      redirect_to punishments_url, notice: 'Punishment was successfully deleted.'
    rescue => e
      redirect_to punishments_url, alert: "Error deleting punishment: #{e.message}"
    end
  end

  private

  def set_punishment
    @punishment = PunishmentService.find_by_code(params[:id])
    unless @punishment
      redirect_to punishments_path, alert: 'Punishment not found'
    end
  end

  def punishment_params
    params.require(:punishment).permit(
      :punishment_code, :description, :fine_amount
    ).to_h.symbolize_keys
  end
end