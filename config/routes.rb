# frozen_string_literal: true

resources :issues, only: [] do
  resources :external_watchers, only: [:create, :destroy]
end
