class Config::V1::ConfController < ApplicationController
    
    def getAllConfigs
        config_data = Rails.cache.fetch("getAllConfigsActive", expires_in: @@expiry.seconds) do
            ConfigModule.where(is_active: true).limit(@size)
        end
        
        render json: config_data, status: 200
    end

    def getAllPublicConfigs
        config_data = Rails.cache.fetch("getAllPublicConfigs", expires_in: @@expiry.seconds) do
            ConfigModule.where(is_public: true).limit(@size)
        end
        render json: config_data, status: 200
    end

    
    def getConfigById
        id = params[:id]
        config_data = []
        if id != nil
          config_data = getConfByIdInternal(id)
        end
        render json: config_data, status: 200
    end

    def getAllSchemas
        config_data = Rails.cache.fetch("getAllSchemas", expires_in: @@expiry.seconds) do
            ConfigModule.distinct.pluck(:schema)
        end
        render json: config_data, status: 200
    end

    def getAllConfigsBySchema
        schema = params[:schema]||'default'
        config_data = getAllConfigsBySchemaInternal(schema)
        render json: config_data, status: 200
    end

    def getAllConfigsByTenant
        tenant = params[:tenant]||'global'
        config_data = Rails.cache.fetch("getAllConfigsByTenant/tenant=>#{tenant}", expires_in: @@expiry.seconds) do
            ConfigModule.where(tenant: tenant).limit(@size)
        end
        render json: config_data, status: 200
    end

    def getAllConfigsBySchemaCountry
        schema = params[:schema]
        country = params[:country]
        config_data = []
        if schema != nil && country != nil
          config_data = getAllConfigsBySchemaCountryInternal(schema, country)
        end
        render json: config_data, status: 200
    end

    def getConfigByName
        name = params[:name]
        config_data = []
        if name != nil 
          config_data = getConfigByNameInternal(name)
        end
        render json: config_data, status: 200
    end

    def getConfigByNameSchemaCountry
        config_data = getConfigByNameSchemaCountryInternal(params[:name], params[:schema], params[:country])
        render json: config_data, status: 200
    end

    def getAllCountries
        
        config_data = Rails.cache.fetch("getAllCountries", expires_in: @@expiry.seconds) do
            ConfigModule.distinct.pluck(:country)
        end
        render json: config_data, status: 200
    end
    #POST

    def saveConfigValue
        config_data = ConfigModule.new(config_params)
        unique = checkUniquenessInternal(config_data)
        if unique
            if config_data.save
                clearCache()
                @size = ConfigModule.count
                render json: config_data, status: :created
            else
                render json: config_data.errors.full_messages, status: :unprocessable_entity
            end
          else
            render json: {"message":"Record already exists, edit existing record"}, status: 400
        end
    end

    #PATCH
    def update
        config_data = ConfigModule.find(params[:id])
        if config_data.update(config_params)
            clearCache()
            render json: config_data, status: :created
        else
            render json: config_data.errors.full_messages, status: :unprocessable_entity
        end
    end
    #DESTROY

    def destroy
        if ConfigModule.exists?(params[:id])
            clearCache()
            config_data = ConfigModule.find(params[:id])
            config_data.destroy
            @size = ConfigModule.count
            render json: {"message":"deleted"}, status: 200
        else
            render json: {"message":"Record not found"}, status: 400
        end
    end

    private
    @size = ConfigModule.count
    #set expiry time of caching keys in seconds
    @@expiry = 20
    def clearCache
        Rails.cache.clear
    end
    def config_params
        params.require(:conf).permit(:name, :schema, :is_public, :region, :value, :notes, :env, :is_active, :tenant, :country)
    end

    def checkUniquenessInternal(config_data)
    # name, country, tenant, region, schema, env => unique
      name    = config_data.name
      schema  = config_data.schema
      region  = config_data.region
      tenant  = config_data.tenant
      country = config_data.country
      env     = config_data.env
      presence_check = Rails.cache.fetch("checkUnique/name=>#{name}/schema=>#{schema}/region=>#{region}/tenant=>#{tenant}/country=>#{country}/env=>#{env}", expires_in: @@expiry.seconds) do
        ConfigModule.where(name: name, schema: schema, country: country, region: region, tenant: tenant, env: env)
      end
      
      return (presence_check.size == 0)
    end

    
    def getConfByIdInternal(id)
        config_data = Rails.cache.fetch("ConfigById/id=>#{id}", expires_in: @@expiry.minutes) do
            ConfigModule.where(id: id)
        end
        return config_data
    end

    def getAllConfigsBySchemaInternal(schema)
        config_data = Rails.cache.fetch("ConfigBySchema/schema=>#{schema}", expires_in: @@expiry.minutes) do
            ConfigModule.where(schema: schema).limit(@size)
        end
        return config_data
    end

    def getAllConfigsBySchemaCountryInternal(schema, country)
        config_data = Rails.cache.fetch("ConfigBySchemaCountry/schema=>#{schema}/country=>#{country}", expires_in: @@expiry.minutes) do
            ConfigModule.where(schema: schema, country: country).limit(@size)
        end
        return config_data
    end

    def getConfigByNameInternal(name)
        config_data = Rails.cache.fetch("ConfigByName/name=>#{name}", expires_in: @@expiry.minutes) do
            ConfigModule.where(name: name).limit(@size)
        end
        return config_data
    end
    def getConfigByNameSchemaCountryInternal(name, schema, country)
        config_data = Rails.cache.fetch("ConfigByNameSchemaCountry/name=>#{name}/schema=>#{schema}/country=>#{country}", expires_in: @@expiry.minutes) do
            ConfigModule.where(name: name, schema: schema, country: country).limit(@size)
        end
        return config_data
    end
end
