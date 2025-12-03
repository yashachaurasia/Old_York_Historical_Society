class CaseAccusation < OyhsRecord
  self.table_name = "caseAccusation"
  self.primary_key = nil

  belongs_to :court_case,
             class_name: "CourtCase",
             foreign_key: "case_id"

  belongs_to :accusation,
             class_name: "Accusation",
             foreign_key: "accusation_code",
             primary_key: "accusation_code"
end