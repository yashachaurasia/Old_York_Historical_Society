class Court < OyhsRecord
  self.table_name  = "court"
  self.primary_key = "court_id"

  has_many :court_cases,
           class_name: "CourtCase",
           foreign_key: "court_id",
           dependent: :nullify

  # Basic validations
  validates :name, presence: true
  validates :city, presence: true
  validates :state, presence: true
  
  # SQL handles unique constraint on (name, city, state)
end
