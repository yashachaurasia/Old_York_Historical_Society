class Accusation < OyhsRecord
  self.table_name  = "accusation"
  self.primary_key = "accusation_code"

  validates :accusation_code, 
            presence: true,
            format: { with: /\A[A-Z_-]+\z/, message: "must be A–Z, _ or -, no spaces" }

  validates :description, presence: true
  
  has_many :case_accusations,
           class_name: "CaseAccusation",
           foreign_key: "accusation_code",
           primary_key: "accusation_code",
           dependent: :destroy

  has_many :court_cases,
           through: :case_accusations,
           source: :court_case
  
  # SQL handles:
  # - description length >= 10 (CHECK constraint)
end