class Participation < ApplicationRecord
  self.table_name  = "participation"
  self.primary_keys = :case_id, :person_id rescue nil  # composite PK, Rails mostly ignores this

  belongs_to :court_case,
             class_name: "CourtCase",
             foreign_key: "case_id"

  belongs_to :person,
             class_name: "Person",
             foreign_key: "person_id"
end