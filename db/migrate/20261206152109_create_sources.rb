class CreateSources < ActiveRecord::Migration[8.1]
  def change
    create_table :sources do |t|
      t.string :slug, null: false
      t.string :name, null: false
      t.string :organization, null: false
      t.string :url, null: false
      t.text :license
      t.text :notes

      t.timestamps
    end
    add_index :sources, :slug, unique: true
  end
end
