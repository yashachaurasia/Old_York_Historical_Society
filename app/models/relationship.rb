class Relationship < ApplicationRecord
  self.table_name = "relationship"

  belongs_to :person,
             class_name: "Person",
             foreign_key: "related_id"

  belongs_to :related_person,
             class_name: "Person",
             foreign_key: "related_to"
end