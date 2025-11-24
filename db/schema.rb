# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[7.2].define(version: 0) do
  create_table "accusation", primary_key: "accusation_code", id: { type: :string, limit: 100 }, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.text "description", null: false
  end

  create_table "caseAccusation", primary_key: ["case_id", "accusation_code"], charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.bigint "case_id", null: false, unsigned: true
    t.string "accusation_code", limit: 50, null: false
    t.text "evidence"
    t.index ["accusation_code"], name: "fk_caseAccusation_accusation"
  end

  create_table "caseCitation", primary_key: ["case_id", "citation_code"], charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.bigint "case_id", null: false, unsigned: true
    t.text "notes", null: false
    t.string "citation_code", limit: 50, null: false
    t.index ["citation_code"], name: "fk_caseCitation_citation"
  end

  create_table "citation", primary_key: "citation_code", id: { type: :string, limit: 100 }, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.text "description"
  end

  create_table "court", primary_key: "court_id", id: { type: :bigint, unsigned: true }, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.string "name", null: false
    t.string "city", limit: 100
    t.string "state", limit: 50
    t.string "country", limit: 100
  end

  create_table "courtCase", primary_key: "case_id", id: { type: :bigint, unsigned: true }, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.date "case_created_sate"
    t.date "case_updated_date"
    t.decimal "court_fees", precision: 10, scale: 2
    t.bigint "court_id", null: false, unsigned: true
    t.index ["court_id"], name: "fk_court_case_court"
  end

  create_table "judgement", primary_key: "case_id", id: { type: :bigint, unsigned: true, default: nil }, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.string "verdict_by", null: false
    t.date "judgement_date"
    t.boolean "is_final", default: false
    t.string "verdict_code", limit: 50, null: false
    t.string "punishment_code", limit: 50, null: false
    t.index ["punishment_code"], name: "fk_judgement_punishment"
    t.index ["verdict_code"], name: "fk_judgement_verdict"
  end

  create_table "participation", primary_key: ["case_id", "person_id"], charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.bigint "case_id", null: false, unsigned: true
    t.bigint "person_id", null: false, unsigned: true
    t.string "participant_type", limit: 100, null: false
    t.boolean "proxy", default: false, null: false
    t.index ["person_id"], name: "fk_participation_person"
  end

  create_table "person", primary_key: "person_id", id: { type: :bigint, unsigned: true }, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.string "first_name", limit: 100, null: false
    t.string "middle_name", limit: 100
    t.string "last_name", limit: 100, null: false
    t.string "title", limit: 50
    t.integer "age"
    t.date "date_of_birth"
    t.string "street"
    t.string "unit", limit: 50
    t.string "city", limit: 100
    t.string "county", limit: 100
    t.string "state", limit: 50
    t.string "zip", limit: 20
    t.string "po_box", limit: 50
    t.string "occupation"
    t.string "marital_status", limit: 50
    t.boolean "deceased", default: false
    t.date "date_of_death"
  end

  create_table "punishment", primary_key: "punishment_code", id: { type: :string, limit: 50 }, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.text "description", null: false
    t.decimal "fine_amount", precision: 10, scale: 2
  end

  create_table "relationship", primary_key: ["related_id", "related_to"], charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.bigint "related_id", null: false, unsigned: true
    t.bigint "related_to", null: false, unsigned: true
    t.string "relation", limit: 100, null: false
    t.index ["related_to"], name: "fk_relationship_related_to"
    t.check_constraint "`related_id` <> `related_to`", name: "chk_relationship_people_different"
  end

  create_table "verdict", primary_key: "verdict_code", id: { type: :string, limit: 50 }, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.string "name", limit: 100, null: false
    t.string "category", limit: 100
  end

  add_foreign_key "caseAccusation", "accusation", column: "accusation_code", primary_key: "accusation_code", name: "fk_caseAccusation_accusation"
  add_foreign_key "caseAccusation", "courtCase", column: "case_id", primary_key: "case_id", name: "fk_caseAccusation_case"
  add_foreign_key "caseCitation", "citation", column: "citation_code", primary_key: "citation_code", name: "fk_caseCitation_citation"
  add_foreign_key "caseCitation", "courtCase", column: "case_id", primary_key: "case_id", name: "fk_caseCitation_case"
  add_foreign_key "courtCase", "court", primary_key: "court_id", name: "fk_court_case_court"
  add_foreign_key "judgement", "courtCase", column: "case_id", primary_key: "case_id", name: "fk_judgement_courtCase"
  add_foreign_key "judgement", "punishment", column: "punishment_code", primary_key: "punishment_code", name: "fk_judgement_punishment"
  add_foreign_key "judgement", "verdict", column: "verdict_code", primary_key: "verdict_code", name: "fk_judgement_verdict"
  add_foreign_key "participation", "courtCase", column: "case_id", primary_key: "case_id", name: "fk_participation_case"
  add_foreign_key "participation", "person", primary_key: "person_id", name: "fk_participation_person"
  add_foreign_key "relationship", "person", column: "related_id", primary_key: "person_id", name: "fk_relationship_related_id"
  add_foreign_key "relationship", "person", column: "related_to", primary_key: "person_id", name: "fk_relationship_related_to"
end
