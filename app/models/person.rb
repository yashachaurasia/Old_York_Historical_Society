class Person < ApplicationRecord
  self.table_name  = "person"
  self.primary_key = "person_id"

  has_many :participations, foreign_key: "person_id", dependent: :destroy
  has_many :court_cases, through: :participations, class_name: "CourtCase"

  has_many :relationships_from,
           class_name: "Relationship",
           foreign_key: "related_id",
           dependent: :destroy

  has_many :relationships_to,
           class_name: "Relationship",
           foreign_key: "related_to",
           dependent: :destroy
end