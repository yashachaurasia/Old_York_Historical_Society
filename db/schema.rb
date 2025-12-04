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

ActiveRecord::Schema[7.2].define(version: 2025_12_02_233923) do
  create_table "accusation", primary_key: "accusation_code", id: { type: :string, limit: 100 }, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.text "description", null: false
    t.boolean "active", default: true, null: false
    t.check_constraint "char_length(`description`) >= 2", name: "description"
  end

  create_table "caseAccusation", primary_key: ["case_id", "accusation_code"], charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.bigint "case_id", null: false, unsigned: true
    t.string "accusation_code", limit: 100, null: false
    t.text "evidence", default: "UNKNOWN"
    t.string "Unnamed: 3", limit: 50
    t.string "accusation_description", limit: 50
    t.string "accusation_code.1", limit: 50
    t.index ["accusation_code"], name: "idx_caseAccusation_code"
  end

  create_table "caseCitation", primary_key: ["case_id", "citation_code"], charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.bigint "case_id", null: false, unsigned: true
    t.string "citation_code", limit: 100, null: false
    t.text "notes", default: "UNKNOWN", null: false
    t.index ["citation_code"], name: "idx_caseCitation_code"
  end

  create_table "citation", primary_key: "citation_code", id: { type: :string, limit: 100 }, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.text "description", default: "UNKNOWN"
    t.boolean "active", default: true, null: false
    t.check_constraint "char_length(`description`) >= 2", name: "description"
  end

  create_table "court", primary_key: "court_id", id: { type: :bigint, unsigned: true }, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.string "court_code", limit: 100
    t.string "name", default: "UNKNOWN", null: false
    t.string "city", limit: 100, default: "UNKNOWN", null: false
    t.string "state", limit: 50, default: "UNKNOWN", null: false
    t.string "county", limit: 100, default: "UNKNOWN"
    t.boolean "active", default: true, null: false
    t.index ["court_code"], name: "uk_court_code", unique: true
    t.index ["name", "city", "county", "state"], name: "uk_court_name_location", unique: true
    t.index ["state", "county", "city"], name: "idx_court_location"
    t.check_constraint "`state` = 'UNKNOWN' or char_length(`state`) = 2", name: "state"
    t.check_constraint "char_length(trim(`name`)) > 0", name: "name"
  end

  create_table "courtCase", primary_key: "case_id", id: { type: :bigint, unsigned: true }, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.string "temp_case_id", limit: 100
    t.date "case_created_date", default: -> { "curdate()" }, null: false
    t.date "case_updated_date", default: -> { "curdate()" }, null: false
    t.decimal "court_fees", precision: 10, scale: 2, default: "0.0"
    t.bigint "court_id", unsigned: true
    t.index ["case_created_date", "case_updated_date"], name: "idx_case_dates"
    t.index ["court_id", "case_created_date"], name: "idx_case_court"
    t.check_constraint "`case_updated_date` >= `case_created_date`", name: "chk_case_dates"
    t.check_constraint "`court_fees` >= 0", name: "court_fees"
  end

  create_table "judgement", primary_key: "case_id", id: { type: :bigint, unsigned: true, default: nil }, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.string "verdict_by", default: "UNKNOWN", null: false
    t.date "judgement_date"
    t.boolean "is_final", default: false
    t.string "verdict_code", limit: 50, null: false
    t.string "punishment_code", limit: 50, null: false
    t.decimal "fine_amount", precision: 10, scale: 2, default: "0.0"
    t.decimal "bond_paid", precision: 10, scale: 2, default: "0.0"
    t.decimal "paid_to_complainant", precision: 10, scale: 2, default: "0.0"
    t.index ["is_final", "judgement_date"], name: "idx_judgement_final"
    t.index ["punishment_code"], name: "idx_judgement_punishment"
    t.index ["verdict_code", "judgement_date"], name: "idx_judgement_verdict"
    t.check_constraint "`bond_paid` >= 0", name: "bond_paid"
    t.check_constraint "`fine_amount` >= 0", name: "fine_amount"
    t.check_constraint "`paid_to_complainant` >= 0", name: "paid_to_complainant"
    t.check_constraint "char_length(trim(`verdict_by`)) > 0", name: "verdict_by"
  end

  create_table "participation", primary_key: ["case_id", "person_id"], charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.bigint "case_id", null: false, unsigned: true
    t.bigint "person_id", null: false, unsigned: true
    t.string "participant_type", limit: 100, default: "UNKNOWN", null: false
    t.boolean "proxy", default: false, null: false
    t.index ["participant_type", "case_id"], name: "idx_participation_type"
    t.index ["person_id", "participant_type"], name: "idx_participation_person"
    t.check_constraint "`participant_type` in ('defendant','complainant','witness','attorney','judge','jury','clerk','UNKNOWN')", name: "participant_type"
  end

  create_table "person", primary_key: "person_id", id: { type: :bigint, unsigned: true }, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.string "temp_person_id", limit: 100
    t.string "first_name", limit: 100, default: "UNKNOWN", null: false
    t.string "middle_name", limit: 100, default: "UNKNOWN"
    t.string "last_name", limit: 100, default: "UNKNOWN", null: false
    t.string "suffix", limit: 5, default: "NA"
    t.string "title", limit: 50, default: "NA"
    t.string "alias", limit: 100, default: "NA"
    t.string "original_text", limit: 200
    t.integer "age"
    t.date "date_of_birth"
    t.string "street", default: "UNKNOWN"
    t.string "unit", limit: 50, default: "UNKNOWN"
    t.string "city", limit: 100, default: "UNKNOWN"
    t.string "county", limit: 100, default: "UNKNOWN"
    t.string "state", limit: 50, default: "UNKNOWN"
    t.string "zip", limit: 20, default: "UNKNOWN"
    t.boolean "deceased", default: true
    t.date "date_of_death"
    t.boolean "active", default: true, null: false
    t.index ["date_of_birth"], name: "idx_person_dob"
    t.index ["last_name", "first_name"], name: "idx_person_name"
    t.index ["state", "county", "city"], name: "idx_person_location"
    t.check_constraint "`age` >= 0 and `age` <= 150", name: "age"
    t.check_constraint "`date_of_death` is null or `date_of_death` >= `date_of_birth`", name: "date_of_death"
    t.check_constraint "`state` = 'UNKNOWN' or char_length(`state`) = 2", name: "state"
    t.check_constraint "`zip` = 'UNKNOWN' or `zip` regexp '^[0-9]{5}(-[0-9]{4})?$'", name: "zip"
    t.check_constraint "char_length(trim(`first_name`)) > 0", name: "first_name"
    t.check_constraint "char_length(trim(`last_name`)) > 0", name: "last_name"
  end

  create_table "punishment", primary_key: "punishment_code", id: { type: :string, limit: 50 }, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.text "description", null: false
    t.boolean "active", default: true, null: false
    t.check_constraint "char_length(`description`) >= 2", name: "description"
  end

  create_table "relationship", primary_key: ["related_id", "related_to"], charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.bigint "related_id", null: false, unsigned: true
    t.bigint "related_to", null: false, unsigned: true
    t.string "relation", limit: 100, default: "UNKNOWN", null: false
    t.index ["related_id", "relation"], name: "idx_relationship_lookup"
    t.index ["related_to", "relation"], name: "idx_relationship_reverse"
    t.check_constraint "`relation` in ('spouse','parent','child','sibling','guardian','dependent','family member','other','business_partner','colleague','UNKNOWN')", name: "relation"
  end

  create_table "users", charset: "utf8mb3", collation: "utf8mb3_general_ci", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.integer "sign_in_count", default: 0, null: false
    t.datetime "current_sign_in_at"
    t.datetime "last_sign_in_at"
    t.string "current_sign_in_ip"
    t.string "last_sign_in_ip"
    t.string "provider"
    t.string "uid"
    t.string "name"
    t.string "avatar_url"
    t.boolean "admin", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["provider", "uid"], name: "index_users_on_provider_and_uid", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  create_table "verdict", primary_key: "verdict_code", id: { type: :string, limit: 50 }, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.string "name", limit: 100, default: "UNKNOWN", null: false
    t.string "category", limit: 100, default: "UNKNOWN"
    t.boolean "active", default: true, null: false
    t.index ["category"], name: "idx_verdict_category"
    t.check_constraint "char_length(trim(`name`)) > 0", name: "name"
  end

  add_foreign_key "caseAccusation", "accusation", column: "accusation_code", primary_key: "accusation_code", name: "fk_caseAccusation_accusation", on_update: :cascade
  add_foreign_key "caseAccusation", "courtCase", column: "case_id", primary_key: "case_id", name: "fk_caseAccusation_case", on_update: :cascade, on_delete: :cascade
  add_foreign_key "caseCitation", "citation", column: "citation_code", primary_key: "citation_code", name: "fk_caseCitation_citation", on_update: :cascade
  add_foreign_key "caseCitation", "courtCase", column: "case_id", primary_key: "case_id", name: "fk_caseCitation_case", on_update: :cascade, on_delete: :cascade
  add_foreign_key "courtCase", "court", primary_key: "court_id", name: "fk_court_case_court", on_update: :cascade
  add_foreign_key "judgement", "courtCase", column: "case_id", primary_key: "case_id", name: "fk_judgement_courtCase", on_update: :cascade, on_delete: :cascade
  add_foreign_key "judgement", "punishment", column: "punishment_code", primary_key: "punishment_code", name: "fk_judgement_punishment", on_update: :cascade
  add_foreign_key "judgement", "verdict", column: "verdict_code", primary_key: "verdict_code", name: "fk_judgement_verdict", on_update: :cascade
  add_foreign_key "participation", "courtCase", column: "case_id", primary_key: "case_id", name: "fk_participation_case", on_update: :cascade, on_delete: :cascade
  add_foreign_key "participation", "person", primary_key: "person_id", name: "fk_participation_person", on_update: :cascade
  add_foreign_key "relationship", "person", column: "related_id", primary_key: "person_id", name: "fk_relationship_related_id", on_update: :cascade, on_delete: :cascade
  add_foreign_key "relationship", "person", column: "related_to", primary_key: "person_id", name: "fk_relationship_related_to", on_update: :cascade, on_delete: :cascade
end
