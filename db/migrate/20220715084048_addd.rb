class Addd < ActiveRecord::Migration[7.0]
  def change
    change_column :config_modules, :region, :string, default: 'default'
  end
end
