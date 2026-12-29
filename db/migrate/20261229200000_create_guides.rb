class CreateGuides < ActiveRecord::Migration[8.0]
  def change
    create_table :guides do |t|
      t.references :user, null: false, foreign_key: true
      t.string :name, null: false
      t.string :slug, null: false
      t.string :welcome_note
      t.string :country, null: false
      t.string :city, null: false
      t.text :arrival
      t.text :wifi
      t.text :parking
      t.text :house_rules
      t.integer :visit_count, null: false, default: 0
      t.timestamps
    end

    add_index :guides, [ :user_id, :slug ], unique: true
    add_reference :map_points, :guide, foreign_key: { on_delete: :cascade }, null: true
  end
end
