class CreateSections < ActiveRecord::Migration[8.1]
  def change
    create_table :sections do |t|
      t.string :slug, null: false
      t.string :name, null: false
      t.text :description
      t.integer :position, null: false

      t.timestamps
    end
    add_index :sections, :slug, unique: true
  end
end
