class CitationsController < ApplicationController
  before_action :set_citation, only: [:show, :edit, :update, :destroy]

  def index
    authorize Citation
    @citations = CitationService.find_all
  end

  def show
    authorize Citation
    @case_citations = CitationService.get_cases(@citation['citation_code'])
  end

  def new
    authorize Citation
    @citation = {}
  end

  def create
    authorize Citation
    
    begin
      CitationService.create(citation_params)
      redirect_to citation_path(citation_params[:citation_code]), 
                  notice: 'Citation was successfully created.'
    rescue => e
      flash.now[:alert] = "Error creating citation: #{e.message}"
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize Citation
  end

  def update
    authorize Citation
    
    begin
      CitationService.update(@citation['citation_code'], citation_params)
      redirect_to citation_path(@citation['citation_code']), 
                  notice: 'Citation was successfully updated.'
    rescue => e
      flash.now[:alert] = "Error updating citation: #{e.message}"
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize Citation
    
    begin
      CitationService.delete(@citation['citation_code'])
      redirect_to citations_url, notice: 'Citation was successfully deleted.'
    rescue => e
      redirect_to citations_url, alert: "Error deleting citation: #{e.message}"
    end
  end

  private

  def set_citation
    @citation = CitationService.find_by_code(params[:id])
    unless @citation
      redirect_to citations_path, alert: 'Citation not found'
    end
  end

  def citation_params
    params.require(:citation).permit(:citation_code, :description).to_h.symbolize_keys
  end
end