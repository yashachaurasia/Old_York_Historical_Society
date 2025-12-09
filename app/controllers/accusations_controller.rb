class AccusationsController < ApplicationController
  require 'csv'
  before_action :set_accusation, only: [:show, :edit, :update, :destroy, :toggle_active]

  def index
    authorize Accusation

    @stats = StatisticsService.get_dashboard_stats

    # Pagination setup
    page = params[:page].to_i
    page = 1 if page < 1
    per_page = 15
    offset = (page - 1) * per_page

    # Filters
    filters = {
      active: params[:active],
      search: params[:search],
      limit:  per_page,
      offset: offset
    }.compact

    @accusations = AccusationService.find_all(filters)

    # NEW: filtered total for pagination
    count_filters       = filters.except(:limit, :offset)
    @total_accusations  = AccusationService.count_all(count_filters)

    respond_to do |format|
      format.html

      # SINGLE EXPORT: always export all filtered rows (ignores pagination)
      format.csv do
        export_filters = {
          active: params[:active],
          search: params[:search]
        }.compact

        rows = AccusationService.find_all(export_filters)  # no limit/offset here
        filename = "accusations_#{Date.current}.csv"

        csv_data = CSV.generate(headers: true) do |csv|
          csv << ['accusation_code', 'description', 'active', 'case_count']

          rows.each do |row|
            csv << [
              row['accusation_code'],
              row['description'],
              (row['active'] ? 'true' : 'false'),
              row['case_count']
            ]
          end
        end

        send_data csv_data,
                  filename: filename,
                  type: 'text/csv'
      end
    end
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
      @accusation = accusation_params
      @errors = [e.message]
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
      @errors = [e.message]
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

  # NEW: Toggle active status
  def toggle_active
    authorize Accusation
    
    begin
      if @accusation['active']
        AccusationService.deactivate(@accusation['accusation_code'])
        redirect_to accusation_path(@accusation['accusation_code']), notice: 'Accusation has been deactivated.'
      else
        AccusationService.activate(@accusation['accusation_code'])
        redirect_to accusation_path(@accusation['accusation_code']), notice: 'Accusation has been reactivated.'
      end
    rescue => e
      redirect_to accusation_path(@accusation['accusation_code']), alert: "Error: #{e.message}"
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
    # Add :active to permitted params
    params.require(:accusation).permit(:accusation_code, :description, :active).to_h.symbolize_keys
  end
end