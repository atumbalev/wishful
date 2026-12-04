class AddSizeToItems < ActiveRecord::Migration[8.1]
  def change
    add_column :items, :size, :string
  end
end
