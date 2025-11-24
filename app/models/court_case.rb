class CourtCase < ApplicationRecord
  self.table_name  = "courtCase"
  self.primary_key = "case_id"

  belongs_to :court, foreign_key: "court_id"

  has_one  :judgement, foreign_key: "case_id", dependent: :destroy

  has_many :case_accusations,
           class_name: "CaseAccusation",
           foreign_key: "case_id",
           dependent: :destroy

  has_many :accusations,
           through: :case_accusations,
           source: :accusation

  has_many :case_citations,
           class_name: "CaseCitation",
           foreign_key: "case_id",
           dependent: :destroy

  has_many :citations,
           through: :case_citations,
           source: :citation

  has_many :participations,
           foreign_key: "case_id",
           dependent: :destroy

  has_many :people,
           through: :participations,
           source: :person
end