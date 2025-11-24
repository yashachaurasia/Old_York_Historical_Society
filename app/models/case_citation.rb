class CaseCitation < ApplicationRecord
  self.table_name = "caseCitation"
  # Composite PK (case_id, citation_code)
  self.primary_key = nil

  belongs_to :court_case,
             class_name: "CourtCase",
             foreign_key: "case_id"

  belongs_to :citation,
             class_name: "Citation",
             foreign_key: "citation_code",
             primary_key: "citation_code"
end