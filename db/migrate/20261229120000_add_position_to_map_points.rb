class AddPositionToMapPoints < ActiveRecord::Migration[8.0]
  def up
    add_column :map_points, :position, :integer

    say_with_time "keep the current town order" do
      rows = select_all("SELECT id, user_id, city, kind, name FROM map_points")
      grouped = rows.group_by { |row| [ row["user_id"], row["city"].to_s ] }
      kind_rank = { "eat" => 0, "sleep" => 1, "see" => 2 }

      grouped.each_value do |places|
        ordered = places.sort_by do |place|
          [ kind_rank[place["kind"]] || 9, place["name"].to_s.downcase, place["id"].to_i ]
        end
        ordered.each_with_index do |place, index|
          execute("UPDATE map_points SET position = #{index + 1} WHERE id = #{place["id"].to_i}")
        end
      end
    end

    execute("UPDATE map_points SET position = 1 WHERE position IS NULL")
    change_column_null :map_points, :position, false
    add_index :map_points, [ :user_id, :city, :position ], name: "index_map_points_on_user_city_position"
  end

  def down
    remove_index :map_points, name: "index_map_points_on_user_city_position"
    remove_column :map_points, :position
  end
end
