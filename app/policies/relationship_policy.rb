# app/policies/relationship_policy.rb

class RelationshipPolicy < ApplicationPolicy
  def index?
    true  # or your logic
  end

  def show?
    true  # or your logic
  end

  def create?
    user.present?  # or your logic
  end

  def update?
    user.present?  # or your logic
  end

  def destroy?
    user.present?  # or your logic
  end

  def new?
    create?
  end

  def edit?
    update?
  end

  # ADD THESE NEW METHODS:
  def search?
    user.present?  # Allow authenticated users to search
  end

  def search_stats?
    user.present?  # Allow authenticated users to view stats
  end
end