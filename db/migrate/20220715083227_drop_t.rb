class DropT < ActiveRecord::Migration[7.0]
  def change
    drop_table :config_files
  end
end
