class Punishment < OyhsRecord
  self.table_name  = "punishment"
  self.primary_key = "punishment_code"

  validates :description, presence: true

  has_many :judgements,
           class_name: "Judgement",
           foreign_key: "punishment_code",
           primary_key: "punishment_code",
           dependent: :nullify
  
  # SQL handles:
  # - description length >= 10 (CHECK constraint)
  # - fine_amount >= 0 (CHECK constraint)
end
