class CitationsController < ApplicationController
  require 'csv'
  before_action :set_citation, only: [:show, :edit, :update, :destroy, :toggle_active]
  
  def index
    authorize Citation

    @stats = StatisticsService.get_dashboard_stats;

    # Pagination setup
    page = params[:page].to_i
    page = 1 if page < 1
    per_page = 15
    offset = (page - 1) * per_page

    # Filters for this page
    filters = {
      active: params[:active],
      search: params[:search],
      limit:  per_page,
      offset: offset
    }.compact
    
    @citations = CitationService.find_all(filters)

    # Filtered total (no limit/offset)
    count_filters      = filters.except(:limit, :offset)
    @total_citations   = CitationService.count_all(count_filters)

    respond_to do |format|
      format.html

      # Single export: all filtered rows (or all if no filters)
      format.csv do
        export_filters = {
          active: params[:active],
          search: params[:search]
        }.compact

        rows     = CitationService.find_all(export_filters) # no pagination
        filename = "citations_#{Date.current}.csv"

        csv_data = CSV.generate(headers: true) do |csv|
          csv << ['citation_code', 'description', 'active', 'case_count']

          rows.each do |row|
            csv << [
              row['citation_code'],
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
    authorize Citation
    @case_citations = CitationService.get_cases(@citation['citation_code'])
  end

  def new
    authorize Citation
    @citation = {}
  end

  def create
    authorize Citation
    
    begin
      CitationService.create(citation_params)
      redirect_to citation_path(citation_params[:citation_code]), 
                  notice: 'Citation was successfully created.'
    rescue => e
      flash.now[:alert] = "Error creating citation: #{e.message}"
      @citation = citation_params
      @errors = [e.message]
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize Citation
  end

  def update
    authorize Citation
    
    begin
      CitationService.update(@citation['citation_code'], citation_params)
      redirect_to citation_path(@citation['citation_code']), 
                  notice: 'Citation was successfully updated.'
    rescue => e
      flash.now[:alert] = "Error updating citation: #{e.message}"
      @errors = [e.message]
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize Citation
    
    begin
      CitationService.delete(@citation['citation_code'])
      redirect_to citations_url, notice: 'Citation was successfully deleted.'
    rescue => e
      redirect_to citations_url, alert: "Error deleting citation: #{e.message}"
    end
  end

  # NEW: Toggle active status
  def toggle_active
    authorize Citation
    
    begin
      if @citation['active']
        CitationService.deactivate(@citation['citation_code'])
        redirect_to citation_path(@citation['citation_code']), notice: 'Citation has been deactivated.'
      else
        CitationService.activate(@citation['citation_code'])
        redirect_to citation_path(@citation['citation_code']), notice: 'Citation has been reactivated.'
      end
    rescue => e
      redirect_to citation_path(@citation['citation_code']), alert: "Error: #{e.message}"
    end
  end

  private

  def set_citation
    @citation = CitationService.find_by_code(params[:id])
    unless @citation
      redirect_to citations_path, alert: 'Citation not found'
    end
  end

  def citation_params
    # Add :active to permitted params
    params.require(:citation).permit(:citation_code, :description, :active).to_h.symbolize_keys
  end
end