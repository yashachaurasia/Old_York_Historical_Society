class Verdict < ApplicationRecord
  self.table_name  = "verdict"
  self.primary_key = "verdict_code"

  has_many :judgements,
           class_name: "Judgement",
           foreign_key: "verdict_code",
           primary_key: "verdict_code",
           dependent: :nullify
end