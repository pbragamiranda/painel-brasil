class CreateIndicators < ActiveRecord::Migration[8.1]
  def change
    create_table :indicators do |t|
      t.string :slug, null: false
      t.string :name, null: false
      t.string :short_name
      t.references :section, null: false, foreign_key: { on_delete: :restrict }
      t.references :source, null: false, foreign_key: { on_delete: :restrict }
      t.string :unit, null: false
      t.string :unit_label
      t.integer :decimals, null: false, default: 2
      t.string :frequency, null: false
      t.string :territorial_levels, array: true, null: false, default: []
      t.string :event_tags, array: true, null: false, default: []
      t.boolean :monetary, null: false
      t.boolean :higher_is_better
      t.jsonb :reference_lines
      t.jsonb :breakdowns
      t.string :importer_class
      t.jsonb :importer_config
      t.text :summary
      t.text :body_md
      t.datetime :last_imported_at
      t.boolean :published, null: false, default: false

      t.timestamps
    end
    add_index :indicators, :slug, unique: true
    add_check_constraint :indicators,
      "frequency IN ('diaria', 'semanal', 'mensal', 'trimestral', 'anual')",
      name: "indicators_frequency_check"
    add_check_constraint :indicators, "decimals >= 0", name: "indicators_decimals_check"
  end
end
