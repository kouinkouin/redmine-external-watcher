# frozen_string_literal: true

module RedmineExternalWatcher
  module IssuePatch
    extend ActiveSupport::Concern

    included do
      has_many :external_watchers, dependent: :delete_all
    end
  end
end
