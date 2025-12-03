class Person < OyhsRecord
  self.table_name  = "person"
  self.primary_key = "person_id"

  # Associations
  has_many :participations, foreign_key: "person_id", dependent: :destroy
  has_many :court_cases, through: :participations, class_name: "CourtCase"

  has_many :relationships_from,
           class_name: "Relationship",
           foreign_key: "related_id",
           dependent: :destroy

  has_many :relationships_to,
           class_name: "Relationship",
           foreign_key: "related_to",
           dependent: :destroy

  # Basic validations only
  validates :first_name, presence: true
  validates :last_name, presence: true
  
  # SQL triggers handle:
  # - date_of_birth not in future (trg_person_dob_insert/update)
  # - date_of_death >= date_of_birth (CHECK constraint)
  # - Auto-setting deceased flag when date_of_death present
  # - Auto-calculating age from date_of_birth
  # - Enforcing deceased logic (deceased=true requires date_of_death)
end