class Config::V1::ConfController < ApplicationController
    def getAllConfigs
        config_data = ConfigModule.all
        render json: config_data, status: 200
    end

    def getAllPublicConfigs
        config_data = ConfigModule.where(is_public: true).limit(@size)
        render json: config_data, status: 200
    end

    def getAllActiveConfigs
        config_data = ConfigModule.where(is_active: true).limit(@size)
        render json: config_data, status: 200
    end
    def getAllRegionsByCountry
        country = params[:country]
        config_data = getAllRegionsByCountryInternal(country)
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
        config_data = ConfigModule.distinct.pluck(:schema)
        render json: config_data, status: 200
    end

    def getSharingConfigBySchema
        schema = params[:schema]
        if schema != nil
          config_data = getSharingConfigBySchemaInternal(schema)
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
        config_data = ConfigModule.distinct.pluck(:country)
        render json: config_data, status: 200
    end
    #POST

    def saveConfigValue
        config_data = ConfigModule.new(config_params)
        unique = checkUniquenessInternal(config_data)
        if unique
            if config_data.save
                @size = ConfigModule.count
                render json: config_data, status: :created
            else
                render json: config_data.errors.full_messages, status: :unprocessable_entity
            end
          else
            render json: {"message":"Record already exists, edit existing record"}, status: 400
        end
    end

    #POST
    def update
        config_data = ConfigModule.find(params[:id])
        if config_data.update(config_params)
            render json: config_data, status: :created
        else
            render json: config_data.errors.full_messages, status: :unprocessable_entity
        end
    end
    #DESTROY

    def destroy
        if ConfigModule.exists?(params[:id])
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
      presence_check = ConfigModule.where(name: name, schema: schema, country: country, region: region, tenant: tenant, env: env)
      return (presence_check.size == 0)
    end

    def getAllRegionsByCountryInternal(country)
        return ConfigModule.where(country: country).distinct.pluck(:region)
    end
    def getConfByIdInternal(id)
        return ConfigModule.where(id: id)
    end

    def getSharingConfigBySchemaInternal(schema)
        return ConfigModule.where(schema: schema).limit(@size)
    end

    def getAllConfigsBySchemaCountryInternal(schema, country)
        return ConfigModule.where(schema: schema, country: country).limit(@size)
    end

    def getConfigByNameInternal(name)
        return ConfigModule.where(name: name).limit(@size)
    end
    def getConfigByNameSchemaCountryInternal(name, schema, country)
        return ConfigModule.where(name: name, schema: schema, country: country).limit(@size)
    end
end
