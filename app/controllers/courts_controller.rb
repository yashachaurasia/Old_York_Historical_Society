class CourtsController < ApplicationController
  before_action :set_court, only: [:show, :edit, :update, :destroy, :toggle_active]

  def index
    authorize Court

    @stats = StatisticsService.get_dashboard_stats

    # Pagination setup
    page = params[:page].to_i
    page = 1 if page < 1
    per_page = 15
    offset = (page - 1) * per_page

    # Add filters support
    filters = {
      state: params[:state],
      city:  params[:city],
      limit: per_page,
      offset: offset
    }.compact
    
    @courts = CourtService.find_all(filters)
  end

  def show
    authorize Court

    # Basic case list for this court
    @court_cases = CourtService.get_cases(@court['court_id'])

    # Enrich each case with summary info from case_summary view
    @court_cases.each do |case_row|
      summary = CourtService.get_case_summary(case_row['case_id'])
      case_row.merge!(summary) if summary.present?
    end
  end

  def new
    authorize Court
    @court = {}
  end

  def create
    authorize Court
    
    begin
      court_id = CourtService.create(court_params)
      redirect_to court_path(court_id), notice: 'Court was successfully created.'
    rescue => e
      flash.now[:alert] = "Error creating court: #{e.message}"
      @court = court_params
      @errors = [e.message]
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize Court
  end

  def update
    authorize Court
    
    begin
      CourtService.update(@court['court_id'], court_params)
      redirect_to court_path(@court['court_id']), notice: 'Court was successfully updated.'
    rescue => e
      flash.now[:alert] = "Error updating court: #{e.message}"
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize Court
    
    begin
      CourtService.delete(@court['court_id'])
      redirect_to courts_url, notice: 'Court was successfully deleted.'
    rescue => e
      redirect_to courts_url, alert: "Error deleting court: #{e.message}"
    end
  end
  
  # NEW: Toggle active status
  def toggle_active
    authorize Court
    
    begin
      if @court['active']
        CourtService.deactivate(@court['court_id'])
        redirect_to court_path(@court['court_id']), notice: 'Court has been deactivated.'
      else
        CourtService.activate(@court['court_id'])
        redirect_to court_path(@court['court_id']), notice: 'Court has been reactivated.'
      end
    rescue => e
      redirect_to court_path(@court['court_id']), alert: "Error: #{e.message}"
    end
  end

  private

  def set_court
    @court = CourtService.find_by_id(params[:id])
    unless @court
      redirect_to courts_path, alert: 'Court not found'
    end
  end

  def court_params
    params.require(:court).permit(:name, :court_code, :city, :state, :county, :active).to_h.symbolize_keys
  end
end