Rails.application.routes.draw do
  mount Rswag::Ui::Engine => "/api-docs"
  mount Rswag::Api::Engine => "/api-docs"
  resources :frames, only: [ :index, :create, :show, :destroy ] do
    resources :circles, only: [ :create ], controller: "frame_circles"
  end

  resources :circles, only: [ :update, :index, :destroy ]
end
