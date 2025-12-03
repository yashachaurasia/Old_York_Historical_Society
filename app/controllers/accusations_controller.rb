class AccusationsController < ApplicationController
  before_action :set_accusation, only: [:show, :edit, :update, :destroy]

  def index
    authorize Accusation
    @accusations = AccusationService.find_all
  end

  def show
    authorize Accusation
    @case_accusations = AccusationService.get_cases(@accusation['accusation_code'])
  end

  def new
    authorize Accusation
    @accusation = {}
  end

  def create
    authorize Accusation
    
    begin
      AccusationService.create(accusation_params)
      redirect_to accusation_path(accusation_params[:accusation_code]), 
                  notice: 'Accusation was successfully created.'
    rescue => e
      flash.now[:alert] = "Error creating accusation: #{e.message}"
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize Accusation
  end

  def update
    authorize Accusation
    
    begin
      AccusationService.update(@accusation['accusation_code'], accusation_params)
      redirect_to accusation_path(@accusation['accusation_code']), 
                  notice: 'Accusation was successfully updated.'
    rescue => e
      flash.now[:alert] = "Error updating accusation: #{e.message}"
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize Accusation
    
    begin
      AccusationService.delete(@accusation['accusation_code'])
      redirect_to accusations_url, notice: 'Accusation was successfully deleted.'
    rescue => e
      redirect_to accusations_url, alert: "Error deleting accusation: #{e.message}"
    end
  end

  private

  def set_accusation
    @accusation = AccusationService.find_by_code(params[:id])
    unless @accusation
      redirect_to accusations_path, alert: 'Accusation not found'
    end
  end

  def accusation_params
    params.require(:accusation).permit(:accusation_code, :description).to_h.symbolize_keys
  end
end