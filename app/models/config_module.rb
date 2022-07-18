class ConfigModule < ApplicationRecord
    validates :name, presence: true
    validates :env, presence: true
    validates :tenant, presence: true
    validates :country, presence: true
    validates :value, presence: true
    validates :schema, presence: true
    validates :region, presence: true
end
