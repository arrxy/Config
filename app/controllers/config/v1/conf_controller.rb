class Config::V1::ConfController < ApplicationController
    def index
        render json: {"mssg":"ok"}
    end
end
