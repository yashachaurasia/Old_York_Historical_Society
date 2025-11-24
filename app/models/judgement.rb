class Judgement < ApplicationRecord
  self.table_name  = "judgement"
  self.primary_key = "case_id"

  belongs_to :court_case,
             class_name: "CourtCase",
             foreign_key: "case_id"

  belongs_to :verdict,
             class_name: "Verdict",
             foreign_key: "verdict_code",
             primary_key: "verdict_code"

  belongs_to :punishment,
             class_name: "Punishment",
             foreign_key: "punishment_code",
             primary_key: "punishment_code"
end