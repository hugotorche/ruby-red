class AddHandlesAndPlaceNames < ActiveRecord::Migration[8.0]
  def up
    add_column :users, :handle, :string
    add_column :map_points, :name, :string
    add_column :map_points, :kind, :string, default: "eat", null: false

    User.reset_column_information
    User.find_each do |user|
      base = user.email.to_s.split("@").first.to_s.downcase.gsub(/[^a-z0-9]/, "")
      base = "user" if base.length < 2
      base = base[0, 20]
      candidate = base
      suffix = 2
      while User.where(handle: candidate).where.not(id: user.id).exists?
        tail = suffix.to_s
        candidate = "#{base[0, 20 - tail.length]}#{tail}"
        suffix += 1
      end
      user.update_columns(handle: candidate)
    end

    MapPoint.reset_column_information
    MapPoint.find_each do |point|
      note = point.short_description.to_s.strip
      name = note.length.between?(1, 40) ? note : (point.city.presence || "Place")
      point.update_columns(name: name)
    end

    change_column_null :users, :handle, false
    add_index :users, :handle, unique: true
    change_column_null :map_points, :name, false
  end

  def down
    remove_index :users, :handle
    remove_column :users, :handle
    remove_column :map_points, :name
    remove_column :map_points, :kind
  end
end
