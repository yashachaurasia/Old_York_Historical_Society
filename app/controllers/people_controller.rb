class PeopleController < ApplicationController
  before_action :set_person, only: [:show, :edit, :update, :destroy]

  def index
    authorize Person
    filters = {
      deceased: params[:deceased],
      state: params[:state],
      search: params[:search]
    }.compact
    
    @people = PersonService.find_all(filters)
  end

  def show
    authorize Person
    @participations = PersonService.get_participations(@person['person_id'])
  end

  def new
    authorize Person
    @person = {}
  end

  def create
    authorize Person
    
    begin
      person_id = PersonService.create(person_params)
      redirect_to person_path(person_id), notice: 'Person was successfully created.'
    rescue => e
      flash.now[:alert] = "Error creating person: #{e.message}"
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize Person
  end

  def update
    authorize Person
    
    begin
      PersonService.update(@person['person_id'], person_params)
      redirect_to person_path(@person['person_id']), notice: 'Person was successfully updated.'
    rescue => e
      flash.now[:alert] = "Error updating person: #{e.message}"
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
      :county, :state, :zip, :deceased, :date_of_death
    ).to_h.symbolize_keys
  end
end