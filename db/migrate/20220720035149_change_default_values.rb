class ChangeDefaultValues < ActiveRecord::Migration[7.0]
  def change
    change_column :config_modules, :country, :string, default: 'default'
    change_column :config_modules, :tenant, :string, default: 'global'
  end
end
