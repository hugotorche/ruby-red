class AddPlacePhotos < ActiveRecord::Migration[8.0]
  def change
    add_column :map_points, :photo_updated_at, :datetime

    create_table :place_photos do |t|
      t.references :map_point, null: false, foreign_key: { on_delete: :cascade }, index: { unique: true }
      t.binary :data, null: false, limit: 1.megabyte
      t.string :content_type, null: false, default: "image/jpeg"
      t.integer :byte_size, null: false
      t.timestamps
    end
  end
end
