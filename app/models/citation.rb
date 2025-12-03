class Citation < OyhsRecord
  self.table_name  = "citation"
  self.primary_key = "citation_code"

  has_many :case_citations,
           class_name: "CaseCitation",
           foreign_key: "citation_code",
           primary_key: "citation_code",
           dependent: :destroy

  has_many :court_cases,
           through: :case_citations,
           source: :court_case
  
  # SQL handles:
  # - description length >= 2 (CHECK constraint)
end