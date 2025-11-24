class Accusation < ApplicationRecord
  self.table_name  = "accusation"
  self.primary_key = "accusation_code"

  has_many :case_accusations,
           class_name: "CaseAccusation",
           foreign_key: "accusation_code",
           primary_key: "accusation_code",
           dependent: :destroy

  has_many :court_cases,
           through: :case_accusations,
           source: :court_case
end