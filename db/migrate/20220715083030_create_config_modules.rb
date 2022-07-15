class CreateConfigModules < ActiveRecord::Migration[7.0]
  def change
    create_table :config_modules, id: :uuid do |t|
      t.string :name
      t.string :schema, default: 'default'
      t.string :env
      t.string :tenant
      t.string :country
      t.string :region
      t.text   :value
      t.boolean :is_public, default: false
      t.boolean :is_active, default: true
      t.string :notes
      t.timestamps
    end
  end
end
