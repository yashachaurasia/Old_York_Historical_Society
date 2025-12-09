# app/policies/participation_policy.rb

class ParticipationPolicy < ApplicationPolicy
  def index?
    true
  end

  def show?
    true
  end

  def create?
    user.present?
  end

  def update?
    user.present?
  end

  def destroy?
    user.present?
  end

  def new?
    create?
  end

  def edit?
    update?
  end

  # ADD THIS METHOD:
  def search?
    user.present?  # Allow authenticated users to search
  end
end