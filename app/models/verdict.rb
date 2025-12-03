class Verdict < OyhsRecord
  self.table_name  = "verdict"
  self.primary_key = "verdict_code"

  validates :name, presence: true

  has_many :judgements,
           class_name: "Judgement",
           foreign_key: "verdict_code",
           primary_key: "verdict_code",
           dependent: :nullify
  
  # SQL handles:
  # - name length validation (CHECK constraint)
end