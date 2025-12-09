class PunishmentsController < ApplicationController
  require 'csv'
  before_action :set_punishment, only: [:show, :edit, :update, :destroy, :toggle_active]

  def index
    authorize Punishment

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
      
    @punishments = PunishmentService.find_all(filters)

    # Filtered total (no limit/offset)
    count_filters       = filters.except(:limit, :offset)
    @total_punishments  = PunishmentService.count_all(count_filters)

    respond_to do |format|
      format.html

      # Single CSV export: all filtered punishments (or all if no filters)
      format.csv do
        export_filters = {
          active: params[:active],
          search: params[:search]
        }.compact

        rows     = PunishmentService.find_all(export_filters)  # no pagination
        filename = "punishments_#{Date.current}.csv"

        csv_data = CSV.generate(headers: true) do |csv|
          csv << ['punishment_code', 'description', 'active', 'judgement_count']

          rows.each do |row|
            csv << [
              row['punishment_code'],
              row['description'],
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
      @punishment = punishment_params
      @errors = [e.message]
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
      @errors = [e.message]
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

  # NEW: Toggle active status
  def toggle_active
    authorize Punishment
    
    begin
      if @punishment['active']
        PunishmentService.deactivate(@punishment['punishment_code'])
        redirect_to punishment_path(@punishment['punishment_code']), notice: 'Punishment has been deactivated.'
      else
        PunishmentService.activate(@punishment['punishment_code'])
        redirect_to punishment_path(@punishment['punishment_code']), notice: 'Punishment has been reactivated.'
      end
    rescue => e
      redirect_to punishment_path(@punishment['punishment_code']), alert: "Error: #{e.message}"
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
    # Add :active and :fine_amount to permitted params
    params.require(:punishment).permit(
      :punishment_code, :description, :active
    ).to_h.symbolize_keys
  end
end