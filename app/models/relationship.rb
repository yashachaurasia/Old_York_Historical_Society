class Relationship < OyhsRecord
  self.table_name = "relationship"

  belongs_to :person,
             class_name: "Person",
             foreign_key: "related_id"

  belongs_to :related_person,
             class_name: "Person",
             foreign_key: "related_to"

  # Basic validation
  validates :relation, presence: true
  
  # SQL triggers handle:
  # - related_id != related_to (trg_relationship_insert/update_people_different)
  # - relation CHECK constraint (must be in allowed list)
end