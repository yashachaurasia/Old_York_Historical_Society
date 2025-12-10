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

    # Filters (including court_code + active)
    filters = {
      court_code: params[:court_code],
      city:       params[:city],
      state:      params[:state],
      active:     params[:active],
      limit:      per_page,
      offset:     offset
    }.compact

    # NEW: filtered total count for pagination
    count_filters   = filters.except(:limit, :offset)
    @total_courts   = CourtService.count_all(count_filters)

    
    @courts = CourtService.find_all(filters)

    respond_to do |format|
      format.html
      format.csv do
        # For CSV: ignore pagination → export ALL matching courts
        csv_filters = filters.except(:limit, :offset)
        courts_for_export = CourtService.find_all(csv_filters)

        headers = %w[
          court_id
          status
          court_code
          name
          city
          county
          state
          case_count
        ]

        csv_data = CSV.generate(headers: true) do |csv|
          csv << headers

          courts_for_export.each do |c|
            csv << [
              c['court_id'],
              c['active'] ? 'active' : 'inactive',
              c['court_code'],
              c['name'],
              c['city'],
              c['county'],
              c['state'],
              c['case_count'].to_i
            ]
          end
        end

        send_data csv_data,
                  filename: "courts_#{Time.current.strftime('%Y%m%d_%H%M%S')}.csv",
                  type: 'text/csv'
      end
    end

  end

  def show
    authorize Court

    # Pagination setup
    page = params[:page].to_i
    page = 1 if page < 1
    per_page = 20  # Show 20 cases per page
    offset = (page - 1) * per_page

    # Get paginated cases
    @court_cases = CourtService.get_cases(@court['court_id'], limit: per_page, offset: offset)

    # Enrich each case with summary (now only 20 queries instead of 500!)
    @court_cases.each do |case_row|
      summary = CourtService.get_case_summary(case_row['case_id'])
      case_row.merge!(summary) if summary.present?
    end

    # Get total count for pagination
    @total_cases = CourtService.count_cases_for_court(@court['court_id'])
    @page = page
    @per_page = per_page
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