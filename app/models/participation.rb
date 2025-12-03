class Participation < OyhsRecord
  self.table_name  = "participation"
  self.primary_keys = :case_id, :person_id rescue nil  # composite PK

  belongs_to :court_case,
             class_name: "CourtCase",
             foreign_key: "case_id"

  belongs_to :person,
             class_name: "Person",
             foreign_key: "person_id"

  # Basic validations
  validates :participant_type, presence: true
  
  # SQL handles:
  # - participant_type CHECK constraint (must be in allowed list)
  # - Composite PRIMARY KEY prevents duplicate (case_id, person_id)
end