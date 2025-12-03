class RelationshipsController < ApplicationController
  before_action :set_relationship, only: [:show, :edit, :update, :destroy]

  def index
    authorize Relationship
    filters = {
      person_id: params[:person_id],
      relation: params[:relation]
    }.compact
    
    @relationships = RelationshipService.find_all(filters)
  end

  def show
    authorize Relationship
  end

  def new
    authorize Relationship
    @relationship = {}
    @people = PersonService.find_all
  end

  def create
    authorize Relationship
    
    begin
      RelationshipService.create(relationship_params)
      redirect_to relationships_url, notice: 'Relationship was successfully created.'
    rescue => e
      flash.now[:alert] = "Error creating relationship: #{e.message}"
      @people = PersonService.find_all
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize Relationship
    @people = PersonService.find_all
  end

  def update
    authorize Relationship
    
    begin
      RelationshipService.update(params[:related_id], params[:related_to], relationship_params)
      redirect_to relationships_url, notice: 'Relationship was successfully updated.'
    rescue => e
      flash.now[:alert] = "Error updating relationship: #{e.message}"
      @people = PersonService.find_all
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize Relationship
    
    begin
      RelationshipService.delete(params[:related_id], params[:related_to])
      redirect_to relationships_url, notice: 'Relationship was successfully deleted.'
    rescue => e
      redirect_to relationships_url, alert: "Error deleting relationship: #{e.message}"
    end
  end

  private

  def set_relationship
    @relationship = RelationshipService.find_by_composite_key(params[:related_id], params[:related_to])
    unless @relationship
      redirect_to relationships_path, alert: 'Relationship not found'
    end
  end

  def relationship_params
    params.require(:relationship).permit(
      :related_id, :related_to, :relation
    ).to_h.symbolize_keys
  end
end