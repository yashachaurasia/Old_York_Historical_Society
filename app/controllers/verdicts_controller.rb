class VerdictsController < ApplicationController
  protect_from_forgery with: :null_session
  before_action :set_verdict, only: [:show, :update, :destroy]

  def index
    verdicts = Verdict.order(:verdict_code)
    render json: verdicts
  end

  def show
    render json: @verdict
  end

  def create
    verdict = Verdict.new(verdict_params)
    if verdict.save
      render json: verdict, status: :created
    else
      render json: { errors: verdict.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def update
    if @verdict.update(verdict_params)
      render json: @verdict
    else
      render json: { errors: @verdict.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def destroy
    @verdict.destroy
    head :no_content
  end

  private

  def set_verdict
    @verdict = Verdict.find(params[:id])
  end

  def verdict_params
    params.require(:verdict).permit(:verdict_code, :name, :category)
  end
end