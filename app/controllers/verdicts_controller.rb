class VerdictsController < ApplicationController
  require 'csv'
  before_action :set_verdict, only: [:show, :edit, :update, :destroy, :toggle_active]

  def index
    authorize Verdict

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
    
    @verdicts = VerdictService.find_all(filters)

    # Filtered total (no limit/offset)
    count_filters    = filters.except(:limit, :offset)
    @total_verdicts  = VerdictService.count_all(count_filters)

    respond_to do |format|
      format.html

      # Single CSV export: all filtered verdicts (or all if no filters)
      format.csv do
        export_filters = {
          active: params[:active],
          search: params[:search]
        }.compact

        rows     = VerdictService.find_all(export_filters)  # no pagination
        filename = "verdicts_#{Date.current}.csv"

        csv_data = CSV.generate(headers: true) do |csv|
          csv << ['verdict_code', 'name', 'category', 'active', 'judgement_count']

          rows.each do |row|
            csv << [
              row['verdict_code'],
              row['name'],
              row['category'],
              (row['active'] ? 'true' : 'false'),
              row['judgement_count']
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
      @verdict = verdict_params
      @errors = [e.message]
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize Verdict
  end

  def update
    authorize Verdict
    
    begin
      # Use original code from params or fallback to current code
      original_code = verdict_params[:original_verdict_code] || @verdict['verdict_code']
      VerdictService.update(original_code, verdict_params)

      redirect_to verdict_path(@verdict['verdict_code']), 
                  notice: 'Verdict was successfully updated.'
    rescue => e
      flash.now[:alert] = "Error updating verdict: #{e.message}"
      @errors = [e.message]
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

  # NEW: Toggle active status
  def toggle_active
    authorize Verdict
    
    begin
      if @verdict['active']
        VerdictService.deactivate(@verdict['verdict_code'])
        redirect_to verdict_path(@verdict['verdict_code']), notice: 'Verdict has been deactivated.'
      else
        VerdictService.activate(@verdict['verdict_code'])
        redirect_to verdict_path(@verdict['verdict_code']), notice: 'Verdict has been reactivated.'
      end
    rescue => e
      redirect_to verdict_path(@verdict['verdict_code']), alert: "Error: #{e.message}"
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
    # Add :active to permitted params
    params.require(:verdict).permit(:verdict_code, :name, :category, :active).to_h.symbolize_keys
  end
end