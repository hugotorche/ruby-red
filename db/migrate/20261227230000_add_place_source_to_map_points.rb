class AddPlaceSourceToMapPoints < ActiveRecord::Migration[8.0]
  def change
    add_reference :map_points, :source_user, foreign_key: { to_table: :users, on_delete: :nullify }, null: true
    add_column :map_points, :source_place_id, :integer
    add_index :map_points, :source_place_id
    add_index :map_points, [ :user_id, :source_place_id ],
              unique: true,
              where: "source_place_id IS NOT NULL",
              name: "index_map_points_on_user_and_source_place"
  end
end
