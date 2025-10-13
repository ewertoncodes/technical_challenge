Rails.application.routes.draw do
  resources :frames, only: [ :create, :show, :destroy ] do
    resources :circles, only: [ :create ], controller: "frame_circles"
  end

  resources :circles, only: [ :update, :index, :destroy ]
end
