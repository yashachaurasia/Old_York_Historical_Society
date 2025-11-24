class CourtCasesController < ApplicationController
  before_action :set_court_case, only: [:show, :edit, :update, :destroy]

  def index
    @court_cases = CourtCase.includes(:court).order(:case_id)

    respond_to do |format|
      format.html # app/views/court_cases/index.html.erb
      format.json { render json: @court_cases.as_json(include: :court) }
    end
  end

  def show
    respond_to do |format|
      format.html # app/views/court_cases/show.html.erb
      format.json do
        render json: @court_case.as_json(
          include: {
            court: {},
            judgement: {},
            people: { only: [:person_id, :first_name, :last_name] },
            accusations: {},
            citations: {}
          }
        )
      end
    end
  end

  def new
    @court_case = CourtCase.new
    @courts = Court.order(:name)
  end

  def edit
    @courts = Court.order(:name)
  end

  def create
    @court_case = CourtCase.new(court_case_params)
    @courts = Court.order(:name)

    respond_to do |format|
      if @court_case.save
        format.html { redirect_to @court_case, notice: "Court case was successfully created." }
        format.json { render json: @court_case, status: :created }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: { errors: @court_case.errors.full_messages }, status: :unprocessable_entity }
      end
    end
  end

  def update
    @courts = Court.order(:name)

    respond_to do |format|
      if @court_case.update(court_case_params)
        format.html { redirect_to @court_case, notice: "Court case was successfully updated." }
        format.json { render json: @court_case }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: { errors: @court_case.errors.full_messages }, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    @court_case.destroy
    respond_to do |format|
      format.html { redirect_to court_cases_url, notice: "Court case was successfully deleted." }
      format.json { head :no_content }
    end
  end

  private

  def set_court_case
    @court_case = CourtCase.find(params[:id])
  end

  # NOTE: column is case_created_sate in your DB, keeping that exact name
  def court_case_params
    params.require(:court_case).permit(
      :case_created_sate,
      :case_updated_date,
      :court_fees,
      :court_id
    )
  end
end