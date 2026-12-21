class AddConfirmedAtToMapPoints < ActiveRecord::Migration[8.0]
  def up
    add_column :map_points, :confirmed_at, :datetime
    execute "UPDATE map_points SET confirmed_at = updated_at WHERE confirmed_at IS NULL"
    change_column_null :map_points, :confirmed_at, false
    change_column_default :map_points, :confirmed_at, -> { "CURRENT_TIMESTAMP" }
  end

  def down
    remove_column :map_points, :confirmed_at
  end
end
