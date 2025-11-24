class Court < ApplicationRecord
  self.table_name  = "court"
  self.primary_key = "court_id"

  has_many :court_cases,
           class_name: "CourtCase",
           foreign_key: "court_id",
           dependent: :nullify
end