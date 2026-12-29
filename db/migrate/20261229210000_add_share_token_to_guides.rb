class AddShareTokenToGuides < ActiveRecord::Migration[8.0]
  def up
    add_column :guides, :share_token, :string

    say_with_time "give each lodging an unguessable share token" do
      select_values("SELECT id FROM guides").each do |id|
        token = SecureRandom.urlsafe_base64(18)
        execute("UPDATE guides SET share_token = #{quote(token)} WHERE id = #{id.to_i}")
      end
    end

    change_column_null :guides, :share_token, false
    add_index :guides, :share_token, unique: true
  end

  def down
    remove_index :guides, :share_token
    remove_column :guides, :share_token
  end
end
