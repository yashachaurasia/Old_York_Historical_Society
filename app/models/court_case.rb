class CourtCase < OyhsRecord
  self.table_name  = "courtCase"
  self.primary_key = "case_id"

  belongs_to :court, foreign_key: "court_id"

  has_one  :judgement, foreign_key: "case_id", dependent: :destroy

  has_many :case_accusations,
           class_name: "CaseAccusation",
           foreign_key: "case_id",
           dependent: :destroy

  has_many :accusations,
           through: :case_accusations,
           source: :accusation

  has_many :case_citations,
           class_name: "CaseCitation",
           foreign_key: "case_id",
           dependent: :destroy

  has_many :citations,
           through: :case_citations,
           source: :citation

  has_many :participations,
           foreign_key: "case_id",
           dependent: :destroy

  has_many :people,
           through: :participations,
           source: :person

  # Basic validations
  validates :court_id, presence: true
  
  # SQL triggers handle:
  # - case_created_date not in future (trg_validate_case_dates)
  # - case_updated_date >= case_created_date (CHECK constraint)
  # - Auto-updating case_updated_date on UPDATE (trg_case_update_timestamp)
  # - court_fees >= 0 (CHECK constraint)
end