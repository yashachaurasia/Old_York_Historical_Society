class Judgement < OyhsRecord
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

  # Basic validations
  validates :verdict_by, presence: true
  validates :verdict_code, presence: true
  validates :punishment_code, presence: true
  
  # SQL triggers handle:
  # - judgement_date not in future (trg_judgement_date_validation)
  # - judgement_date not before case_created_date (trg_judgement_date_validation)
  # - fine_amount >= 0 (CHECK constraint)
  # - bond_paid >= 0 (CHECK constraint)
  # - paid_to_complainant >= 0 (CHECK constraint)
end