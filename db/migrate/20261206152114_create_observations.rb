class CreateObservations < ActiveRecord::Migration[8.1]
  def change
    create_table :observations do |t|
      # The unique index below starts with indicator_id, so it also serves lookups by indicator.
      t.references :indicator, null: false, index: false, foreign_key: { on_delete: :restrict }
      t.references :territory, null: false, foreign_key: { on_delete: :restrict }
      t.date :period_start, null: false
      t.string :period_label
      t.string :breakdown, null: false, default: "total"
      t.decimal :value, precision: 20, scale: 6
      t.string :value_text
      t.string :status, null: false, default: "final"
      t.datetime :imported_at

      t.timestamps
    end
    add_index :observations, [ :indicator_id, :territory_id, :breakdown, :period_start ],
      unique: true, name: "index_observations_on_unique_key"
    add_check_constraint :observations,
      "status IN ('final', 'preliminar', 'revisado')",
      name: "observations_status_check"
  end
end
