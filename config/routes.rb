Rails.application.routes.draw do
  namespace :config do
    namespace :v1 do
      get 'index' => 'conf#index'
    end
  end
end
