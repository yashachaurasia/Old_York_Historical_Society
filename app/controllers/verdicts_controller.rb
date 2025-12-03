class VerdictsController < ApplicationController
  before_action :set_verdict, only: [:show, :edit, :update, :destroy]

  def index
    authorize Verdict
    @verdicts = VerdictService.find_all
  end

  def show
    authorize Verdict
    @judgements = VerdictService.get_judgements(@verdict['verdict_code'])
  end

  def new
    authorize Verdict
    @verdict = {}
  end

  def create
    authorize Verdict
    
    begin
      VerdictService.create(verdict_params)
      redirect_to verdict_path(verdict_params[:verdict_code]), 
                  notice: 'Verdict was successfully created.'
    rescue => e
      flash.now[:alert] = "Error creating verdict: #{e.message}"
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize Verdict
  end

  def update
    authorize Verdict
    
    begin
      VerdictService.update(@verdict['verdict_code'], verdict_params)
      redirect_to verdict_path(@verdict['verdict_code']), 
                  notice: 'Verdict was successfully updated.'
    rescue => e
      flash.now[:alert] = "Error updating verdict: #{e.message}"
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize Verdict
    
    begin
      VerdictService.delete(@verdict['verdict_code'])
      redirect_to verdicts_url, notice: 'Verdict was successfully deleted.'
    rescue => e
      redirect_to verdicts_url, alert: "Error deleting verdict: #{e.message}"
    end
  end

  private

  def set_verdict
    @verdict = VerdictService.find_by_code(params[:id])
    unless @verdict
      redirect_to verdicts_path, alert: 'Verdict not found'
    end
  end

  def verdict_params
    params.require(:verdict).permit(:verdict_code, :name, :category).to_h.symbolize_keys
  end
end