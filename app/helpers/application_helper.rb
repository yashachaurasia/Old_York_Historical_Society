module ApplicationHelper
  def participation_path(case_id, person_id)
    show_participations_path(case_id: case_id, person_id: person_id)
  end
  
  def edit_participation_path(case_id, person_id)
    edit_participations_path(case_id: case_id, person_id: person_id)
  end
  
  def relationship_path(related_id, related_to)
    show_relationships_path(related_id: related_id, related_to: related_to)
  end
  
  def edit_relationship_path(related_id, related_to)
    edit_relationships_path(related_id: related_id, related_to: related_to)
  end
  
  def case_accusation_path(case_id, accusation_code)
    show_case_accusations_path(case_id: case_id, accusation_code: accusation_code)
  end
  
  def case_citation_path(case_id, citation_code)
    show_case_citations_path(case_id: case_id, citation_code: citation_code)
  end
end