Rails.application.routes.draw do
  namespace :config do
    namespace :v1 do
      #GET REQUESTS
      get 'getAllConfigs'                                       => 'conf#getAllConfigs'
      get 'getAllPublicConfigs'                                 => 'conf#getAllPublicConfigs'
      get 'getConfigById/:id'                                   => 'conf#getConfigById'
      get 'getAllSchemas'                                       => 'conf#getAllSchemas'
      get 'getSharingConfigBySchema/:schema'                    => 'conf#getSharingConfigBySchema'
      get 'getAllConfigsBySchemaCountry/:schema/:country'       => 'conf#getAllConfigsBySchemaCountry'
      get 'getConfigByName/:name'                               => 'conf#getConfigByName'
      get 'getConfigByNameSchemaCountry/:name/:schema/:country' => 'conf#getConfigByNameSchemaCountry'
      get 'getAllRegionsByCountry/:country'                     => 'conf#getAllRegionsByCountry'
      get 'getAllActiveConfigs'                                 => 'conf#getAllActiveConfigs'
      get 'getAllCountries'                                     => 'conf#getAllCountries'
      #POST REQUESTS
      post 'saveConfigValue'                                    => 'conf#saveConfigValue'
      
      #PATCH REQUEST
      patch 'updateConfigById/:id'                              => 'conf#update'

      #DELETE
      delete 'deleteConfigById/:id'                             => 'conf#destroy'
    end
  end
end
