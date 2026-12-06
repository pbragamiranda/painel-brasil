class CreateTerritories < ActiveRecord::Migration[8.1]
  def change
    create_table :territories do |t|
      t.string :ibge_code, null: false
      t.string :name, null: false
      t.string :slug, null: false
      t.string :level, null: false
      t.references :parent, null: true, foreign_key: { to_table: :territories, on_delete: :restrict }
      t.string :uf_sigla

      t.timestamps
    end
    add_index :territories, [ :level, :ibge_code ], unique: true
    add_index :territories, [ :level, :slug ], unique: true
    add_check_constraint :territories,
      "level IN ('pais', 'regiao', 'uf', 'municipio')",
      name: "territories_level_check"
    add_check_constraint :territories, <<~SQL.squish, name: "territories_ibge_code_format_check"
      (level = 'municipio' AND ibge_code ~ '^[0-9]{7}$')
      OR (level = 'uf' AND ibge_code ~ '^[0-9]{2}$')
      OR (level IN ('regiao', 'pais') AND ibge_code ~ '^[0-9]$')
    SQL
  end
end
