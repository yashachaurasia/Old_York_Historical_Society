class Punishment < ApplicationRecord
  self.table_name  = "punishment"
  self.primary_key = "punishment_code"

  has_many :judgements,
           class_name: "Judgement",
           foreign_key: "punishment_code",
           primary_key: "punishment_code",
           dependent: :nullify
end