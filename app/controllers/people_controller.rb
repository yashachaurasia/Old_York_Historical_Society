class PeopleController < ApplicationController
  before_action :set_person, only: [:show, :edit, :update, :destroy]

  def index
    @people = Person.order(:person_id)

    respond_to do |format|
      format.html # renders app/views/people/index.html.erb
      format.json { render json: @people }
    end
  end

  def show
    respond_to do |format|
      format.html # renders app/views/people/show.html.erb
      format.json { render json: @person }
    end
  end

  def new
    @person = Person.new
  end

  def edit
  end

  def create
    @person = Person.new(person_params)

    respond_to do |format|
      if @person.save
        format.html { redirect_to @person, notice: "Person was successfully created." }
        format.json { render json: @person, status: :created }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: { errors: @person.errors.full_messages }, status: :unprocessable_entity }
      end
    end
  end

  def update
    respond_to do |format|
      if @person.update(person_params)
        format.html { redirect_to @person, notice: "Person was successfully updated." }
        format.json { render json: @person }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: { errors: @person.errors.full_messages }, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    @person.destroy
    respond_to do |format|
      format.html { redirect_to people_url, notice: "Person was successfully deleted." }
      format.json { head :no_content }
    end
  end

  private

  def set_person
    @person = Person.find(params[:id])
  end

  def person_params
    params.require(:person).permit(
      :first_name, :middle_name, :last_name, :title,
      :age, :date_of_birth, :street, :unit, :city, :county,
      :state, :zip, :po_box, :occupation, :marital_status,
      :deceased, :date_of_death
    )
  end
end