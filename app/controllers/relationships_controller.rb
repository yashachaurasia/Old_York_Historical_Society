# app/controllers/relationships_controller.rb

class RelationshipsController < ApplicationController
  require 'csv'
  before_action :set_person, only: [:search, :search_stats, :create, :destroy]
  before_action :set_relationship, only: [:show, :edit, :update]

  # List all relationships (standalone page)
  def index
    authorize Relationship

    @stats = StatisticsService.get_dashboard_stats

    # Pagination setup
    page     = params[:page].to_i
    page     = 1 if page < 1
    per_page = 15
    offset   = (page - 1) * per_page

    # Base filters (no pagination keys)
    base_filters = {
      person_id: params[:person_id].presence&.to_i,
      relation:  params[:relation].presence,
      search:    params[:search].presence
    }.compact

    # Only call find_bidirectional if a specific person_id is provided
    if base_filters[:person_id]
      @relationships = RelationshipService.find_bidirectional(base_filters[:person_id])
    else
      @relationships = []
    end

    # Main table data (with pagination)
    @relationships_all = RelationshipService.find_all(
      base_filters.merge(limit: per_page, offset: offset)
    )

    # Filtered total (no limit/offset)
    @total_relationships = RelationshipService.count_all(base_filters)

    respond_to do |format|
      format.html
      format.csv do
        # Export ALL rows that match the current filters (ignoring pagination)
        rows = RelationshipService.find_all(base_filters)

        csv_data = CSV.generate(headers: true) do |csv|
          csv << [
            'related_id',
            'related_to',
            'relation',
            'person1_name',
            'person1_city',
            'person1_state',
            'person2_name',
            'person2_city',
            'person2_state'
          ]

          rows.each do |r|
            csv << [
              r['related_id'],
              r['related_to'],
              r['relation'],
              r['person1_name'],
              r['person1_city'],
              r['person1_state'],
              r['person2_name'],
              r['person2_city'],
              r['person2_state']
            ]
          end
        end

        send_data csv_data,
                  filename: "relationships_#{Date.current}.csv",
                  type: 'text/csv'
      end
    end
  end

  def show
    authorize Relationship
  end

  def new
    authorize Relationship
    @relationship = {}
    @people = PersonService.find_bidirectional
  end

  def edit
    authorize Relationship
    @people = PersonService.find_bidirectional
  end

  def update
    authorize Relationship
    
    begin
      RelationshipService.update(params[:related_id], params[:related_to], relationship_params)
      redirect_to relationships_url, notice: 'Relationship was successfully updated.'
    rescue => e
      flash.now[:alert] = "Error updating relationship: #{e.message}"
      @people = PersonService.find_bidirectional
      render :edit, status: :unprocessable_entity
    end
  end

  # ========================================
  # NESTED ROUTES UNDER /people/:person_id/relationships
  # ========================================

  # Search for available people to add as relationships
  # GET /people/:person_id/relationships/search
  def search
    # Log the request
    Rails.logger.info "=== RELATIONSHIP SEARCH REQUEST ==="
    Rails.logger.info "Person ID: #{params[:person_id]}"
    Rails.logger.info "Search type: #{params[:type]}"
    Rails.logger.info "Query: #{params[:q]}"
    
    authorize Relationship
    
    # Get search parameters
    query_type = params[:type] || 'quick'
    
    results = case query_type
    when 'quick'
      # Simple name search
      Rails.logger.info "Performing quick search for: #{params[:q]}"
      RelationshipService.quick_search(@person['person_id'], params[:q])
    when 'location'
      RelationshipService.search_by_location(
        @person['person_id'],
        state: params[:state],
        city: params[:city]
      )
    when 'age'
      RelationshipService.search_by_age_group(
        @person['person_id'],
        min_age: params[:min_age],
        max_age: params[:max_age]
      )
    when 'living'
      RelationshipService.search_living_people(
        @person['person_id'],
        query: params[:q]
      )
    when 'deceased'
      RelationshipService.search_deceased_people(
        @person['person_id'],
        query: params[:q]
      )
    when 'advanced'
      RelationshipService.advanced_search(
        @person['person_id'],
        name: params[:name],
        state: params[:state],
        city: params[:city],
        deceased: params[:deceased]
      )
    else
      RelationshipService.search_available_people(
        @person['person_id'],
        params.permit(:name, :state, :city, :min_age, :max_age, :deceased, :birth_year, :limit)
      )
    end
    
    Rails.logger.info "Found #{results.length} results"
    
    render json: {
      success: true,
      count: results.length,
      search_type: query_type,
      person_id: @person['person_id'],
      results: results
    }
  rescue => e
    Rails.logger.error("Relationship search error: #{e.message}")
    Rails.logger.error(e.backtrace.join("\n"))
    
    render json: {
      success: false,
      error: e.message,
      results: []
    }, status: :unprocessable_entity
  end
  
  # Get search statistics
  # GET /people/:person_id/relationships/search_stats
  def search_stats
    authorize Relationship
    
    stats = RelationshipService.search_stats(@person['person_id'])
    
    render json: {
      success: true,
      person_id: @person['person_id'],
      stats: stats
    }
  rescue => e
    render json: {
      success: false,
      error: e.message
    }, status: :unprocessable_entity
  end
  
  # Create a relationship (from person show/edit page)
  # POST /people/:person_id/relationships
  def create
    authorize Relationship
    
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
      
      # Redirect back to the page they came from (show or edit)
      redirect_back(
        fallback_location: person_path(@person['person_id']),
        notice: 'Relationship added successfully.'
      )
    rescue => e
      redirect_back(
        fallback_location: person_path(@person['person_id']),
        alert: "Error: #{e.message}"
      )
    end
  end
  
  # Delete a relationship (from person show/edit page)
  # DELETE /people/:person_id/relationships/:id
  def destroy
    authorize Relationship
    
    related_to = params[:id].to_i
    
    begin
      RelationshipService.delete(@person['person_id'], related_to)
      
      # Redirect back to the page they came from (show or edit)
      redirect_back(
        fallback_location: person_path(@person['person_id']),
        notice: 'Relationship removed successfully.'
      )
    rescue => e
      redirect_back(
        fallback_location: person_path(@person['person_id']),
        alert: "Error: #{e.message}"
      )
    end
  end
  
  private
  
  # Set person for nested routes
  def set_person
    @person = PersonService.find_by_id(params[:person_id])
    unless @person
      respond_to do |format|
        format.html { redirect_to people_path, alert: 'Person not found' }
        format.json { render json: { success: false, error: 'Person not found' }, status: :not_found }
      end
    end
  end

  # Set relationship for standalone routes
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

# ========================================
# UPDATE config/routes.rb:
# ========================================
# Rails.application.routes.draw do
#   # Standalone relationship routes (for index, show, edit pages)
#   resources :relationships, only: [:index, :show, :edit, :update] do
#     # Custom routes if needed
#   end
#   
#   resources :people do
#     collection do
#       get :search  # General person search
#     end
#     member do
#       patch :toggle_active
#     end
#     
#     # Nested relationship routes (for person show/edit pages)
#     resources :relationships, only: [:create, :destroy] do
#       collection do
#         get :search         # Relationship-specific search
#         get :search_stats   # Search statistics
#       end
#     end
#   end
# end
#
# This creates routes like:
# GET    /relationships                               - List all relationships
# GET    /relationships/:related_id/:related_to       - Show relationship
# GET    /relationships/:related_id/:related_to/edit  - Edit relationship
# PATCH  /relationships/:related_id/:related_to       - Update relationship
#
# GET    /people/:person_id/relationships/search      - Search available people
# GET    /people/:person_id/relationships/search_stats - Get search statistics
# POST   /people/:person_id/relationships             - Create relationship
# DELETE /people/:person_id/relationships/:id         - Delete relationship