# app/helpers/research_helper.rb
module ResearchHelper
  def research_csv_path_for(section)
    research_path(request.query_parameters.merge(format: :csv, section: section))
  end
end