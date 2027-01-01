class AddImportedFromToMapPoints < ActiveRecord::Migration[8.0]
  def change
    add_reference :map_points, :imported_from, foreign_key: { to_table: :map_points, on_delete: :nullify }, null: true
    add_index :map_points, [ :guide_id, :imported_from_id ],
              unique: true,
              where: "imported_from_id IS NOT NULL",
              name: "index_map_points_on_guide_and_imported_from"
  end
end
