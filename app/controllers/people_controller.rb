class PeopleController < ApplicationController
  require 'csv'

  before_action :set_person, only: [:show, :edit, :update, :destroy, :toggle_active, 
                                     :add_relationship, :delete_relationship]

  def index
    authorize Person
    
    @stats = StatisticsService.get_dashboard_stats;

    # Pagination setup
    page = params[:page].to_i
    page = 1 if page < 1
    per_page = 15
    offset = (page - 1) * per_page
    
    filters = {
      state:    params[:state],
      city:     params[:city],      # NEW
      search:   params[:search],
      active:   params[:active],
      deceased: params[:deceased],  # NEW
      limit:    per_page,
      offset:   offset
    }.compact
    
    # People list
    @people = PersonService.find_all(filters)

    # For state dropdown
    @states = PersonService.distinct_states

    # NEW: filtered total count for pagination
    count_filters = filters.except(:limit, :offset)
    @total_people = PersonService.count_all(count_filters)
    
    respond_to do |format|
      format.html
      format.csv do
        # For CSV, we want **all** filtered rows, not just the current page
        csv_filters = filters.except(:limit, :offset)
        people_for_export = PersonService.find_all(csv_filters)

        headers = [
          "person_id",
          "status",
          "first_name",
          "middle_name",
          "last_name",
          "suffix",
          "title",
          "alias",
          "date_of_birth",
          "age_estimate",
          "city",
          "county",
          "state",
          "zip",
          "deceased",
          "date_of_death",
          "active"
        ]

        csv_data = CSV.generate(headers: true) do |csv|
          csv << headers

          people_for_export.each do |p|
            dob = p['date_of_birth']
            age_estimate =
              if dob
                begin
                  ((Date.current - dob) / 365.25).floor
                rescue
                  nil
                end
              end

            csv << [
              p['person_id'],
              p['active'] ? "active" : "inactive",
              p['first_name'],
              p['middle_name'],
              p['last_name'],
              p['suffix'],
              p['title'],
              p['alias'],
              dob,
              age_estimate,
              p['city'],
              p['county'],
              p['state'],
              p['zip'],
              p['deceased'],
              p['date_of_death'],
              p['active']
            ]
          end
        end

        send_data csv_data,
                  filename: "people_#{Time.current.strftime('%Y%m%d_%H%M%S')}.csv",
                  type: "text/csv"
      end
    end
  end

  def show
    authorize Person
    
    # OPTIMIZED: Only call expensive stored procedures on show page
    @participations = PersonService.get_participations(@person['person_id'])
    @person_stats = PersonService.find_by_id_with_stats(@person['person_id'])
    @case_history = StoredProcedureService.get_person_history(@person['person_id'])

    @defendant_summary = PersonService.defendant_summary(@person['person_id'])
    
    # Load relationships for display
    @relationships = RelationshipService.find_bidirectional(@person['person_id'])
  end

  def new
    authorize Person
    @person = {}  # Simple empty hash - no relationships on create
  end

  def create
    authorize Person
    
    begin
      # Create person without relationships
      person_id = PersonService.create(person_params)
      redirect_to person_path(person_id), notice: 'Person was successfully created. You can now add relationships.'
    rescue => e
      flash.now[:alert] = "Error creating person: #{e.message}"
      @person = params[:person].to_unsafe_h
      @errors = [e.message]
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize Person
    # No relationships in edit form
  end

  def update
    authorize Person
    
    begin
      PersonService.update(@person['person_id'], person_params)
      redirect_to person_path(@person['person_id']), notice: 'Person was successfully updated.'
    rescue => e
      flash.now[:alert] = "Error updating person: #{e.message}"
      @errors = [e.message]
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize Person
    
    begin
      PersonService.delete(@person['person_id'])
      redirect_to people_url, notice: 'Person was successfully deleted.'
    rescue => e
      redirect_to people_url, alert: "Error deleting person: #{e.message}"
    end
  end

  def toggle_active
    authorize Person
    
    begin
      if @person['active']
        PersonService.deactivate(@person['person_id'])
        redirect_to person_path(@person['person_id']), notice: 'Person record has been deactivated.'
      else
        PersonService.activate(@person['person_id'])
        redirect_to person_path(@person['person_id']), notice: 'Person record has been reactivated.'
      end
    rescue => e
      redirect_to person_path(@person['person_id']), alert: "Error: #{e.message}"
    end
  end

  # NEW: Add a relationship from the show page
  def add_relationship
    authorize Person
    
    related_to = params[:related_to].to_i
    relation = params[:relation]
    
    if related_to.blank? || relation.blank?
      redirect_to person_path(@person['person_id']), alert: 'Please select a person and relationship type.'
      return
    end
    
    begin
      RelationshipService.create(
        related_id: @person['person_id'],
        related_to: related_to,
        relation: relation
      )
      redirect_to person_path(@person['person_id']), notice: 'Relationship added successfully.'
    rescue => e
      redirect_to person_path(@person['person_id']), alert: "Error: #{e.message}"
    end
  end

  # NEW: Delete a relationship
  def delete_relationship
    authorize Person
    
    related_to = params[:related_to].to_i
    
    begin
      RelationshipService.delete(@person['person_id'], related_to)
      redirect_to person_path(@person['person_id']), notice: 'Relationship removed successfully.'
    rescue => e
      redirect_to person_path(@person['person_id']), alert: "Error: #{e.message}"
    end
  end

  private

  def set_person
    @person = PersonService.find_by_id(params[:id])
    unless @person
      redirect_to people_path, alert: 'Person not found'
    end
  end

  def person_params
    params.require(:person).permit(
      :first_name, :middle_name, :last_name, :suffix, :title, :alias,
      :original_text, :age, :date_of_birth, :street, :unit, :city,
      :county, :state, :zip, :deceased, :date_of_death, :active
    ).to_h.symbolize_keys
  end
end