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

ActiveRecord::Schema[8.1].define(version: 2026_12_06_152114) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "indicators", force: :cascade do |t|
    t.string "slug", null: false
    t.string "name", null: false
    t.string "short_name"
    t.bigint "section_id", null: false
    t.bigint "source_id", null: false
    t.string "unit", null: false
    t.string "unit_label"
    t.integer "decimals", default: 2, null: false
    t.string "frequency", null: false
    t.string "territorial_levels", default: [], null: false, array: true
    t.string "event_tags", default: [], null: false, array: true
    t.boolean "monetary", null: false
    t.boolean "higher_is_better"
    t.jsonb "reference_lines"
    t.jsonb "breakdowns"
    t.string "importer_class"
    t.jsonb "importer_config"
    t.text "summary"
    t.text "body_md"
    t.datetime "last_imported_at"
    t.boolean "published", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["section_id"], name: "index_indicators_on_section_id"
    t.index ["slug"], name: "index_indicators_on_slug", unique: true
    t.index ["source_id"], name: "index_indicators_on_source_id"
    t.check_constraint "decimals >= 0", name: "indicators_decimals_check"
    t.check_constraint "frequency::text = ANY (ARRAY['diaria'::character varying, 'semanal'::character varying, 'mensal'::character varying, 'trimestral'::character varying, 'anual'::character varying]::text[])", name: "indicators_frequency_check"
  end

  create_table "observations", force: :cascade do |t|
    t.bigint "indicator_id", null: false
    t.bigint "territory_id", null: false
    t.date "period_start", null: false
    t.string "period_label"
    t.string "breakdown", default: "total", null: false
    t.decimal "value", precision: 20, scale: 6
    t.string "value_text"
    t.string "status", default: "final", null: false
    t.datetime "imported_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["indicator_id", "territory_id", "breakdown", "period_start"], name: "index_observations_on_unique_key", unique: true
    t.index ["territory_id"], name: "index_observations_on_territory_id"
    t.check_constraint "status::text = ANY (ARRAY['final'::character varying, 'preliminar'::character varying, 'revisado'::character varying]::text[])", name: "observations_status_check"
  end

  create_table "sections", force: :cascade do |t|
    t.string "slug", null: false
    t.string "name", null: false
    t.text "description"
    t.integer "position", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["slug"], name: "index_sections_on_slug", unique: true
  end

  create_table "sources", force: :cascade do |t|
    t.string "slug", null: false
    t.string "name", null: false
    t.string "organization", null: false
    t.string "url", null: false
    t.text "license"
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["slug"], name: "index_sources_on_slug", unique: true
  end

  create_table "territories", force: :cascade do |t|
    t.string "ibge_code", null: false
    t.string "name", null: false
    t.string "slug", null: false
    t.string "level", null: false
    t.bigint "parent_id"
    t.string "uf_sigla"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["level", "ibge_code"], name: "index_territories_on_level_and_ibge_code", unique: true
    t.index ["level", "slug"], name: "index_territories_on_level_and_slug", unique: true
    t.index ["parent_id"], name: "index_territories_on_parent_id"
    t.check_constraint "level::text = 'municipio'::text AND ibge_code::text ~ '^[0-9]{7}$'::text OR level::text = 'uf'::text AND ibge_code::text ~ '^[0-9]{2}$'::text OR (level::text = ANY (ARRAY['regiao'::character varying, 'pais'::character varying]::text[])) AND ibge_code::text ~ '^[0-9]$'::text", name: "territories_ibge_code_format_check"
    t.check_constraint "level::text = ANY (ARRAY['pais'::character varying, 'regiao'::character varying, 'uf'::character varying, 'municipio'::character varying]::text[])", name: "territories_level_check"
  end

  add_foreign_key "indicators", "sections", on_delete: :restrict
  add_foreign_key "indicators", "sources", on_delete: :restrict
  add_foreign_key "observations", "indicators", on_delete: :restrict
  add_foreign_key "observations", "territories", on_delete: :restrict
  add_foreign_key "territories", "territories", column: "parent_id", on_delete: :restrict
end
