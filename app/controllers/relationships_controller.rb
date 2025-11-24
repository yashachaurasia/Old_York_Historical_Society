class RelationshipsController < ApplicationController
  protect_from_forgery with: :null_session

  def index
    rels = Relationship.includes(:person, :related_person).all
    render json: rels.as_json(include: [:person, :related_person])
  end

  def create
    rel = Relationship.new(relationship_params)
    if rel.save
      render json: rel, status: :created
    else
      render json: { errors: rel.errors.full_messages }, status: :unprocessable_entity
    end
  end

  private

  def relationship_params
    params.require(:relationship).permit(
      :related_id,
      :related_to,
      :relation
    )
  end
end